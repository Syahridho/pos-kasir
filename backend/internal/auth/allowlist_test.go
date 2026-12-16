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

	"github.com/syahridho/pos/internal/db"
)

func TestRegistrationAllowlistAndRateLimitBehavior(t *testing.T) {
	existingOwner := db.Employee{
		ID:       uuid.New(),
		StoreID:  1,
		Name:     "Owner Lama",
		Email:    "existing@toko.test",
		Role:     "owner",
		Status:   "active",
		IsActive: true,
	}
	invitedCashier := db.Employee{
		ID:       uuid.New(),
		StoreID:  1,
		Name:     "",
		Email:    "invited@toko.test",
		Role:     "cashier",
		Status:   "pending",
		IsActive: true,
	}

	newHarness := func(enabled bool, allowlist []string) (*Handlers, *fakeRegTokenStore, *fakeRL) {
		store := &fakeStoreWithStatus{
			fakeStore:    newFakeStore(existingOwner, invitedCashier),
			storeStatus:  map[int32]string{1: "active"},
			storeDeleted: map[int32]bool{},
		}
		sessions := newFakeSessionManager()
		regTokens := newFakeRegTokenStore()
		rl := newFakeRL()
		verifier := &fakeVerifier{
			profiles: map[string]GoogleProfile{
				"cred-allowed":      {Email: "beta1@example.com", Name: "Beta Satu"},
				"cred-allowed-case": {Email: "BETA1@Example.COM", Name: "Beta Kapital"},
				"cred-outsider":     {Email: "outsider@example.com", Name: "Orang Luar"},
				"cred-existing":     {Email: "existing@toko.test", Name: "Owner Lama"},
				"cred-invited":      {Email: "invited@toko.test", Name: "Kasir Undangan"},
			},
		}
		registrar := &stubRegistrar{}
		h := NewHandlers(
			Config{
				SessionTTL:            time.Hour,
				RegistrationEnabled:   enabled,
				RegistrationAllowlist: ParseEmailAllowlist(allowlist),
				LoginLimitPerMin:      50,
				RegisterLimitPerHour:  5,
				RegisterLimitPerEmail: 3,
			},
			store,
			sessions,
			verifier,
			WithRegTokenStore(regTokens),
			WithStoreRegistrar(registrar),
			WithRateLimiter(rl),
		)
		return h, regTokens, rl
	}

	// 1. Email di dalam allowlist lolos (termasuk beda huruf besar/kecil) + rate limit register TIDAK naik saat /auth/google.
	t.Run("email dalam allowlist lolos dan case-insensitive tanpa memakan rate limit register", func(t *testing.T) {
		h, _, rl := newHarness(true, []string{"  Beta1@Example.com ", "beta2@example.com"})
		req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"cred-allowed-case"}`))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		h.Google(rec, req)
		if rec.Code != http.StatusOK {
			t.Fatalf("harap 200 needs_registration, dapat %d: %s", rec.Code, rec.Body.String())
		}
		var body needsRegistrationResponse
		_ = json.Unmarshal(rec.Body.Bytes(), &body)
		if body.Status != "needs_registration" {
			t.Fatalf("harap needs_registration, dapat %+v", body)
		}

		// Pastikan rate limit register:* belum bertambah saat hanya membuka alur /daftar (/auth/google).
		for k := range rl.counts {
			if strings.HasPrefix(k, "register:") {
				t.Fatalf("rate limit register tidak boleh bertambah saat /auth/google, ditemukan key %q", k)
			}
		}

		// Lanjutkan POST /auth/register-store dengan cookie pos_reg_token -> 201 + rate limit register bertambah.
		var regCookie *http.Cookie
		for _, c := range rec.Result().Cookies() {
			if c.Name == RegCookieName {
				regCookie = c
			}
		}
		if regCookie == nil {
			t.Fatal("cookie pos_reg_token tidak dibuat")
		}
		regReq := httptest.NewRequest(http.MethodPost, "/auth/register-store", strings.NewReader(`{"storeName":"Toko Beta","ownerName":"Beta"}`))
		regReq.Header.Set("Content-Type", "application/json")
		regReq.AddCookie(regCookie)
		regRec := httptest.NewRecorder()
		h.RegisterStore(regRec, regReq)
		if regRec.Code != http.StatusCreated {
			t.Fatalf("harap 201 Created, dapat %d: %s", regRec.Code, regRec.Body.String())
		}
		hasRegisterKey := false
		for k := range rl.counts {
			if strings.HasPrefix(k, "register:") {
				hasRegisterKey = true
			}
		}
		if !hasRegisterKey {
			t.Fatal("rate limit register seharusnya bertambah saat POST /auth/register-store")
		}
	})

	// 2. Email di luar allowlist ditolak 403 di /auth/google (tanpa cookie reg & tanpa sebut allowlist) DAN di /auth/register-store.
	t.Run("email di luar allowlist ditolak generik di kedua endpoint", func(t *testing.T) {
		h, regTokens, _ := newHarness(true, []string{"beta1@example.com"})
		req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"cred-outsider"}`))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		h.Google(rec, req)
		if rec.Code != http.StatusForbidden {
			t.Fatalf("harap 403, dapat %d", rec.Code)
		}
		lowerBody := strings.ToLower(rec.Body.String())
		if strings.Contains(lowerBody, "allowlist") || strings.Contains(lowerBody, "beta") {
			t.Fatalf("pesan error tidak boleh menyebut allowlist/beta: %s", rec.Body.String())
		}
		for _, c := range rec.Result().Cookies() {
			if c.Name == RegCookieName {
				t.Fatal("cookie pos_reg_token tidak boleh dibuat untuk email di luar allowlist")
			}
		}

		// Simulasikan token pendaftaran lama milik outsider -> POST /auth/register-store tetap menolak 403.
		rawTok := "tok-outsider-manual"
		_ = regTokens.SaveRegToken(context.Background(), hashToken(rawTok), RegTokenData{
			Email: "outsider@example.com",
			Name:  "Orang Luar",
		}, 10*time.Minute)
		regReq := httptest.NewRequest(http.MethodPost, "/auth/register-store", strings.NewReader(`{"storeName":"Toko Luar","ownerName":"Luar"}`))
		regReq.Header.Set("Content-Type", "application/json")
		regReq.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawTok})
		regRec := httptest.NewRecorder()
		h.RegisterStore(regRec, regReq)
		if regRec.Code != http.StatusForbidden {
			t.Fatalf("register-store untuk email di luar allowlist harus 403, dapat %d", regRec.Code)
		}
	})

	// 3. Allowlist tidak memengaruhi pengguna lama maupun karyawan undangan (pending).
	t.Run("pengguna lama dan karyawan undangan tetap bisa login walau tidak di allowlist", func(t *testing.T) {
		h, _, _ := newHarness(true, []string{"beta1@example.com"})
		for _, cred := range []string{"cred-existing", "cred-invited"} {
			req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"`+cred+`"}`))
			req.Header.Set("Content-Type", "application/json")
			rec := httptest.NewRecorder()
			h.Google(rec, req)
			if rec.Code != http.StatusOK {
				t.Fatalf("%s seharusnya 200 login sukses, dapat %d: %s", cred, rec.Code, rec.Body.String())
			}
		}
	})

	// 4. Allowlist kosong saat REGISTRATION_ENABLED=true -> terbuka untuk umum.
	t.Run("allowlist kosong berarti terbuka untuk umum", func(t *testing.T) {
		h, _, _ := newHarness(true, nil)
		req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"cred-outsider"}`))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		h.Google(rec, req)
		if rec.Code != http.StatusOK {
			t.Fatalf("allowlist kosong seharusnya mengizinkan needs_registration, dapat %d", rec.Code)
		}
	})

	// 5. REGISTRATION_ENABLED=false -> email di dalam allowlist tetap ditolak.
	t.Run("flag false tetap menolak walau email ada di allowlist", func(t *testing.T) {
		h, _, _ := newHarness(false, []string{"beta1@example.com"})
		req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"cred-allowed"}`))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		h.Google(rec, req)
		if rec.Code != http.StatusForbidden {
			t.Fatalf("flag false harus 403 walau di allowlist, dapat %d", rec.Code)
		}
	})
}

type stubRegistrar struct{}

func (s *stubRegistrar) RegisterStore(_ context.Context, in RegisterStoreInput) (db.Employee, error) {
	return db.Employee{
		ID:       uuid.New(),
		StoreID:  99,
		Name:     in.OwnerName,
		Email:    in.Email,
		Role:     "owner",
		Status:   "active",
		IsActive: true,
	}, nil
}
