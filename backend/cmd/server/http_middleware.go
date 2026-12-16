package main

import (
	"net/http"
	"strings"
	"time"
)

const (
	defaultMaxBodyBytes int64 = 1 << 20  // 1 MiB untuk RPC & auth JSON
	uploadMaxBodyBytes  int64 = 10 << 20 // 10 MiB batas atas upload (handler tetap punya batas lebih ketat)
	streamSalesPath           = "/pos.v1.SalesMonitorService/StreamSales"
)

func isUploadPath(path string) bool {
	return path == "/upload" ||
		path == "/work/upload-attachment" ||
		strings.HasPrefix(path, "/pos.v1.PaymentProofService/UploadPaymentProof")
}

// withMaxBodyBytes membatasi ukuran request body untuk mencegah penyalahgunaan memori.
func withMaxBodyBytes(defaultLimit, uploadLimit int64, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Body != nil && r.Method != http.MethodGet && r.Method != http.MethodHead && r.Method != http.MethodOptions {
			limit := defaultLimit
			if isUploadPath(r.URL.Path) {
				limit = uploadLimit
			}
			r.Body = http.MaxBytesReader(w, r.Body, limit)
		}
		next.ServeHTTP(w, r)
	})
}

// withWriteDeadline memasang write deadline pada semua request KECUALI stream pantau penjualan
// agar koneksi streaming real-time tidak terputus oleh WriteTimeout server.
func withWriteDeadline(timeout time.Duration, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if timeout > 0 && r.URL.Path != streamSalesPath {
			rc := http.NewResponseController(w)
			_ = rc.SetWriteDeadline(time.Now().Add(timeout))
		}
		next.ServeHTTP(w, r)
	})
}

// withSecurityHeaders menambahkan header keamanan dasar di sisi backend sebagai lapisan
// pertahanan tambahan di balik reverse proxy.
func withSecurityHeaders(hsts bool, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("Referrer-Policy", "strict-origin-when-cross-origin")
		w.Header().Set("X-Frame-Options", "DENY")
		if hsts {
			w.Header().Set("Strict-Transport-Security", "max-age=31536000; includeSubDomains")
		}
		next.ServeHTTP(w, r)
	})
}
