package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

type fakeRegTokenStore struct {
	mu     sync.Mutex
	tokens map[string]struct {
		data    RegTokenData
		expires time.Time
	}
}

func newFakeRegTokenStore() *fakeRegTokenStore {
	return &fakeRegTokenStore{
		tokens: map[string]struct {
			data    RegTokenData
			expires time.Time
		}{},
	}
}

func (s *fakeRegTokenStore) SaveRegToken(_ context.Context, tokenHash string, data RegTokenData, ttl time.Duration) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.tokens[tokenHash] = struct {
		data    RegTokenData
		expires time.Time
	}{data: data, expires: time.Now().Add(ttl)}
	return nil
}

func (s *fakeRegTokenStore) ConsumeRegToken(_ context.Context, tokenHash string) (RegTokenData, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	entry, ok := s.tokens[tokenHash]
	if !ok {
		return RegTokenData{}, ErrRegTokenInvalid
	}
	delete(s.tokens, tokenHash) // sekali pakai atomik
	if time.Now().After(entry.expires) {
		return RegTokenData{}, ErrRegTokenInvalid
	}
	return entry.data, nil
}

type fakeRL struct {
	mu     sync.Mutex
	counts map[string]int
}

func newFakeRL() *fakeRL {
	return &fakeRL{counts: map[string]int{}}
}

func (r *fakeRL) Allow(_ context.Context, key string, limit int, _ time.Duration) (bool, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.counts[key]++
	return r.counts[key] <= limit, nil
}

type fakeStoreWithStatus struct {
	*fakeStore
	storeStatus  map[int32]string
	storeDeleted map[int32]bool
}

func (f *fakeStoreWithStatus) GetEmployeeWithStoreByEmail(ctx context.Context, email string) (db.GetEmployeeWithStoreByEmailRow, error) {
	row, err := f.fakeStore.GetEmployeeWithStoreByEmail(ctx, email)
	if err != nil {
		return row, err
	}
	if st, ok := f.storeStatus[row.StoreID]; ok {
		row.StoreStatus = st
	}
	if f.storeDeleted[row.StoreID] {
		row.StoreDeletedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	}
	return row, nil
}

type fakeAtomicRegistrar struct {
	mu           sync.Mutex
	nextStoreID  int32
	stores       map[int32]string
	activeEmails map[string]int32
	failStep     bool
}

func newFakeAtomicRegistrar() *fakeAtomicRegistrar {
	return &fakeAtomicRegistrar{
		nextStoreID:  2,
		stores:       map[int32]string{1: "Toko #1"},
		activeEmails: map[string]int32{"owner1@toko.id": 1},
	}
}

func (r *fakeAtomicRegistrar) RegisterStore(_ context.Context, in RegisterStoreInput) (db.Employee, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.failStep {
		// Simulasi kegagalan di tengah transaksi: rollback total, tidak ada store yatim.
		return db.Employee{}, pgx.ErrTxClosed
	}
	email := strings.ToLower(strings.TrimSpace(in.Email))
	if _, exists := r.activeEmails[email]; exists {
		return db.Employee{}, ErrEmailAlreadyRegistered
	}
	sid := r.nextStoreID
	r.nextStoreID++
	r.stores[sid] = in.StoreName
	r.activeEmails[email] = sid
	return db.Employee{
		ID:        uuid.New(),
		StoreID:   sid,
		Name:      in.OwnerName,
		Email:     email,
		Role:      "owner",
		Status:    "active",
		IsActive:  true,
		AvatarUrl: in.AvatarURL,
	}, nil
}

