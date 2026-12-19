package auth

import (
	"context"
	"errors"
	"log"
	"net"
	"net/http"
	"strings"
	"sync"
	"time"

	"connectrpc.com/connect"

	"github.com/syahridho/pos/internal/db"
)

type contextKey struct{}
type sessionMetaKey struct{}

var employeeKey contextKey

type sessionMeta struct {
	tokenHash  string
	pinPending bool
}

// WithEmployee menaruh karyawan di context (dipakai middleware dan test).
func WithEmployee(ctx context.Context, emp db.Employee) context.Context {
	return context.WithValue(ctx, employeeKey, emp)
}

// WithSessionMeta menaruh hash token sesi dan status verifikasi PIN di context.
func WithSessionMeta(ctx context.Context, tokenHash string, pinPending bool) context.Context {
	return context.WithValue(ctx, sessionMetaKey{}, sessionMeta{
		tokenHash:  tokenHash,
		pinPending: pinPending,
	})
}

// SessionTokenHashFromContext mengembalikan hash token sesi aktif di context.
func SessionTokenHashFromContext(ctx context.Context) string {
	meta, _ := ctx.Value(sessionMetaKey{}).(sessionMeta)
	return meta.tokenHash
}

// IsPinPending mengembalikan true apabila sesi masih menunggu verifikasi PIN.
func IsPinPending(ctx context.Context) bool {
	meta, _ := ctx.Value(sessionMetaKey{}).(sessionMeta)
	return meta.pinPending
}

// FromContext mengembalikan karyawan pemilik sesi yang sedang login.
func FromContext(ctx context.Context) (db.Employee, bool) {
	emp, ok := ctx.Value(employeeKey).(db.Employee)
	return emp, ok
}

// StoreIDFromContext mengembalikan store_id milik pengguna yang sedang login dari sesi server.
func StoreIDFromContext(ctx context.Context) (int32, error) {
	emp, ok := FromContext(ctx)
	if !ok || emp.StoreID <= 0 {
		return 0, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	return emp.StoreID, nil
}

// RequireOwner dipakai service untuk RPC khusus pemilik.
func RequireOwner(ctx context.Context) error {
	emp, ok := FromContext(ctx)
	if !ok {
		return connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	if emp.Role != "owner" {
		return connect.NewError(connect.CodePermissionDenied, errors.New("akses ditolak, hanya pemilik yang dapat melakukan tindakan ini"))
	}
	return nil
}

// RequireSession menolak request tanpa sesi valid dan menaruh karyawan di context.
func RequireSession(store Store, sessions SessionManager, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := r.Cookie(CookieName)
		if err != nil || c.Value == "" {
			unauthenticated(w)
			return
		}
		tokenHash := hashToken(c.Value)
		empID, err := sessions.GetSessionEmployeeID(r.Context(), tokenHash)
		if err != nil {
			unauthenticated(w)
			return
		}
		emp, err := store.GetEmployee(r.Context(), empID)
		if err != nil || !emp.IsActive || emp.Status == "inactive" || emp.DeletedAt.Valid || emp.StoreID <= 0 {
			unauthenticated(w)
			return
		}

		pinPending := false
		if psm, ok := sessions.(PinSessionManager); ok {
			pending, pErr := psm.IsSessionPinPending(r.Context(), tokenHash)
			if pErr != nil {
				// Fail closed bila Redis gagal dicek dan user memang punya PIN.
				pinPending = emp.PinHash.Valid && emp.PinHash.String != ""
			} else {
				pinPending = pending && emp.PinHash.Valid && emp.PinHash.String != ""
			}
		}

		ctx := WithEmployee(r.Context(), emp)
		ctx = WithSessionMeta(ctx, tokenHash, pinPending)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

// RequirePinVerifiedHTTP menolak endpoint HTTP terproteksi (mis. upload/attachment) bila sesi belum verifikasi PIN.
func RequirePinVerifiedHTTP(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if IsPinPending(r.Context()) {
			writeJSON(w, http.StatusForbidden, errorBody{Error: "Verifikasi PIN diperlukan sebelum melanjutkan."})
			return
		}
		next.ServeHTTP(w, r)
	})
}

// CheckOrigin menolak request non-GET dari origin asing (proteksi CSRF).
func CheckOrigin(allowed []string, next http.Handler) http.Handler {
	allowedSet := make(map[string]bool, len(allowed))
	for _, o := range allowed {
		allowedSet[strings.TrimSpace(o)] = true
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.Method {
		case http.MethodGet, http.MethodHead, http.MethodOptions:
			next.ServeHTTP(w, r)
			return
		}
		if origin := r.Header.Get("Origin"); origin != "" && !allowedSet[origin] {
			writeJSON(w, http.StatusForbidden, errorBody{Error: "Asal permintaan tidak diizinkan."})
			return
		}
		next.ServeHTTP(w, r)
	})
}

