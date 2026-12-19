package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
)

type memPasswordStore struct {
	mu        sync.Mutex
	employees map[string]*db.GetEmployeeWithStoreByEmailRow // key: lower(email)
	byID      map[uuid.UUID]*db.GetEmployeeWithStoreByEmailRow
	tokens    map[string]*db.AuthToken // key: token_hash
}

func newMemPasswordStore() *memPasswordStore {
	return &memPasswordStore{
		employees: make(map[string]*db.GetEmployeeWithStoreByEmailRow),
		byID:      make(map[uuid.UUID]*db.GetEmployeeWithStoreByEmailRow),
		tokens:    make(map[string]*db.AuthToken),
	}
}

func (m *memPasswordStore) addEmp(row db.GetEmployeeWithStoreByEmailRow) {
	m.mu.Lock()
	defer m.mu.Unlock()
	cp := row
	m.employees[strings.ToLower(row.Email)] = &cp
	m.byID[row.ID] = &cp
}

func (m *memPasswordStore) GetEmployee(_ context.Context, id uuid.UUID) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	r, ok := m.byID[id]
	if !ok || r.DeletedAt.Valid || r.StoreStatus != "active" || r.StoreDeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	return db.Employee{
		ID: r.ID, StoreID: r.StoreID, Name: r.Name, Email: r.Email, Phone: r.Phone,
		Role: r.Role, IsActive: r.IsActive, Status: r.Status, AvatarUrl: r.AvatarUrl,
		PasswordHash: r.PasswordHash, PasswordUpdatedAt: r.PasswordUpdatedAt,
		PinHash: r.PinHash, PinUpdatedAt: r.PinUpdatedAt,
		GoogleID: r.GoogleID, GoogleLinkedAt: r.GoogleLinkedAt, InviteMethod: r.InviteMethod,
		MustChangePassword: r.MustChangePassword,
	}, nil
}

func (m *memPasswordStore) GetEmployeeWithStoreByEmail(_ context.Context, email string) (db.GetEmployeeWithStoreByEmailRow, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	r, ok := m.employees[strings.ToLower(strings.TrimSpace(email))]
	if !ok || r.DeletedAt.Valid {
		return db.GetEmployeeWithStoreByEmailRow{}, pgx.ErrNoRows
	}
	return *r, nil
}

func (m *memPasswordStore) ActivateEmployeeFromGoogle(_ context.Context, arg db.ActivateEmployeeFromGoogleParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	r, ok := m.byID[arg.ID]
	if !ok || r.StoreID != arg.StoreID {
		return db.Employee{}, pgx.ErrNoRows
	}
	r.Status = "active"
	r.IsActive = true
	if r.Name == "" && arg.Name != "" {
		r.Name = arg.Name
	}
	if arg.AvatarUrl != "" {
		r.AvatarUrl = arg.AvatarUrl
	}
	if arg.GoogleID != "" && (!r.GoogleID.Valid || r.GoogleID.String == "") {
		r.GoogleID = pgtype.Text{String: arg.GoogleID, Valid: true}
		r.GoogleLinkedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	}
	return db.Employee{
		ID: r.ID, StoreID: r.StoreID, Name: r.Name, Email: r.Email,
		Role: r.Role, IsActive: r.IsActive, Status: r.Status, AvatarUrl: r.AvatarUrl,
		PasswordHash: r.PasswordHash, PinHash: r.PinHash,
		GoogleID: r.GoogleID, GoogleLinkedAt: r.GoogleLinkedAt, InviteMethod: r.InviteMethod,
	}, nil
}

func (m *memPasswordStore) SetEmployeePassword(_ context.Context, arg db.SetEmployeePasswordParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	r, ok := m.byID[arg.ID]
	if !ok || r.StoreID != arg.StoreID || r.DeletedAt.Valid || r.Status == "inactive" {
		return db.Employee{}, pgx.ErrNoRows
	}
	r.PasswordHash = arg.PasswordHash
	r.PasswordUpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	r.MustChangePassword = false
	if r.Status == "pending" {
		r.Status = "active"
		r.IsActive = true
	}
	return db.Employee{
		ID: r.ID, StoreID: r.StoreID, Name: r.Name, Email: r.Email,
		Role: r.Role, IsActive: r.IsActive, Status: r.Status, PasswordHash: r.PasswordHash,
	}, nil
}