func TestGoogleLoginThreeConditionsAndStoreStatus(t *testing.T) {
	activeEmp := activeEmployee()
	activeEmp.Email = "active@toko.id"

	pendingEmp := activeEmployee()
	pendingEmp.ID = uuid.New()
	pendingEmp.Email = "pending@toko.id"
	pendingEmp.Name = ""
	pendingEmp.Status = "pending"

	inactiveEmp := activeEmployee()
	inactiveEmp.ID = uuid.New()
	inactiveEmp.Email = "inactive@toko.id"
	inactiveEmp.Status = "inactive"
	inactiveEmp.IsActive = false

	deletedEmp := activeEmployee()
	deletedEmp.ID = uuid.New()
	deletedEmp.Email = "deleted@toko.id"
	deletedEmp.DeletedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}

	suspendedEmp := activeEmployee()
	suspendedEmp.ID = uuid.New()
	suspendedEmp.StoreID = 99
	suspendedEmp.Email = "suspended@toko.id"

	st := &fakeStoreWithStatus{
		fakeStore:    newFakeStore(activeEmp, pendingEmp, inactiveEmp, deletedEmp, suspendedEmp),
		storeStatus:  map[int32]string{1: "active", 99: "suspended"},
		storeDeleted: map[int32]bool{},
	}

	callGoogle := func(h *Handlers, email string) *httptest.ResponseRecorder {
		h.verifier = &fakeVerifier{profiles: map[string]GoogleProfile{
			"tok": {Email: email, Name: "Nama Google", AvatarURL: "https://img/a.jpg"},
		}}
		req := httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewBufferString(`{"credential":"tok"}`))
		rec := httptest.NewRecorder()
		h.Google(rec, req)
		return rec
	}

	t.Run("flag false: email baru ditolak 403 seperti perilaku lama", func(t *testing.T) {
		h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: false}, st, newFakeSessionManager(), &fakeVerifier{}, WithRegTokenStore(newFakeRegTokenStore()))
		rec := callGoogle(h, "baru@example.com")
		if rec.Code != http.StatusForbidden {
			t.Fatalf("status = %d, mau 403", rec.Code)
		}
		if !strings.Contains(rec.Body.String(), "Akun belum terdaftar") {
			t.Fatalf("body salah: %s", rec.Body.String())
		}
	})

	t.Run("flag true: email baru dan karyawan deleted_at dapat needs_registration + cookie pos_reg_token", func(t *testing.T) {
		for _, em := range []string{"baru@example.com", "deleted@toko.id"} {
			regTokens := newFakeRegTokenStore()
			sessions := newFakeSessionManager()
			h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, st, sessions, &fakeVerifier{}, WithRegTokenStore(regTokens))
			rec := callGoogle(h, em)
			if rec.Code != http.StatusOK {
				t.Fatalf("email %s: status = %d, mau 200, body=%s", em, rec.Code, rec.Body.String())
			}
			if len(sessions.sessions) != 0 {
				t.Fatalf("email %s: tidak boleh membuat sesi login sebelum register-store", em)
			}
			var body needsRegistrationResponse
			_ = json.Unmarshal(rec.Body.Bytes(), &body)
			if body.Status != "needs_registration" || body.Profile.Email != em {
				t.Fatalf("response salah: %+v", body)
			}
			var regCookie *http.Cookie
			for _, c := range rec.Result().Cookies() {
				if c.Name == RegCookieName {
					regCookie = c
				}
			}
			if regCookie == nil || !regCookie.HttpOnly || regCookie.SameSite != http.SameSiteStrictMode || regCookie.Path != "/auth" || regCookie.MaxAge != 900 {
				t.Fatalf("cookie pos_reg_token tidak sesuai spesifikasi: %+v", regCookie)
			}
		}
	})

	t.Run("flag true: pending diaktifkan dan langsung masuk toko pengundang, bukan daftar toko", func(t *testing.T) {
		sessions := newFakeSessionManager()
		h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, st, sessions, &fakeVerifier{}, WithRegTokenStore(newFakeRegTokenStore()))
		rec := callGoogle(h, "pending@toko.id")
		if rec.Code != http.StatusOK || len(sessions.sessions) != 1 {
			t.Fatalf("pending login gagal: status=%d sessions=%d body=%s", rec.Code, len(sessions.sessions), rec.Body.String())
		}
		if strings.Contains(rec.Body.String(), "needs_registration") {
			t.Fatalf("karyawan pending tidak boleh diarahkan ke pendaftaran: %s", rec.Body.String())
		}
	})

	t.Run("flag true: inactive ditolak 403, tidak diarahkan ke pendaftaran", func(t *testing.T) {
		h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, st, newFakeSessionManager(), &fakeVerifier{}, WithRegTokenStore(newFakeRegTokenStore()))
		rec := callGoogle(h, "inactive@toko.id")
		if rec.Code != http.StatusForbidden {
			t.Fatalf("inactive harus 403, dapat %d", rec.Code)
		}
		if !strings.Contains(rec.Body.String(), "Akun Anda dinonaktifkan") {
			t.Fatalf("pesan inactive salah: %s", rec.Body.String())
		}
	})

	t.Run("toko suspended ditolak 403", func(t *testing.T) {
		h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, st, newFakeSessionManager(), &fakeVerifier{}, WithRegTokenStore(newFakeRegTokenStore()))
		rec := callGoogle(h, "suspended@toko.id")
		if rec.Code != http.StatusForbidden {
			t.Fatalf("toko suspended harus 403, dapat %d", rec.Code)
		}
	})
}

