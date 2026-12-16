package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/syahridho/pos/internal/db"
)

func TestRegisterStoreRejectsClientRoleAndStoreID(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()

	var captured RegisterStoreInput
	reg := &funcRegistrar{fn: func(_ context.Context, in RegisterStoreInput) (db.Employee, error) {
		captured = in
		return db.Employee{
			ID: uuid.New(), StoreID: 99, Name: in.OwnerName,
			Email: in.Email, Role: "owner", Status: "active", IsActive: true,
		}, nil
	}}

	h := NewHandlers(Config{
		SessionTTL:          time.Hour,
		RegistrationEnabled: true,
	}, store, sessions, &fakeVerifier{},
		WithRegTokenStore(regTokens),
		WithStoreRegistrar(reg),
	)

	makeReq := func(payload map[string]any) *httptest.ResponseRecorder {
		tok, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok), RegTokenData{
			Email:      "ownerbaru@toko.id",
			Name:       "Pemilik Baru",
			AuthMethod: "google",
		}, RegTokenTTL)
		raw, _ := json.Marshal(payload)
		req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewReader(raw))
		req.AddCookie(&http.Cookie{Name: RegCookieName, Value: tok})
		rec := httptest.NewRecorder()
		h.RegisterStore(rec, req)
		return rec
	}

	// 1. Tolak jika klien mengirim field "role".
	if rec := makeReq(map[string]any{
		"storeName": "Kedai Kopi",
		"ownerName": "Pemilik Baru",
		"role":      "owner",
	}); rec.Code != http.StatusBadRequest {
		t.Fatalf("kirim field role harus ditolak 400, dapat %d %s", rec.Code, rec.Body.String())
	}

	// 2. Tolak jika klien mengirim "store_id" atau "storeId".
	for _, key := range []string{"store_id", "storeId"} {
		if rec := makeReq(map[string]any{
			"storeName": "Kedai Kopi",
			"ownerName": "Pemilik Baru",
			key:         1,
		}); rec.Code != http.StatusBadRequest {
			t.Fatalf("kirim field %s harus ditolak 400, dapat %d %s", key, rec.Code, rec.Body.String())
		}
	}

	// 3. Tolak nama toko > 60 karakter.
	if rec := makeReq(map[string]any{
		"storeName": strings.Repeat("A", 61),
		"ownerName": "Pemilik Baru",
	}); rec.Code != http.StatusBadRequest {
		t.Fatalf("nama toko 61 karakter harus ditolak 400, dapat %d %s", rec.Code, rec.Body.String())
	}

	// 4. Request sah dengan telepon opsional -> 201 dan role owner ditentukan server.
	rec := makeReq(map[string]any{
		"storeName": "Kedai Kopi Nusantara",
		"ownerName": "Pemilik Baru",
		"phone":     "0812-3456-7890",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("register-store valid gagal: %d %s", rec.Code, rec.Body.String())
	}
	var resp employeeResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &resp); err != nil {
		t.Fatal(err)
	}
	if resp.Role != "owner" {
		t.Fatalf("role harus owner, dapat %q", resp.Role)
	}
	if captured.Phone != "0812-3456-7890" {
		t.Fatalf("phone tidak diteruskan ke registrar: %q", captured.Phone)
	}
}

func TestAllowlistCaseInsensitiveAndGenericError(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()

	// 1. Flag false -> 403 generik.
	hClosed := NewHandlers(Config{
		SessionTTL:          time.Hour,
		RegistrationEnabled: false,
	}, store, sessions, &fakeVerifier{profiles: map[string]GoogleProfile{
		"tok": {Email: "luar@toko.id", Name: "Luar"},
	}}, WithRegTokenStore(regTokens))

	recClosed := httptest.NewRecorder()
	hClosed.Google(recClosed, httptest.NewRequest(http.MethodPost, "/auth/google",
		strings.NewReader(`{"credential":"tok","intent":"register"}`)))

	// 2. Flag true, tapi email di luar allowlist -> pesan & status HARUS IDENTIK dengan saat ditutup.
	hAllowlist := NewHandlers(Config{
		SessionTTL:            time.Hour,
		RegistrationEnabled:   true,
		RegistrationAllowlist: ParseEmailAllowlist([]string{"Izinkan@Toko.ID"}),
	}, store, sessions, &fakeVerifier{profiles: map[string]GoogleProfile{
		"luar":  {Email: "luar@toko.id", Name: "Luar"},
		"cocok": {Email: "izinkan@toko.id", Name: "Diizinkan"},
	}}, WithRegTokenStore(regTokens))

	recOutside := httptest.NewRecorder()
	hAllowlist.Google(recOutside, httptest.NewRequest(http.MethodPost, "/auth/google",
		strings.NewReader(`{"credential":"luar","intent":"register"}`)))

	if recClosed.Code != http.StatusForbidden || recOutside.Code != http.StatusForbidden {
		t.Fatalf("harapan 403 keduanya: closed=%d outside=%d", recClosed.Code, recOutside.Code)
	}
	if recClosed.Body.String() != recOutside.Body.String() {
		t.Fatalf("pesan luar allowlist harus sama persis dengan saat ditutup: closed=%q outside=%q",
			recClosed.Body.String(), recOutside.Body.String())
	}

	// 3. Beda huruf besar/kecil di allowlist -> lolos needs_registration.
	recMatch := httptest.NewRecorder()
	hAllowlist.Google(recMatch, httptest.NewRequest(http.MethodPost, "/auth/google",
		strings.NewReader(`{"credential":"cocok","intent":"register"}`)))
	if recMatch.Code != http.StatusOK || !strings.Contains(recMatch.Body.String(), "needs_registration") {
		t.Fatalf("email cocok beda kapitalisasi harus needs_registration, dapat %d %s", recMatch.Code, recMatch.Body.String())
	}
}
