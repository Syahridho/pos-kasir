package employee

import (
	"bytes"
	"context"
	"log"
	"strings"
	"sync"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

type memPinStore struct {
	mu        sync.Mutex
	employees map[uuid.UUID]db.Employee
	audits    []db.InsertAuditLogParams
}

func newMemPinStore() *memPinStore {
	return &memPinStore{employees: make(map[uuid.UUID]db.Employee)}
}

func (m *memPinStore) GetEmployeeByIDInStore(_ context.Context, arg db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	e, ok := m.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	return e, nil
}
func (m *memPinStore) GetEmployeeByEmail(context.Context, string) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}
func (m *memPinStore) ListEmployees(context.Context, int32) ([]db.Employee, error) { return nil, nil }
func (m *memPinStore) CreateEmployee(context.Context, db.CreateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}
func (m *memPinStore) UpdateEmployee(context.Context, db.UpdateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}
func (m *memPinStore) RemoveEmployee(context.Context, db.RemoveEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}

func (m *memPinStore) SetEmployeePin(_ context.Context, arg db.SetEmployeePinParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	e, ok := m.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid || !e.IsActive || e.Status != "active" {
		return db.Employee{}, pgx.ErrNoRows
	}
	e.PinHash = arg.PinHash
	e.PinUpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	m.employees[arg.ID] = e
	return e, nil
}

func (m *memPinStore) ResetEmployeePin(_ context.Context, arg db.ResetEmployeePinParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	e, ok := m.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	e.PinHash = pgtype.Text{}
	e.PinUpdatedAt = pgtype.Timestamptz{}
	e.PinResetAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	e.PinResetBy = arg.PinResetBy
	m.employees[arg.ID] = e
	return e, nil
}

func (m *memPinStore) InsertAuditLog(_ context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.audits = append(m.audits, arg)
	return uuid.New(), nil
}

type memPinSessions struct {
	mu      sync.Mutex
	pending map[string]bool
	revoked []uuid.UUID
}

func newMemPinSessions() *memPinSessions {
	return &memPinSessions{pending: make(map[string]bool)}
}

func (s *memPinSessions) DeleteSessionsByEmployee(_ context.Context, id uuid.UUID) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.revoked = append(s.revoked, id)
	return nil
}
func (s *memPinSessions) MarkSessionPinPending(_ context.Context, tokHash string, _ time.Duration) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.pending[tokHash] = true
	return nil
}
func (s *memPinSessions) IsSessionPinPending(_ context.Context, tokHash string) (bool, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.pending[tokHash], nil
}
func (s *memPinSessions) MarkSessionPinVerified(_ context.Context, tokHash string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.pending, tokHash)
	return nil
}

type memPinLimiter struct {
	mu    sync.Mutex
	fails map[uuid.UUID]int64
	locks map[uuid.UUID]time.Time
}

func newMemPinLimiter() *memPinLimiter {
	return &memPinLimiter{
		fails: make(map[uuid.UUID]int64),
		locks: make(map[uuid.UUID]time.Time),
	}
}

func (l *memPinLimiter) CheckPinLock(_ context.Context, id uuid.UUID) (bool, time.Duration, error) {
	l.mu.Lock()
	defer l.mu.Unlock()
	if until, ok := l.locks[id]; ok && time.Now().Before(until) {
		return true, time.Until(until), nil
	}
	return false, 0, nil
}

func (l *memPinLimiter) RecordPinFailure(_ context.Context, id uuid.UUID) (int64, bool, error) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.fails[id]++
	if l.fails[id] >= auth.PinMaxAttempts {
		l.locks[id] = time.Now().Add(auth.PinLockDuration)
		l.fails[id] = 0
		return auth.PinMaxAttempts, true, nil
	}
	return l.fails[id], false, nil
}

func (l *memPinLimiter) ResetPinFailures(_ context.Context, id uuid.UUID) error {
	l.mu.Lock()
	defer l.mu.Unlock()
	delete(l.fails, id)
	delete(l.locks, id)
	return nil
}

type stubGoogleVerifier struct {
	profiles map[string]auth.GoogleProfile
}

func (v stubGoogleVerifier) Verify(_ context.Context, cred string) (auth.GoogleProfile, error) {
	p, ok := v.profiles[cred]
	if !ok {
		return auth.GoogleProfile{}, connect.NewError(connect.CodeUnauthenticated, nil)
	}
	return p, nil
}

