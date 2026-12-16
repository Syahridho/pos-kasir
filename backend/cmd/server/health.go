package main

import (
	"context"
	"net/http"
	"time"
)

// newHealthHandler memeriksa kesiapan PostgreSQL dan Redis dengan timeout singkat
// tanpa membocorkan detail error atau alamat internal ke respons HTTP.
func newHealthHandler(
	pingDB func(context.Context) error,
	pingRedis func(context.Context) error,
) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.Header().Set("Cache-Control", "no-store")

		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()

		if pingDB != nil {
			if err := pingDB(ctx); err != nil {
				w.WriteHeader(http.StatusServiceUnavailable)
				_, _ = w.Write([]byte(`{"status":"unavailable"}`))
				return
			}
		}
		if pingRedis != nil {
			if err := pingRedis(ctx); err != nil {
				w.WriteHeader(http.StatusServiceUnavailable)
				_, _ = w.Write([]byte(`{"status":"unavailable"}`))
				return
			}
		}

		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte(`{"status":"ok"}`))
	}
}