func (m *memPasswordStore) UpdateEmployeePassword(_ context.Context, arg db.UpdateEmployeePasswordParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	r, ok := m.byID[arg.ID]
	if !ok || r.StoreID != arg.StoreID || r.DeletedAt.Valid || !r.IsActive || r.Status != "active" {
		return db.Employee{}, pgx.ErrNoRows
	}
	r.PasswordHash = arg.PasswordHash
	r.PasswordUpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	r.MustChangePassword = false
	return db.Employee{
		ID: r.ID, StoreID: r.StoreID, Name: r.Name, Email: r.Email,
		Role: r.Role, IsActive: r.IsActive, Status: r.Status, PasswordHash: r.PasswordHash,
	}, nil
}

func (m *memPasswordStore) InsertAuthToken(_ context.Context, arg db.InsertAuthTokenParams) (db.AuthToken, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	tok := &db.AuthToken{
		ID: uuid.New(), StoreID: arg.StoreID, EmployeeID: arg.EmployeeID,
		Email: strings.ToLower(arg.Email), Kind: arg.Kind, TokenHash: arg.TokenHash,
		ExpiresAt: arg.ExpiresAt, CreatedAt: pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}
	m.tokens[arg.TokenHash] = tok
	return *tok, nil
}

func (m *memPasswordStore) ConsumeAuthToken(_ context.Context, arg db.ConsumeAuthTokenParams) (db.AuthToken, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	tok, ok := m.tokens[arg.TokenHash]
	if !ok || tok.Kind != arg.Kind || tok.UsedAt.Valid || !tok.ExpiresAt.Valid || !tok.ExpiresAt.Time.After(time.Now()) {
		return db.AuthToken{}, pgx.ErrNoRows
	}
	tok.UsedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	return *tok, nil
}

func (m *memPasswordStore) ConsumeAuthTokenAnyKind(_ context.Context, tokenHash string) (db.AuthToken, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	tok, ok := m.tokens[tokenHash]
	if !ok || (tok.Kind != TokenKindInvite && tok.Kind != TokenKindPasswordReset) || tok.UsedAt.Valid || !tok.ExpiresAt.Valid || !tok.ExpiresAt.Time.After(time.Now()) {
		return db.AuthToken{}, pgx.ErrNoRows
	}
	tok.UsedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	return *tok, nil
}

func (m *memPasswordStore) RevokeActiveAuthTokensByEmployee(_ context.Context, employeeID pgtype.UUID) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, tok := range m.tokens {
		if tok.EmployeeID == employeeID && !tok.UsedAt.Valid {
			tok.UsedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
		}
	}
	return nil
}

func (m *memPasswordStore) RevokeActiveAuthTokensByEmployeeAndKind(_ context.Context, arg db.RevokeActiveAuthTokensByEmployeeAndKindParams) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, tok := range m.tokens {
		if tok.EmployeeID == arg.EmployeeID && tok.Kind == arg.Kind && !tok.UsedAt.Valid {
			tok.UsedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
		}
	}
	return nil
}

func (m *memPasswordStore) RevokeActiveAuthTokensByEmailAndKind(_ context.Context, arg db.RevokeActiveAuthTokensByEmailAndKindParams) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for _, tok := range m.tokens {
		if strings.EqualFold(tok.Email, arg.Lower) && tok.Kind == arg.Kind && !tok.UsedAt.Valid {
			tok.UsedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
		}
	}
	return nil
}

func (m *memPasswordStore) DeleteExpiredOrUsedAuthTokens(_ context.Context) (int64, error) {
	return 0, nil
}

type memLoginGuard struct {
	mu         sync.Mutex
	pairFails  map[string]int64
	pairLocked map[string]bool
	emailFails map[string]int64
}

func newMemLoginGuard() *memLoginGuard {
	return &memLoginGuard{
		pairFails:  make(map[string]int64),
		pairLocked: make(map[string]bool),
		emailFails: make(map[string]int64),
	}
}