func fastPinHasher() *password.Hasher {
	return password.NewHasher(2, password.Params{
		Memory: 8 * 1024, Iterations: 1, Parallelism: 1, SaltLen: 16, KeyLen: 32,
	})
}

func TestPinCreateVerifyLockoutResetAndIsolation(t *testing.T) {
	store := newMemPinStore()
	sessions := newMemPinSessions()
	limiter := newMemPinLimiter()
	hasher := fastPinHasher()

	ownerPwHash, _ := hasher.Hash(context.Background(), "owner-secret-2026")
	owner1 := db.Employee{
		ID: uuid.New(), StoreID: 1, Name: "Owner Satu", Email: "owner1@toko.id",
		Role: "owner", Status: "active", IsActive: true,
		PasswordHash: pgtype.Text{String: ownerPwHash, Valid: true},
	}
	cashier1 := db.Employee{
		ID: uuid.New(), StoreID: 1, Name: "Kasir Satu", Email: "kasir1@toko.id",
		Role: "cashier", Status: "active", IsActive: true,
	}
	cashier2 := db.Employee{
		ID: uuid.New(), StoreID: 2, Name: "Kasir Toko Dua", Email: "kasir2@toko2.id",
		Role: "cashier", Status: "active", IsActive: true,
	}
	store.employees[owner1.ID] = owner1
	store.employees[cashier1.ID] = cashier1
	store.employees[cashier2.ID] = cashier2

	svc := NewService(store, sessions, nil, WithPinConfig(PinConfig{
		Store:       store,
		Hasher:      hasher,
		PinLimiter:  limiter,
		PinSessions: sessions,
		Verifier: stubGoogleVerifier{profiles: map[string]auth.GoogleProfile{
			"owner-google-tok": {Email: "owner1@toko.id", Name: "Owner Satu"},
		}},
	}))

	var logBuf bytes.Buffer
	origLog := log.Writer()
	log.SetOutput(&logBuf)
	defer log.SetOutput(origLog)

	// 1. Cashier membuat PIN 6 angka (tolak format salah).
	ctxCashier := auth.WithSessionMeta(auth.WithEmployee(context.Background(), cashier1), "sess-c1", false)
	if _, err := svc.CreatePin(ctxCashier, connect.NewRequest(&posv1.CreatePinRequest{Pin: "12345"})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("PIN 5 digit harus InvalidArgument, dapat: %v", err)
	}
	if _, err := svc.CreatePin(ctxCashier, connect.NewRequest(&posv1.CreatePinRequest{Pin: "246810"})); err != nil {
		t.Fatalf("CreatePin valid gagal: %v", err)
	}
	cashier1 = store.employees[cashier1.ID]
	if !cashier1.PinHash.Valid || cashier1.PinHash.String == "246810" {
		t.Fatal("PIN harus disimpan sebagai hash, bukan plaintext")
	}

	// 2. Salah 5 kali -> terkunci 15 menit (ResourceExhausted), bahkan PIN benar ditolak saat terkunci!
	_ = sessions.MarkSessionPinPending(context.Background(), "sess-c1", time.Hour)
	ctxPending := auth.WithSessionMeta(auth.WithEmployee(context.Background(), cashier1), "sess-c1", true)
	for i := 0; i < 4; i++ {
		_, err := svc.VerifyPin(ctxPending, connect.NewRequest(&posv1.VerifyPinRequest{Pin: "000000"}))
		if connect.CodeOf(err) != connect.CodeInvalidArgument {
			t.Fatalf("gagal ke-%d seharusnya InvalidArgument, dapat: %v", i+1, err)
		}
	}
	_, err := svc.VerifyPin(ctxPending, connect.NewRequest(&posv1.VerifyPinRequest{Pin: "000000"}))
	if connect.CodeOf(err) != connect.CodeResourceExhausted {
		t.Fatalf("gagal ke-5 harus ResourceExhausted (terkunci 15 menit), dapat: %v", err)
	}
	if _, err := svc.VerifyPin(ctxPending, connect.NewRequest(&posv1.VerifyPinRequest{Pin: "246810"})); connect.CodeOf(err) != connect.CodeResourceExhausted {
		t.Fatalf("PIN benar saat terkunci tetap harus ditolak ResourceExhausted, dapat: %v", err)
	}

	// 3. Setelah kunci selesai, PIN benar membuka sesi pin_pending.
	_ = limiter.ResetPinFailures(context.Background(), cashier1.ID)
	if _, err := svc.VerifyPin(ctxPending, connect.NewRequest(&posv1.VerifyPinRequest{Pin: "246810"})); err != nil {
		t.Fatalf("VerifyPin benar gagal: %v", err)
	}
	if pending, _ := sessions.IsSessionPinPending(context.Background(), "sess-c1"); pending {
		t.Fatal("sesi harus sudah tidak pin_pending setelah VerifyPin berhasil")
	}

	// 4. Cashier tidak bisa mereset PIN karyawan lain (PermissionDenied).
	if _, err := svc.ResetEmployeePin(ctxCashier, connect.NewRequest(&posv1.ResetEmployeePinRequest{EmployeeId: owner1.ID.String()})); connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("cashier memanggil ResetEmployeePin harus PermissionDenied, dapat: %v", err)
	}

	// 5. Owner Store 1 mencoba mereset PIN karyawan Store 2 -> ditolak NotFound (isolasi lintas toko).
	ctxOwner1 := auth.WithSessionMeta(auth.WithEmployee(context.Background(), owner1), "sess-o1", false)
	if _, err := svc.ResetEmployeePin(ctxOwner1, connect.NewRequest(&posv1.ResetEmployeePinRequest{EmployeeId: cashier2.ID.String()})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("reset lintas toko harus NotFound, dapat: %v", err)
	}

	// 6. Owner Store 1 mereset PIN cashier Store 1 -> pin_hash kosong, sesi dicabut, audit tercatat!
	if _, err := svc.ResetEmployeePin(ctxOwner1, connect.NewRequest(&posv1.ResetEmployeePinRequest{EmployeeId: cashier1.ID.String()})); err != nil {
		t.Fatalf("ResetEmployeePin toko sendiri gagal: %v", err)
	}
	if store.employees[cashier1.ID].PinHash.Valid {
		t.Fatal("pin_hash karyawan seharusnya sudah kosong setelah direset")
	}
	if len(sessions.revoked) != 1 || sessions.revoked[0] != cashier1.ID {
		t.Fatalf("sesi karyawan seharusnya dicabut saat reset PIN, revoked=%v", sessions.revoked)
	}
	if len(store.audits) == 0 || store.audits[len(store.audits)-1].Action != "employee_pin_reset" {
		t.Fatalf("audit log employee_pin_reset tidak tercatat: %+v", store.audits)
	}

	// 7. Owner lupa PIN sendiri -> wajib re-auth password atau Google!
	_ = sessions.MarkSessionPinPending(context.Background(), "sess-o1", trueDuration())
	ctxOwnerPending := auth.WithSessionMeta(auth.WithEmployee(context.Background(), owner1), "sess-o1", true)
	if _, err := svc.ResetOwnPin(ctxOwnerPending, connect.NewRequest(&posv1.ResetOwnPinRequest{
		CurrentPassword: "password-salah",
		NewPin:          "654321",
	})); connect.CodeOf(err) != connect.CodeUnauthenticated {
		t.Fatalf("ResetOwnPin password salah harus Unauthenticated, dapat: %v", err)
	}
	if _, err := svc.ResetOwnPin(ctxOwnerPending, connect.NewRequest(&posv1.ResetOwnPinRequest{
		CurrentPassword: "owner-secret-2026",
		NewPin:          "654321",
	})); err != nil {
		t.Fatalf("ResetOwnPin dengan password valid gagal: %v", err)
	}
	if pending, _ := sessions.IsSessionPinPending(context.Background(), "sess-o1"); pending {
		t.Fatal("sesi owner seharusnya terbuka setelah ResetOwnPin")
	}

	// 8. ResetOwnPin lewat Google credential segar juga berhasil.
	if _, err := svc.ResetOwnPin(ctxOwnerPending, connect.NewRequest(&posv1.ResetOwnPinRequest{
		GoogleCredential: "owner-google-tok",
		NewPin:           "987654",
	})); err != nil {
		t.Fatalf("ResetOwnPin dengan Google valid gagal: %v", err)
	}

	// 9. Pastikan PIN mentah tidak pernah muncul di log!
	logs := logBuf.String()
	for _, secret := range []string{"246810", "654321", "987654", "owner-secret-2026"} {
		if strings.Contains(logs, secret) {
			t.Fatalf("PIN/password mentah %q bocor ke log!", secret)
		}
	}
}

func trueDuration() time.Duration { return time.Hour }
