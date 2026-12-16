package main

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestHealthHandler(t *testing.T) {
	okPing := func(context.Context) error { return nil }
	failDB := func(context.Context) error { return errors.New("pq: password authentication failed for host 10.0.0.5") }
	failRedis := func(context.Context) error { return errors.New("dial tcp 10.0.0.6:6379: connection refused") }

	// 1. DB & Redis sehat -> 200 ok
	rec := httptest.NewRecorder()
	newHealthHandler(okPing, okPing)(rec, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if rec.Code != http.StatusOK || rec.Body.String() != `{"status":"ok"}` {
		t.Fatalf("harap 200 ok, dapat %d %s", rec.Code, rec.Body.String())
	}
	if rec.Header().Get("Cache-Control") != "no-store" {
		t.Fatalf("Cache-Control harus no-store, dapat %q", rec.Header().Get("Cache-Control"))
	}

	// 2. DB gagal -> 503 unavailable tanpa bocor detail internal
	recDB := httptest.NewRecorder()
	newHealthHandler(failDB, okPing)(recDB, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if recDB.Code != http.StatusServiceUnavailable || strings.Contains(recDB.Body.String(), "10.0.0.5") {
		t.Fatalf("DB gagal harus 503 generik, dapat %d %s", recDB.Code, recDB.Body.String())
	}

	// 3. Redis gagal -> 503 unavailable tanpa bocor detail internal
	recRedis := httptest.NewRecorder()
	newHealthHandler(okPing, failRedis)(recRedis, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if recRedis.Code != http.StatusServiceUnavailable || strings.Contains(recRedis.Body.String(), "6379") {
		t.Fatalf("Redis gagal harus 503 generik, dapat %d %s", recRedis.Code, recRedis.Body.String())
	}
}