func TestRegisterStoreFlowTokenSecurityAndConcurrency(t *testing.T) {
	st := &fakeStoreWithStatus{fakeStore: newFakeStore(), storeStatus: map[int32]string{}}

	t.Run("flag false -> 404", func(t *testing.T) {
		h := NewHandlers(Config{RegistrationEnabled: false}, st, newFakeSessionManager(), &fakeVerifier{})
		rec := httptest.NewRecorder()
		h.RegisterStore(rec, httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Warung A","ownerName":"Budi"}`)))
		if rec.Code != http.StatusNotFound {
			t.Fatalf("status = %d, mau 404", rec.Code)
		}
	})

	t.Run("pos_reg_token tidak boleh diterima RequireSession", func(t *testing.T) {
		regTokens := newFakeRegTokenStore()
		sessions := newFakeSessionManager()
		rawToken, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(rawToken), RegTokenData{Email: "x@example.com"}, RegTokenTTL)

		req := httptest.NewRequest(http.MethodPost, "/pos.v1.ProductService/ListProducts", nil)
		req.AddCookie(&http.Cookie{Name: CookieName, Value: rawToken})
		req.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawToken})
		rec := httptest.NewRecorder()
		RequireSession(st, sessions, http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			w.WriteHeader(http.StatusOK)
		})).ServeHTTP(rec, req)
		if rec.Code != http.StatusUnauthorized {
			t.Fatalf("RequireSession menerima pos_reg_token: status=%d", rec.Code)
		}
	})

	t.Run("sukses, sekali pakai, kedaluwarsa, email dari token bukan body, validasi nama", func(t *testing.T) {
		regTokens := newFakeRegTokenStore()
		sessions := newFakeSessionManager()
		reg := newFakeAtomicRegistrar()
		h := NewHandlers(
			Config{SessionTTL: time.Hour, RegistrationEnabled: true},
			st, sessions, &fakeVerifier{},
			WithRegTokenStore(regTokens),
			WithStoreRegistrar(reg),
		)

		rawTok, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(rawTok), RegTokenData{
			Email: "newowner@example.com", Name: "Rina", AvatarURL: "https://img/r.jpg",
		}, RegTokenTTL)

		// Body mencoba menyisipkan email lain -> harus diabaikan, tetap memakai email dari token.
		req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"  Kopi Rina  ","ownerName":"Rina Sari","email":"spoof@evil.com"}`))
		req.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawTok})
		rec := httptest.NewRecorder()
		h.RegisterStore(rec, req)
		if rec.Code != http.StatusCreated {
			t.Fatalf("register-store gagal: status=%d body=%s", rec.Code, rec.Body.String())
		}
		var out employeeResponse
		_ = json.Unmarshal(rec.Body.Bytes(), &out)
		if out.Email != "newowner@example.com" || out.Role != "owner" || len(sessions.sessions) != 1 {
			t.Fatalf("hasil register salah: out=%+v sessions=%d", out, len(sessions.sessions))
		}

		// Pakai ulang token yang sama -> 401 (sekali pakai).
		reqReuse := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Kopi 2","ownerName":"Rina"}`))
		reqReuse.AddCookie(&http.Cookie{Name: RegCookieName, Value: rawTok})
		recReuse := httptest.NewRecorder()
		h.RegisterStore(recReuse, reqReuse)
		if recReuse.Code != http.StatusUnauthorized {
			t.Fatalf("token dipakai ulang harus 401, dapat %d", recReuse.Code)
		}

		// Token kedaluwarsa -> 401.
		expTok, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(expTok), RegTokenData{Email: "exp@example.com"}, -time.Second)
		reqExp := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Kopi Exp","ownerName":"Exp"}`))
		reqExp.AddCookie(&http.Cookie{Name: RegCookieName, Value: expTok})
		recExp := httptest.NewRecorder()
		h.RegisterStore(recExp, reqExp)
		if recExp.Code != http.StatusUnauthorized {
			t.Fatalf("token kedaluwarsa harus 401, dapat %d", recExp.Code)
		}

		// Validasi nama toko karakter kontrol ditolak -> 400.
		badTok, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(badTok), RegTokenData{Email: "ctrl@example.com"}, RegTokenTTL)
		reqCtrl := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString("{\"storeName\":\"Toko\\u0000Evil\",\"ownerName\":\"Budi\"}"))
		reqCtrl.AddCookie(&http.Cookie{Name: RegCookieName, Value: badTok})
		recCtrl := httptest.NewRecorder()
		h.RegisterStore(recCtrl, reqCtrl)
		if recCtrl.Code != http.StatusBadRequest {
			t.Fatalf("nama kontrol harus 400, dapat %d", recCtrl.Code)
		}
	})

	t.Run("race condition dua pendaftaran bersamaan email sama: hanya 1 sukses, tidak ada toko yatim", func(t *testing.T) {
		regTokens := newFakeRegTokenStore()
		sessions := newFakeSessionManager()
		reg := newFakeAtomicRegistrar()
		h := NewHandlers(
			Config{SessionTTL: time.Hour, RegistrationEnabled: true},
			st, sessions, &fakeVerifier{},
			WithRegTokenStore(regTokens),
			WithStoreRegistrar(reg),
		)

		tok1, _ := newToken()
		tok2, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok1), RegTokenData{Email: "race@example.com", Name: "Race"}, RegTokenTTL)
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok2), RegTokenData{Email: "race@example.com", Name: "Race"}, RegTokenTTL)

		var wg sync.WaitGroup
		codes := make([]int, 2)
		for i, tok := range []string{tok1, tok2} {
			wg.Add(1)
			go func(idx int, token string) {
				defer wg.Done()
				req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Toko Race","ownerName":"Race Owner"}`))
				req.AddCookie(&http.Cookie{Name: RegCookieName, Value: token})
				rec := httptest.NewRecorder()
				h.RegisterStore(rec, req)
				codes[idx] = rec.Code
			}(i, tok)
		}
		wg.Wait()

		okCount, conflictCount := 0, 0
		for _, c := range codes {
			if c == http.StatusCreated {
				okCount++
			} else if c == http.StatusConflict {
				conflictCount++
			}
		}
		if okCount != 1 || conflictCount != 1 {
			t.Fatalf("harus 1 Created dan 1 Conflict, dapat %v", codes)
		}
		if len(reg.stores) != 2 { // Toko #1 + 1 toko baru (tidak ada toko yatim)
			t.Fatalf("jumlah toko harus 2 (tidak ada toko yatim), dapat %d", len(reg.stores))
		}
	})

	t.Run("kegagalan di tengah transaksi rollback total", func(t *testing.T) {
		regTokens := newFakeRegTokenStore()
		reg := newFakeAtomicRegistrar()
		reg.failStep = true
		h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, st, newFakeSessionManager(), &fakeVerifier{}, WithRegTokenStore(regTokens), WithStoreRegistrar(reg))
		tok, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok), RegTokenData{Email: "fail@example.com"}, RegTokenTTL)

		req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Toko Gagal","ownerName":"Gagal"}`))
		req.AddCookie(&http.Cookie{Name: RegCookieName, Value: tok})
		rec := httptest.NewRecorder()
		h.RegisterStore(rec, req)
		if rec.Code != http.StatusInternalServerError || len(reg.stores) != 1 {
			t.Fatalf("transaksi gagal harus 500 dan tidak menyisakan toko: code=%d stores=%d", rec.Code, len(reg.stores))
		}
	})
}

