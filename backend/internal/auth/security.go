package auth

import (
	"fmt"
	"log"
	"net"
	"net/http"
	"net/netip"
	"net/url"
	"strings"
	"unicode"
	"unicode/utf8"
)

// ParseTrustedProxies mem-parse daftar IP atau CIDR proxy tepercaya (mis. "127.0.0.1", "10.0.0.0/8").
func ParseTrustedProxies(raw []string) ([]netip.Prefix, error) {
	var out []netip.Prefix
	for _, item := range raw {
		s := strings.TrimSpace(item)
		if s == "" {
			continue
		}
		if strings.Contains(s, "/") {
			p, err := netip.ParsePrefix(s)
			if err != nil {
				return nil, fmt.Errorf("TRUSTED_PROXIES tidak valid %q: %w", s, err)
			}
			out = append(out, p)
			continue
		}
		addr, err := netip.ParseAddr(s)
		if err != nil {
			return nil, fmt.Errorf("TRUSTED_PROXIES tidak valid %q: %w", s, err)
		}
		out = append(out, netip.PrefixFrom(addr, addr.BitLen()))
	}
	return out, nil
}

// ClientIP mengekstrak IP asli klien. Header X-Forwarded-For HANYA dipercaya bila RemoteAddr
// berada di dalam daftar trustedProxies. Jika tidak, selalu memakai RemoteAddr agar klien
// tidak bisa memalsukan IP lewat header.
func ClientIP(r *http.Request, trustedProxies []netip.Prefix) string {
	remoteHost := stripPort(r.RemoteAddr)
	remoteAddr, err := netip.ParseAddr(remoteHost)
	if err != nil {
		return remoteHost
	}
	if !isTrustedIP(remoteAddr, trustedProxies) {
		return remoteAddr.String()
	}

	xff := strings.TrimSpace(r.Header.Get("X-Forwarded-For"))
	if xff == "" {
		return remoteAddr.String()
	}

	parts := strings.Split(xff, ",")
	// Telusuri dari kanan ke kiri: lewati hop proxy tepercaya, ambil IP pertama yang bukan proxy tepercaya.
	for i := len(parts) - 1; i >= 0; i-- {
		cand := strings.TrimSpace(parts[i])
		if cand == "" {
			continue
		}
		addr, parseErr := netip.ParseAddr(stripPort(cand))
		if parseErr != nil {
			continue
		}
		if !isTrustedIP(addr, trustedProxies) {
			return addr.String()
		}
	}
	return remoteAddr.String()
}

func isTrustedIP(addr netip.Addr, prefixes []netip.Prefix) bool {
	unmapped := addr.Unmap()
	for _, p := range prefixes {
		if p.Contains(unmapped) || p.Contains(addr) {
			return true
		}
	}
	return false
}

func stripPort(hostport string) string {
	h, _, err := net.SplitHostPort(strings.TrimSpace(hostport))
	if err == nil {
		return h
	}
	return strings.Trim(strings.TrimSpace(hostport), "[]")
}

// CheckAuthCSRF menegakkan proteksi CSRF ketat pada POST /auth/* dengan memeriksa
// header Origin (atau Referer bila Origin kosong) terhadap daftar allowed origins.
func CheckAuthCSRF(allowed []string, next http.Handler) http.Handler {
	allowedSet := make(map[string]bool, len(allowed))
	for _, o := range allowed {
		if trimmed := strings.TrimRight(strings.TrimSpace(o), "/"); trimmed != "" {
			allowedSet[trimmed] = true
		}
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			next.ServeHTTP(w, r)
			return
		}
		origin := strings.TrimRight(strings.TrimSpace(r.Header.Get("Origin")), "/")
		if origin == "" {
			if ref := strings.TrimSpace(r.Header.Get("Referer")); ref != "" {
				if u, err := url.Parse(ref); err == nil && u.Scheme != "" && u.Host != "" {
					origin = u.Scheme + "://" + u.Host
				}
			}
		}
		if origin == "" || !allowedSet[origin] {
			log.Printf("security event=auth_csrf_rejected path=%s origin=%q", r.URL.Path, origin)
			writeJSON(w, http.StatusForbidden, errorBody{Error: "Asal permintaan tidak diizinkan."})
			return
		}
		next.ServeHTTP(w, r)
	})
}

// ValidateDisplayName memvalidasi nama pemilik: trim, 2-80 karakter, tanpa karakter kontrol.
func ValidateDisplayName(raw, label string) (string, error) {
	return validateTextRange(raw, label, 2, 80)
}

// ValidateStoreName memvalidasi nama toko: trim, 2-60 karakter, tanpa karakter kontrol.
func ValidateStoreName(raw string) (string, error) {
	return validateTextRange(raw, "Nama toko", 2, 60)
}

func validateTextRange(raw, label string, minLen, maxLen int) (string, error) {
	s := strings.TrimSpace(raw)
	n := utf8.RuneCountInString(s)
	if n < minLen || n > maxLen {
		return "", fmt.Errorf("%s harus antara %d sampai %d karakter.", label, minLen, maxLen)
	}
	for _, r := range s {
		if unicode.IsControl(r) {
			return "", fmt.Errorf("%s tidak boleh mengandung karakter kontrol.", label)
		}
	}
	return s, nil
}

// ValidateOptionalPhone memvalidasi nomor telepon toko opsional (maks 30 karakter).
func ValidateOptionalPhone(raw string) (string, error) {
	s := strings.TrimSpace(raw)
	if s == "" {
		return "", nil
	}
	if utf8.RuneCountInString(s) > 30 {
		return "", fmt.Errorf("Nomor telepon maksimal 30 karakter.")
	}
	for _, r := range s {
		if (r >= '0' && r <= '9') || r == '+' || r == '-' || r == ' ' || r == '(' || r == ')' {
			continue
		}
		return "", fmt.Errorf("Nomor telepon hanya boleh berisi angka, spasi, +, -, atau tanda kurung.")
	}
	return s, nil
}