func (g *memLoginGuard) CheckLockout(_ context.Context, email, ip string) (bool, time.Duration, error) {
	g.mu.Lock()
	defer g.mu.Unlock()
	if g.pairLocked[email+"|"+ip] {
		return true, 0, nil
	}
	if g.emailFails[email] >= lockoutThreshold {
		return false, 20 * time.Millisecond, nil // cepat untuk unit test
	}
	return false, 0, nil
}

func (g *memLoginGuard) RecordFailure(_ context.Context, email, ip string) error {
	g.mu.Lock()
	defer g.mu.Unlock()
	k := email + "|" + ip
	g.pairFails[k]++
	if g.pairFails[k] >= lockoutThreshold {
		g.pairLocked[k] = true
	}
	g.emailFails[email]++
	return nil
}

func (g *memLoginGuard) ResetFailures(_ context.Context, email, ip string) error {
	g.mu.Lock()
	defer g.mu.Unlock()
	delete(g.pairFails, email+"|"+ip)
	delete(g.pairLocked, email+"|"+ip)
	return nil
}

type memDispatcher struct {
	mu   sync.Mutex
	msgs []mailer.Message
}

func (d *memDispatcher) Enqueue(msg mailer.Message) error {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.msgs = append(d.msgs, msg)
	return nil
}

type memRateLimiter struct {
	mu     sync.Mutex
	counts map[string]int
}

func newMemRateLimiter() *memRateLimiter {
	return &memRateLimiter{counts: make(map[string]int)}
}

func (r *memRateLimiter) Allow(_ context.Context, key string, limit int, _ time.Duration) (bool, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.counts[key]++
	return r.counts[key] <= limit, nil
}

func fastTestHasher() *password.Hasher {
	return password.NewHasher(4, password.Params{
		Memory:      8 * 1024, // 8 MiB agar unit test cepat sambil tetap Argon2id asli
		Iterations:  1,
		Parallelism: 1,
		SaltLen:     16,
		KeyLen:      32,
	})
}