// LimitLogins membatasi percobaan login per IP dalam satu jendela waktu.
func LimitLogins(max int, window time.Duration, next http.Handler) http.Handler {
	limiter := &loginLimiter{
		max:    max,
		window: window,
		hits:   map[string]*loginBucket{},
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ip, _, err := net.SplitHostPort(r.RemoteAddr)
		if err != nil {
			ip = r.RemoteAddr
		}
		if !limiter.allow(ip, time.Now()) {
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: "Terlalu banyak percobaan login. Coba lagi sebentar lagi."})
			return
		}
		next.ServeHTTP(w, r)
	})
}

type loginBucket struct {
	start time.Time
	count int
}

type loginLimiter struct {
	mu     sync.Mutex
	max    int
	window time.Duration
	hits   map[string]*loginBucket
}

func (l *loginLimiter) allow(ip string, now time.Time) bool {
	l.mu.Lock()
	defer l.mu.Unlock()

	b, ok := l.hits[ip]
	if !ok || now.Sub(b.start) >= l.window {
		l.hits[ip] = &loginBucket{start: now, count: 1}
		return true
	}
	if b.count >= l.max {
		return false
	}
	b.count++
	return true
}

// BootstrapStore adalah subset query yang dibutuhkan BootstrapOwner agar mudah diuji.
type BootstrapStore interface {
	CountEmployees(ctx context.Context) (int64, error)
	CountStores(ctx context.Context) (int64, error)
	CreateInitialStore(ctx context.Context, name string) (int32, error)
	CreateOwner(ctx context.Context, arg db.CreateOwnerParams) error
}

// BootstrapOwner membuat toko pertama dan owner pertama HANYA jika tabel employees
// DAN stores sama-sama kosong. Tidak pernah menempelkan owner ke toko yang sudah ada.
func BootstrapOwner(ctx context.Context, q BootstrapStore, ownerEmail string) error {
	empCount, err := q.CountEmployees(ctx)
	if err != nil {
		return err
	}
	storeCount, err := q.CountStores(ctx)
	if err != nil {
		return err
	}
	if empCount > 0 {
		return nil
	}
	if storeCount > 0 {
		log.Println("PERINGATAN: tabel employees kosong tetapi tabel stores sudah berisi data. " +
			"BootstrapOwner dilewati agar tidak menempelkan owner ke toko orang lain.")
		return nil
	}
	email := strings.ToLower(strings.TrimSpace(ownerEmail))
	if email == "" {
		log.Println("PERINGATAN: tabel employees dan stores kosong serta OWNER_EMAIL belum diisi. " +
			"Login tidak bisa dipakai sampai ada toko dan karyawan owner.")
		return nil
	}
	storeID, err := q.CreateInitialStore(ctx, "Toko POS")
	if err != nil {
		return err
	}
	return q.CreateOwner(ctx, db.CreateOwnerParams{
		StoreID: storeID,
		Name:    "Owner",
		Email:   email,
	})
}

func unauthenticated(w http.ResponseWriter) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusUnauthorized)
	_, _ = w.Write([]byte(`{"code":"unauthenticated","message":"Sesi tidak valid. Silakan login kembali."}`))
}
