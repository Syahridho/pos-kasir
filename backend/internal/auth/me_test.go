package auth

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

func TestGetMeEndpointAndCookieIsolation(t *testing.T) {
	empA := db.Employee{
		ID:        uuid.New(),
		StoreID:   10,
		Name:      "Owner A",
		Email:     "owner.a@example.com",
		Role:      "owner",
		Status:    "active",
		IsActive:  true,
		AvatarUrl: "https://example.com/a.png",
	}
	empInactive := db.Employee{
		ID:       uuid.New(),
		StoreID:  10,
		Name:     "Nonaktif",
		Email:    "inactive@example.com",
		Role:     "cashier",
		Status:   "inactive",
		IsActive: false,
	}
	empDeleted := db.Employee{
		ID:        uuid.New(),
		StoreID:   10,
		Name:      "Terhapus",
		Email:     "deleted@example.com",
		Role:      "cashier",
		Status:    "active",
		IsActive:  true,
		DeletedAt: pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}

	store := newFakeStore(empA, empInactive, empDeleted)
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()

	h := NewHandlers(
		Config{
			SessionTTL:          time.Hour,
			RegistrationEnabled: true,
			AllowedOrigins:      []string{"http://localhost:5173"},
		},
		store,
		sessions,
		&fakeVerifier{},
		WithRegTokenStore(regTokens),
	)

	meHandler := RequireSession(store, sessions, http.HandlerFunc(h.Me))

	// 1. Tanpa sesi -> 401
	req := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	rec := httptest.NewRecorder()
	meHandler.ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("tanpa sesi seharusnya 401, dapat %d", rec.Code)
	}

	// 2. Memakai cookie pos_reg_token sebagai sesi -> 401
	rawRegTok := "reg-token-rahasia"
	_ = regTokens.SaveRegToken(context.Background(), hashToken(rawRegTok), RegTokenData{
		Email: "baru@example.com",
		Name:  "Baru",
	}, 15*time.Minute)
	reqReg := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqReg.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawRegTok})
	recReg := httptest.NewRecorder()
	meHandler.ServeHTTP(recReg, reqReg)
	if recReg.Code != http.StatusUnauthorized {
		t.Fatalf("pos_reg_token sebagai sesi seharusnya 401, dapat %d", recReg.Code)
	}

	// 2b. Memakai nilai pos_reg_token di nama cookie pos_session -> tetap 401
	reqForged := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqForged.AddCookie(&http.Cookie{Name: CookieName, Value: rawRegTok})
	recForged := httptest.NewRecorder()
	meHandler.ServeHTTP(recForged, reqForged)
	if recForged.Code != http.StatusUnauthorized {
		t.Fatalf("nilai pos_reg_token dipasang di pos_session seharusnya 401, dapat %d", recForged.Code)
	}

	// 3. Sesi valid -> 200, hanya data sesi sendiri, Cache-Control: no-store
	rawSess := "sess-token-valid-a"
	_ = sessions.SaveSession(context.Background(), hashToken(rawSess), empA.ID, time.Hour)
	reqOK := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqOK.AddCookie(&http.Cookie{Name: CookieName, Value: rawSess})
	recOK := httptest.NewRecorder()
	meHandler.ServeHTTP(recOK, reqOK)
	if recOK.Code != http.StatusOK {
		t.Fatalf("sesi valid seharusnya 200, dapat %d: %s", recOK.Code, recOK.Body.String())
	}
	if cc := recOK.Header().Get("Cache-Control"); cc != "no-store" {
		t.Fatalf("Cache-Control seharusnya no-store, dapat %q", cc)
	}
	var body employeeResponse
	if err := json.Unmarshal(recOK.Body.Bytes(), &body); err != nil {
		t.Fatalf("gagal decode JSON /auth/me: %v", err)
	}
	if body.ID != empA.ID.String() || body.StoreID != 10 || body.Email != empA.Email || body.Role != "owner" {
		t.Fatalf("respons /auth/me tidak sesuai sesi sendiri: %+v", body)
	}

	// 4. Memakai pos_session sebagai pos_reg_token di POST /auth/register-store -> 401
	reqSessAsReg := httptest.NewRequest(http.MethodPost, "/auth/register-store", strings.NewReader(`{"storeName":"Toko Palsu","ownerName":"Tester"}`))
	reqSessAsReg.Header.Set("Content-Type", "application/json")
	reqSessAsReg.AddCookie(&http.Cookie{Name: CookieName, Value: rawSess})
	reqSessAsReg.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawSess})
	recSessAsReg := httptest.NewRecorder()
	h.RegisterStore(recSessAsReg, reqSessAsReg)
	if recSessAsReg.Code != http.StatusUnauthorized {
		t.Fatalf("pos_session dipakai sebagai pos_reg_token seharusnya 401, dapat %d", recSessAsReg.Code)
	}

	// 5. Karyawan dinonaktifkan -> sesi aktif langsung 401
	rawInactive := "sess-inactive"
	_ = sessions.SaveSession(context.Background(), hashToken(rawInactive), empInactive.ID, time.Hour)
	reqInact := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqInact.AddCookie(&http.Cookie{Name: CookieName, Value: rawInactive})
	recInact := httptest.NewRecorder()
	meHandler.ServeHTTP(recInact, reqInact)
	if recInact.Code != http.StatusUnauthorized {
		t.Fatalf("karyawan nonaktif seharusnya 401, dapat %d", recInact.Code)
	}

	// 6. Karyawan dihapus -> sesi aktif langsung 401
	rawDel := "sess-deleted"
	_ = sessions.SaveSession(context.Background(), hashToken(rawDel), empDeleted.ID, time.Hour)
	reqDel := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqDel.AddCookie(&http.Cookie{Name: CookieName, Value: rawDel})
	recDel := httptest.NewRecorder()
	meHandler.ServeHTTP(recDel, reqDel)
	if recDel.Code != http.StatusUnauthorized {
		t.Fatalf("karyawan terhapus seharusnya 401, dapat %d", recDel.Code)
	}

	// 7. Toko ditangguhkan (GetEmployee join stores status='active' mengembalikan ErrNoRows) -> 401
	delete(store.byID, empA.ID)
	reqSusp := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	reqSusp.AddCookie(&http.Cookie{Name: CookieName, Value: rawSess})
	recSusp := httptest.NewRecorder()
	meHandler.ServeHTTP(recSusp, reqSusp)
	if recSusp.Code != http.StatusUnauthorized {
		t.Fatalf("toko ditangguhkan seharusnya 401, dapat %d", recSusp.Code)
	}
}