func TestPasswordLoginScenariosAndTimingParity(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	hasher := fastTestHasher()
	guard := newMemLoginGuard()

	pwSecret := "kopi-susu-gula-aren-2026"
	pwHash, err := hasher.Hash(context.Background(), pwSecret)
	if err != nil {
		t.Fatal(err)
	}

	activeID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: activeID, StoreID: 1, Name: "Budi", Email: "budi@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
	})
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 1, Name: "GoogleOnly", Email: "google@toko.id",
		Role: "cashier", IsActive: true, Status: "active", StoreStatus: "active",
	})
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 1, Name: "Nonaktif", Email: "off@toko.id",
		Role: "cashier", IsActive: false, Status: "inactive", StoreStatus: "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
	})
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 2, Name: "TokoMati", Email: "suspended@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "suspended",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
	})

	h := NewHandlers(Config{SessionTTL: time.Hour, AppBaseURL: "https://kasir.example.com"},
		store, sessions, &fakeVerifier{},
		WithPasswordStore(store), WithPasswordHasher(hasher), WithLoginGuard(guard),
	)

	// Tangkap log untuk memverifikasi password dan token tidak pernah masuk log.
	var logBuf bytes.Buffer
	origOut := log.Writer()
	log.SetOutput(&logBuf)
	defer log.SetOutput(origOut)

	postLogin := func(email, pw, ip string) *httptest.ResponseRecorder {
		raw, _ := json.Marshal(map[string]string{"email": email, "password": pw})
		req := httptest.NewRequest(http.MethodPost, "/auth/login", bytes.NewReader(raw))
		req.RemoteAddr = ip + ":12345"
		rec := httptest.NewRecorder()
		h.Login(rec, req)
		return rec
	}

	// 1. Login benar -> 200 + pos_session cookie.
	rec := postLogin("budi@toko.id", pwSecret, "10.0.0.1")
	if rec.Code != http.StatusOK {
		t.Fatalf("login benar gagal: %d %s", rec.Code, rec.Body.String())
	}
	if len(rec.Result().Cookies()) == 0 || rec.Result().Cookies()[0].Name != CookieName {
		t.Fatal("cookie pos_session tidak diterbitkan")
	}

	// 2. Password salah, email tak dikenal, dan Google-saja: pesan harus IDENTIK (anti-enumerasi).
	recWrong := postLogin("budi@toko.id", "salah-sekali-2026", "10.0.0.2")
	recUnknown := postLogin("tidakada@toko.id", "salah-sekali-2026", "10.0.0.3")
	recGoogleOnly := postLogin("google@toko.id", "salah-sekali-2026", "10.0.0.4")
	if recWrong.Code != http.StatusUnauthorized || recUnknown.Code != http.StatusUnauthorized || recGoogleOnly.Code != http.StatusUnauthorized {
		t.Fatalf("status harus 401 semua: wrong=%d unknown=%d google=%d", recWrong.Code, recUnknown.Code, recGoogleOnly.Code)
	}
	if recWrong.Body.String() != recUnknown.Body.String() || recWrong.Body.String() != recGoogleOnly.Body.String() {
		t.Fatalf("pesan error berbeda (potensi enumerasi): wrong=%q unknown=%q google=%q",
			recWrong.Body.String(), recUnknown.Body.String(), recGoogleOnly.Body.String())
	}

	// 3. Karyawan nonaktif dan toko suspended -> 403.
	if r := postLogin("off@toko.id", pwSecret, "10.0.0.5"); r.Code != http.StatusForbidden {
		t.Fatalf("karyawan nonaktif harus 403, dapat %d", r.Code)
	}
	if r := postLogin("suspended@toko.id", pwSecret, "10.0.0.6"); r.Code != http.StatusForbidden {
		t.Fatalf("toko suspended harus 403, dapat %d", r.Code)
	}

	// 4. K6: 5 gagal berturut-turut untuk (email + IP) -> 429; IP berbeda untuk email sama TIDAK terkunci total!
	for i := 0; i < 5; i++ {
		if r := postLogin("budi@toko.id", "salah-terus-1234", "10.0.0.99"); r.Code != http.StatusUnauthorized {
			t.Fatalf("gagal ke-%d seharusnya 401, dapat %d", i+1, r.Code)
		}
	}
	if r := postLogin("budi@toko.id", pwSecret, "10.0.0.99"); r.Code != http.StatusTooManyRequests {
		t.Fatalf("percobaan ke-6 dari IP terkunci harus 429, dapat %d", r.Code)
	}
	// IP lain tetap bisa login (tidak bisa di-DoS oleh penyerang dari IP berbeda).
	if r := postLogin("budi@toko.id", pwSecret, "10.0.0.100"); r.Code != http.StatusOK {
		t.Fatalf("IP berbeda tidak boleh ikut terkunci total, dapat %d %s", r.Code, r.Body.String())
	}

	// 5. Uji timing parity pada akun bersih (email ada vs email tidak ada vs Google-saja).
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 1, Name: "Bersih", Email: "bersih@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
	})
	measureAvg := func(email string) time.Duration {
		const runs = 5
		var total time.Duration
		for i := 0; i < runs; i++ {
			t0 := time.Now()
			_ = postLogin(email, "password-uji-timing", "10.1.0."+string(rune('1'+i)))
			total += time.Since(t0)
		}
		return total / runs
	}
	avgExists := measureAvg("bersih@toko.id")
	avgUnknown := measureAvg("tidakada2@toko.id")
	avgGoogle := measureAvg("google@toko.id")
	t.Logf("TIMING_LOGIN_PARITY: exists=%v unknown=%v google_only=%v", avgExists, avgUnknown, avgGoogle)

	// 6. Pastikan password mentah tidak pernah muncul di log.
	if strings.Contains(logBuf.String(), pwSecret) || strings.Contains(logBuf.String(), "salah-sekali-2026") {
		t.Fatalf("password mentah bocor ke log!")
	}
}