func TestRateLimitTrustedProxyAndAuthCSRF(t *testing.T) {
	t.Run("ClientIP tanpa TRUSTED_PROXIES mengabaikan X-Forwarded-For palsu", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodPost, "/auth/google", nil)
		req.RemoteAddr = "203.0.113.5:54321"
		req.Header.Set("X-Forwarded-For", "1.2.3.4")
		if got := ClientIP(req, nil); got != "203.0.113.5" {
			t.Fatalf("ClientIP = %q, mau 203.0.113.5", got)
		}
	})

	t.Run("ClientIP dengan TRUSTED_PROXIES mengambil IP asli klien di balik proxy", func(t *testing.T) {
		trusted, err := ParseTrustedProxies([]string{"127.0.0.1", "10.0.0.0/8"})
		if err != nil {
			t.Fatal(err)
		}
		req := httptest.NewRequest(http.MethodPost, "/auth/google", nil)
		req.RemoteAddr = "127.0.0.1:12345"
		req.Header.Set("X-Forwarded-For", "198.51.100.7, 10.0.0.2")
		if got := ClientIP(req, trusted); got != "198.51.100.7" {
			t.Fatalf("ClientIP = %q, mau 198.51.100.7", got)
		}
	})

	t.Run("rate limit per IP dan per email di register-store", func(t *testing.T) {
		rl := newFakeRL()
		regTokens := newFakeRegTokenStore()
		reg := newFakeAtomicRegistrar()
		h := NewHandlers(
			Config{SessionTTL: time.Hour, RegistrationEnabled: true, RegisterLimitPerHour: 2, RegisterLimitPerEmail: 1},
			&fakeStoreWithStatus{fakeStore: newFakeStore()}, newFakeSessionManager(), &fakeVerifier{},
			WithRegTokenStore(regTokens), WithStoreRegistrar(reg), WithRateLimiter(rl),
		)

		// Email sama percobaan ke-2 kena limit email (429).
		for i := 0; i < 2; i++ {
			tok, _ := newToken()
			_ = regTokens.SaveRegToken(context.Background(), hashToken(tok), RegTokenData{Email: "same@example.com"}, RegTokenTTL)
			req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Toko S","ownerName":"Owner S"}`))
			req.RemoteAddr = "198.51.100.10:1111"
			req.AddCookie(&http.Cookie{Name: RegCookieName, Value: tok})
			rec := httptest.NewRecorder()
			h.RegisterStore(rec, req)
			if i == 0 && rec.Code != http.StatusCreated {
				t.Fatalf("percobaan 1 harus 201, dapat %d", rec.Code)
			}
			if i == 1 && rec.Code != http.StatusTooManyRequests {
				t.Fatalf("percobaan 2 email sama harus 429, dapat %d", rec.Code)
			}
		}

		// Percobaan ke-3 dari IP yang sama (bahkan dengan X-Forwarded-For palsu) -> kena limit IP (429).
		tok3, _ := newToken()
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok3), RegTokenData{Email: "other@example.com"}, RegTokenTTL)
		req3 := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewBufferString(`{"storeName":"Toko 3","ownerName":"Owner 3"}`))
		req3.RemoteAddr = "198.51.100.10:2222"
		req3.Header.Set("X-Forwarded-For", "8.8.8.8") // palsu, harus diabaikan
		req3.AddCookie(&http.Cookie{Name: RegCookieName, Value: tok3})
		rec3 := httptest.NewRecorder()
		h.RegisterStore(rec3, req3)
		if rec3.Code != http.StatusTooManyRequests {
			t.Fatalf("percobaan ke-3 dari IP sama harus 429, dapat %d", rec3.Code)
		}
	})

	t.Run("CSRF CheckAuthCSRF menolak origin asing atau kosong", func(t *testing.T) {
		okHandler := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(http.StatusOK) })
		h := CheckAuthCSRF([]string{"http://localhost:5173"}, okHandler)

		cases := []struct {
			name    string
			origin  string
			referer string
			want    int
		}{
			{"tanpa origin dan referer", "", "", http.StatusForbidden},
			{"origin asing", "https://evil.example", "", http.StatusForbidden},
			{"referer asing", "", "https://evil.example/login", http.StatusForbidden},
			{"origin diizinkan", "http://localhost:5173", "", http.StatusOK},
			{"referer diizinkan saat origin kosong", "", "http://localhost:5173/login", http.StatusOK},
		}
		for _, tc := range cases {
			req := httptest.NewRequest(http.MethodPost, "/auth/register-store", nil)
			if tc.origin != "" {
				req.Header.Set("Origin", tc.origin)
			}
			if tc.referer != "" {
				req.Header.Set("Referer", tc.referer)
			}
			rec := httptest.NewRecorder()
			h.ServeHTTP(rec, req)
			if rec.Code != tc.want {
				t.Fatalf("%s: status=%d, mau %d", tc.name, rec.Code, tc.want)
			}
		}
	})
}