func TestRegistrationStatusEndpoint(t *testing.T) {
	for _, enabled := range []bool{false, true} {
		h := NewHandlers(
			Config{
				RegistrationEnabled:   enabled,
				RegistrationAllowlist: ParseEmailAllowlist([]string{"secret@example.com"}),
			},
			newFakeStore(),
			newFakeSessionManager(),
			&fakeVerifier{},
		)
		rec := httptest.NewRecorder()
		h.RegistrationStatus(rec, httptest.NewRequest(http.MethodGet, "/auth/registration-status", nil))
		if rec.Code != http.StatusOK {
			t.Fatalf("enabled=%v harap 200, dapat %d", enabled, rec.Code)
		}
		if cc := rec.Header().Get("Cache-Control"); cc != "no-store" {
			t.Fatalf("Cache-Control harus no-store, dapat %q", cc)
		}
		raw := rec.Body.String()
		if strings.Contains(strings.ToLower(raw), "allowlist") || strings.Contains(raw, "secret@example.com") {
			t.Fatalf("respons tidak boleh membocorkan allowlist: %s", raw)
		}
		var body struct {
			Open bool `json:"open"`
		}
		if err := json.Unmarshal(rec.Body.Bytes(), &body); err != nil {
			t.Fatalf("decode JSON gagal: %v", err)
		}
		if body.Open != enabled {
			t.Fatalf("harap open=%v, dapat %v", enabled, body.Open)
		}
	}
}