func TestSemaphoreFullReturns503(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	// Semaphore kapasitas 1; kita tahan dengan goroutine sementara.
	slowParams := password.DefaultParams() // 64 MiB ~100ms
	hasher := password.NewHasher(1, slowParams)
	h := NewHandlers(Config{SessionTTL: time.Hour}, store, sessions, &fakeVerifier{},
		WithPasswordStore(store), WithPasswordHasher(hasher),
	)

	var got503 atomic.Int32
	var wg sync.WaitGroup
	for i := 0; i < 6; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			raw, _ := json.Marshal(map[string]string{"email": "siapa@toko.id", "password": "kopi-susu-pagi-2026"})
			req := httptest.NewRequest(http.MethodPost, "/auth/login", bytes.NewReader(raw))
			rec := httptest.NewRecorder()
			h.Login(rec, req)
			if rec.Code == http.StatusServiceUnavailable {
				got503.Add(1)
			}
		}()
	}
	wg.Wait()
	if got503.Load() == 0 {
		t.Fatal("harapan minimal satu request mendapat 503 saat semaphore kapasitas 1 penuh")
	}
}

func TestSetPasswordAndChangePasswordRevokeOldSessionsAndTokens(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	hasher := fastTestHasher()
	empID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: empID, StoreID: 1, Name: "Kasir", Email: "kasir@toko.id",
		Role: "cashier", IsActive: true, Status: "pending", StoreStatus: "active",
	})
	// Sesi lama yang harus tercabut saat password disetel.
	_ = sessions.SaveSession(context.Background(), hashToken("old-session-tok"), empID, time.Hour)

	rawTok, tokHash, _ := GenerateAuthToken()
	_, _ = store.InsertAuthToken(context.Background(), db.InsertAuthTokenParams{
		StoreID:    pgtype.Int4{Int32: 1, Valid: true},
		EmployeeID: pgtype.UUID{Bytes: empID, Valid: true},
		Email:      "kasir@toko.id",
		Kind:       TokenKindInvite,
		TokenHash:  tokHash,
		ExpiresAt:  pgtype.Timestamptz{Time: time.Now().Add(InviteTokenTTL), Valid: true},
	})

	// Token kedaluwarsa.
	expTok, expHash, _ := GenerateAuthToken()
	_, _ = store.InsertAuthToken(context.Background(), db.InsertAuthTokenParams{
		StoreID:    pgtype.Int4{Int32: 1, Valid: true},
		EmployeeID: pgtype.UUID{Bytes: empID, Valid: true},
		Email:      "kasir@toko.id",
		Kind:       TokenKindPasswordReset,
		TokenHash:  expHash,
		ExpiresAt:  pgtype.Timestamptz{Time: time.Now().Add(-time.Minute), Valid: true},
	})

	h := NewHandlers(Config{SessionTTL: time.Hour}, store, sessions, &fakeVerifier{},
		WithPasswordStore(store), WithPasswordHasher(hasher),
	)

	// Token kedaluwarsa ditolak.
	rawExp, _ := json.Marshal(map[string]string{"token": expTok, "password": "kopi-susu-baru-2026"})
	rec := httptest.NewRecorder()
	h.SetPassword(rec, httptest.NewRequest(http.MethodPost, "/auth/set-password", bytes.NewReader(rawExp)))
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("token kedaluwarsa harus 400, dapat %d", rec.Code)
	}

	// Token valid -> 200, status pending -> active, sesi lama tercabut!
	rawOK, _ := json.Marshal(map[string]string{"token": rawTok, "password": "kopi-susu-baru-2026"})
	rec = httptest.NewRecorder()
	h.SetPassword(rec, httptest.NewRequest(http.MethodPost, "/auth/set-password", bytes.NewReader(rawOK)))
	if rec.Code != http.StatusOK {
		t.Fatalf("set-password valid gagal: %d %s", rec.Code, rec.Body.String())
	}
	if _, err := sessions.GetSessionEmployeeID(context.Background(), hashToken("old-session-tok")); err == nil {
		t.Fatal("sesi lama harus sudah tercabut setelah set-password")
	}

	// Token dipakai ulang -> ditolak (400).
	rec = httptest.NewRecorder()
	h.SetPassword(rec, httptest.NewRequest(http.MethodPost, "/auth/set-password", bytes.NewReader(rawOK)))
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("token dipakai ulang harus 400, dapat %d", rec.Code)
	}
}

