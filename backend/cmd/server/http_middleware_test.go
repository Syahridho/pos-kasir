package main

import (
	"bytes"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestWithMaxBodyBytes(t *testing.T) {
	echoHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, err := io.ReadAll(r.Body)
		if err != nil {
			var maxErr *http.MaxBytesError
			if errors.As(err, &maxErr) {
				http.Error(w, "request terlalu besar", http.StatusRequestEntityTooLarge)
				return
			}
			http.Error(w, "gagal baca body", http.StatusBadRequest)
			return
		}
		w.WriteHeader(http.StatusOK)
	})

	h := withMaxBodyBytes(64, 256, echoHandler)

	// 1. Body normal di endpoint API -> 200
	recOK := httptest.NewRecorder()
	h.ServeHTTP(recOK, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(make([]byte, 32))))
	if recOK.Code != http.StatusOK {
		t.Fatalf("body normal harus 200, dapat %d", recOK.Code)
	}

	// 2. Body melebihi batas default di endpoint API -> 413
	recTooBig := httptest.NewRecorder()
	h.ServeHTTP(recTooBig, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(make([]byte, 128))))
	if recTooBig.Code != http.StatusRequestEntityTooLarge {
		t.Fatalf("body melebihi batas API harus 413, dapat %d", recTooBig.Code)
	}

	// 3. Body 128 byte di endpoint upload (batas 256) -> 200
	recUploadOK := httptest.NewRecorder()
	h.ServeHTTP(recUploadOK, httptest.NewRequest(http.MethodPost, "/upload", bytes.NewReader(make([]byte, 128))))
	if recUploadOK.Code != http.StatusOK {
		t.Fatalf("body upload dalam batas harus 200, dapat %d", recUploadOK.Code)
	}

	// 4. Body 300 byte di endpoint upload (batas 256) -> 413
	recUploadTooBig := httptest.NewRecorder()
	h.ServeHTTP(recUploadTooBig, httptest.NewRequest(http.MethodPost, "/upload", bytes.NewReader(make([]byte, 300))))
	if recUploadTooBig.Code != http.StatusRequestEntityTooLarge {
		t.Fatalf("body upload melebihi batas harus 413, dapat %d", recUploadTooBig.Code)
	}
}

func TestWithSecurityHeaders(t *testing.T) {
	h := withSecurityHeaders(true, http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if rec.Header().Get("X-Content-Type-Options") != "nosniff" {
		t.Fatalf("X-Content-Type-Options hilang")
	}
	if rec.Header().Get("X-Frame-Options") != "DENY" {
		t.Fatalf("X-Frame-Options hilang")
	}
	if rec.Header().Get("Referrer-Policy") != "strict-origin-when-cross-origin" {
		t.Fatalf("Referrer-Policy hilang")
	}
	if rec.Header().Get("Strict-Transport-Security") == "" {
		t.Fatalf("HSTS seharusnya ada saat hsts=true")
	}
}