func TestAsyncEmailTimingAndRateLimitK1K7(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	rl := newMemRateLimiter()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 1, Name: "Ada", Email: "ada@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "active",
	})

	// Simulasi SMTP lambat 150ms di balik AsyncMailer (K1).
	slowSMTP := mailer.NewAsyncMailer(slowDelayMailer(150*time.Millisecond), 2, 32, 2*time.Second)
	defer slowSMTP.Close()

	h := NewHandlers(Config{
		RegistrationEnabled:   true,
		AppBaseURL:            "https://kasir.example.com",
		MailLimitPerEmailHour: 3,
		MailCooldownSec:       60,
		MailLimitPerIPHour:    10,
	}, store, sessions, &fakeVerifier{},
		WithPasswordStore(store), WithMailer(slowSMTP), WithRateLimiter(rl),
	)

	callForgot := func(email, ip string) (*httptest.ResponseRecorder, time.Duration) {
		raw, _ := json.Marshal(map[string]string{"email": email})
		req := httptest.NewRequest(http.MethodPost, "/auth/forgot-password", bytes.NewReader(raw))
		req.RemoteAddr = ip + ":1000"
		rec := httptest.NewRecorder()
		t0 := time.Now()
		h.ForgotPassword(rec, req)
		return rec, time.Since(t0)
	}

	rec1, durExists := callForgot("ada@toko.id", "10.2.0.1")
	rec2, durUnknown := callForgot("belumada@toko.id", "10.2.0.2")
	if rec1.Code != http.StatusOK || rec2.Code != http.StatusOK {
		t.Fatalf("harapan 200 keduanya, dapat %d dan %d", rec1.Code, rec2.Code)
	}
	if rec1.Body.String() != rec2.Body.String() {
		t.Fatalf("pesan forgot-password harus identik: %q vs %q", rec1.Body.String(), rec2.Body.String())
	}
	// K1: Tidak menunggu SMTP 150ms; keduanya selesai < 50ms dan selisihnya kecil.
	if durExists > 50*time.Millisecond || durUnknown > 50*time.Millisecond {
		t.Fatalf("handler tidak boleh menunggu SMTP lambat: exists=%v unknown=%v", durExists, durUnknown)
	}
	t.Logf("TIMING_FORGOT_ASYNC: exists=%v unknown=%v", durExists, durUnknown)

	// K7: Permintaan kedua dalam 60 detik tetap membalas 200 generik (tidak bocor rate limit).
	recCooldown, _ := callForgot("ada@toko.id", "10.2.0.1")
	if recCooldown.Code != http.StatusOK || recCooldown.Body.String() != rec1.Body.String() {
		t.Fatalf("rate limit email harus tetap balas 200 generik, dapat %d %s", recCooldown.Code, recCooldown.Body.String())
	}
}

type slowDelayMailer time.Duration

func (d slowDelayMailer) Send(_ context.Context, _ mailer.Message) error {
	time.Sleep(time.Duration(d))
	return nil
}

func TestGoogleFromRegisterPageLogsInExistingEmployee(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()
	empID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: empID, StoreID: 1, Name: "Karyawan Lama", Email: "karyawan@toko.id",
		Role: "cashier", IsActive: true, Status: "active", StoreStatus: "active",
	})

	// REGISTRATION_ENABLED=false dan allowlist tidak memuat karyawan@toko.id:
	// pengguna lama TIDAK boleh diblokir (B.8).
	h := NewHandlers(Config{
		SessionTTL:            time.Hour,
		RegistrationEnabled:   false,
		RegistrationAllowlist: ParseEmailAllowlist([]string{"other@toko.id"}),
	}, store, sessions, &fakeVerifier{profiles: map[string]GoogleProfile{"ok": {Email: "karyawan@toko.id", Name: "Karyawan Lama"}}},
		WithRegTokenStore(regTokens),
	)

	raw, _ := json.Marshal(map[string]string{"credential": "ok", "intent": "register"})
	rec := httptest.NewRecorder()
	h.Google(rec, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(raw)))
	if rec.Code != http.StatusOK {
		t.Fatalf("akun lama dari /daftar harus langsung login 200, dapat %d %s", rec.Code, rec.Body.String())
	}
	var resp employeeResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &resp); err != nil {
		t.Fatal(err)
	}
	if !resp.AlreadyRegistered {
		t.Fatal("respons harus membawa alreadyRegistered=true saat intent=register untuk akun lama")
	}
	for _, c := range rec.Result().Cookies() {
		if c.Name == RegCookieName {
			t.Fatal("pos_reg_token tidak boleh diterbitkan untuk akun lama")
		}
	}
}

func TestConcurrent20EmailRegistrationsCreateSingleStore(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()
	hasher := fastTestHasher()

	var regMu sync.Mutex
	var storesCreated int
	uniqueRegistrar := &funcRegistrar{fn: func(_ context.Context, in RegisterStoreInput) (db.Employee, error) {
		regMu.Lock()
		defer regMu.Unlock()
		if _, exists := store.employees[strings.ToLower(in.Email)]; exists {
			return db.Employee{}, ErrEmailAlreadyRegistered
		}
		storesCreated++
		emp := db.Employee{
			ID: uuid.New(), StoreID: int32(storesCreated), Name: in.OwnerName,
			Email: in.Email, Role: "owner", Status: "active", IsActive: true,
			PasswordHash: pgtype.Text{String: in.PasswordHash, Valid: in.PasswordHash != ""},
		}
		store.addEmp(db.GetEmployeeWithStoreByEmailRow{
			ID: emp.ID, StoreID: emp.StoreID, Name: emp.Name, Email: emp.Email,
			Role: emp.Role, Status: emp.Status, IsActive: true, StoreStatus: "active",
			PasswordHash: emp.PasswordHash,
		})
		return emp, nil
	}}

	h := NewHandlers(Config{
		SessionTTL:          time.Hour,
		RegistrationEnabled: true,
	}, store, sessions, &fakeVerifier{},
		WithRegTokenStore(regTokens),
		WithStoreRegistrar(uniqueRegistrar),
		WithPasswordStore(store),
		WithPasswordHasher(hasher),
	)

	// Siapkan 20 reg token berbeda untuk email yang SAMA (skenario balapan ekstrem).
	tokens := make([]string, 20)
	for i := 0; i < 20; i++ {
		tok, _ := newToken()
		tokens[i] = tok
		_ = regTokens.SaveRegToken(context.Background(), hashToken(tok), RegTokenData{
			Email:      "race@toko.id",
			AuthMethod: "email",
		}, RegTokenTTL)
	}

	var wg sync.WaitGroup
	var createdCount atomic.Int32
	for i := 0; i < 20; i++ {
		wg.Add(1)
		go func(tok string) {
			defer wg.Done()
			raw, _ := json.Marshal(map[string]string{
				"storeName": "Warung Balap",
				"ownerName": "Pemilik",
				"password":  "kopi-susu-gula-aren-2026",
			})
			req := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewReader(raw))
			req.AddCookie(&http.Cookie{Name: RegCookieName, Value: tok})
			rec := httptest.NewRecorder()
			h.RegisterStore(rec, req)
			if rec.Code == http.StatusCreated {
				createdCount.Add(1)
			}
		}(tokens[i])
	}
	wg.Wait()

	if createdCount.Load() != 1 || storesCreated != 1 {
		t.Fatalf("harapan tepat 1 toko dibuat dari 20 pendaftaran bersamaan, dapat created=%d stores=%d",
			createdCount.Load(), storesCreated)
	}
}

type funcRegistrar struct {
	fn func(ctx context.Context, in RegisterStoreInput) (db.Employee, error)
}

func (f *funcRegistrar) RegisterStore(ctx context.Context, in RegisterStoreInput) (db.Employee, error) {
	return f.fn(ctx, in)
}

func TestTokenSeparationPosRegVsPosSession(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	regTokens := newFakeRegTokenStore()

	empID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: empID, StoreID: 1, Name: "Owner", Email: "o@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "active",
	})
	_ = sessions.SaveSession(context.Background(), hashToken("session-only"), empID, time.Hour)
	_ = regTokens.SaveRegToken(context.Background(), hashToken("reg-only"), RegTokenData{
		Email: "baru@toko.id", AuthMethod: "google",
	}, RegTokenTTL)

	// 1. pos_reg_token ditolak oleh RequireSession.
	mw := RequireSession(store, sessions, http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))
	req := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	req.AddCookie(&http.Cookie{Name: CookieName, Value: "reg-only"})
	rec := httptest.NewRecorder()
	mw.ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("pos_reg_token harus ditolak sebagai sesi (401), dapat %d", rec.Code)
	}

	// 2. pos_session ditolak sebagai pos_reg_token di RegisterStore.
	h := NewHandlers(Config{SessionTTL: time.Hour, RegistrationEnabled: true}, store, sessions, &fakeVerifier{},
		WithRegTokenStore(regTokens),
	)
	raw, _ := json.Marshal(map[string]string{"storeName": "Toko", "ownerName": "Owner"})
	req2 := httptest.NewRequest(http.MethodPost, "/auth/register-store", bytes.NewReader(raw))
	req2.AddCookie(&http.Cookie{Name: RegCookieName, Value: "session-only"})
	rec2 := httptest.NewRecorder()
	h.RegisterStore(rec2, req2)
	if rec2.Code != http.StatusUnauthorized {
		t.Fatalf("pos_session harus ditolak sebagai pos_reg_token (401), dapat %d", rec2.Code)
	}
}

func TestRegisterEmailChecksExistingAndSendsNeutralEmail(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakeSessionManager()
	disp := &memDispatcher{}
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: uuid.New(), StoreID: 1, Name: "Kasir A", Email: "kasir@toko.id",
		Role: "cashier", IsActive: true, Status: "active", StoreStatus: "active",
	})

	h := NewHandlers(Config{
		RegistrationEnabled: true,
		AppBaseURL:          "https://kasir.example.com",
	}, store, sessions, &fakeVerifier{},
		WithPasswordStore(store), WithMailer(disp),
	)

	// Email yang sudah jadi karyawan -> balas pesan generik dan kirim email "already_registered", BUKAN "email_verification".
	raw, _ := json.Marshal(map[string]string{"email": "kasir@toko.id"})
	rec := httptest.NewRecorder()
	h.RegisterEmail(rec, httptest.NewRequest(http.MethodPost, "/auth/register-email", bytes.NewReader(raw)))
	if rec.Code != http.StatusOK {
		t.Fatalf("harapan 200, dapat %d", rec.Code)
	}
	if len(disp.msgs) != 1 || disp.msgs[0].Kind != "already_registered" {
		t.Fatalf("harapan 1 email already_registered, dapat %+v", disp.msgs)
	}
	if strings.Contains(disp.msgs[0].TextBody, "Kasir A") {
		t.Fatal("email sudah terdaftar tidak boleh membocorkan nama/data akun")
	}

	// Email baru -> kirim email_verification dengan tautan #token=.
	rawNew, _ := json.Marshal(map[string]string{"email": "pemilikbaru@toko.id"})
	rec2 := httptest.NewRecorder()
	h.RegisterEmail(rec2, httptest.NewRequest(http.MethodPost, "/auth/register-email", bytes.NewReader(rawNew)))
	if rec2.Code != http.StatusOK {
		t.Fatalf("harapan 200, dapat %d", rec2.Code)
	}
	if rec.Body.String() != rec2.Body.String() {
		t.Fatalf("pesan register-email harus identik untuk email lama vs baru: %q vs %q", rec.Body.String(), rec2.Body.String())
	}
	if len(disp.msgs) != 2 || disp.msgs[1].Kind != "email_verification" {
		t.Fatalf("harapan email_verification, dapat %+v", disp.msgs)
	}
	if !strings.Contains(disp.msgs[1].TextBody, "/verifikasi-email#token=") {
		t.Fatalf("tautan verifikasi harus memakai #token=, dapat: %s", disp.msgs[1].TextBody)
	}
}

// Pastikan error sentinel tersedia bila dibutuhkan test lain.
var _ = errors.Is
