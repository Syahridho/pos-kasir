package employee

import (
	"bytes"
	"context"
	"encoding/json"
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

type pwManageMemStore struct {
	mu        sync.Mutex
	employees map[uuid.UUID]db.Employee
	audits    []db.InsertAuditLogParams
	revoked   []uuid.UUID
}

func newPwManageMemStore() *pwManageMemStore {
	return &pwManageMemStore{employees: make(map[uuid.UUID]db.Employee)}
}

func (s *pwManageMemStore) GetEmployeeByIDInStore(_ context.Context, arg db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	e, ok := s.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	return e, nil
}

func (s *pwManageMemStore) GetEmployeeByEmail(_ context.Context, email string) (db.Employee, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	clean := strings.ToLower(strings.TrimSpace(email))
	for _, e := range s.employees {
		if !e.DeletedAt.Valid && strings.ToLower(e.Email) == clean {
			return e, nil
		}
	}
	return db.Employee{}, pgx.ErrNoRows
}

func (s *pwManageMemStore) ListEmployees(_ context.Context, storeID int32) ([]db.Employee, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	out := make([]db.Employee, 0)
	for _, e := range s.employees {
		if e.StoreID == storeID && !e.DeletedAt.Valid {
			out = append(out, e)
		}
	}
	return out, nil
}

func (s *pwManageMemStore) CreateEmployee(_ context.Context, arg db.CreateEmployeeParams) (db.Employee, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	e := db.Employee{
		ID:                 uuid.New(),
		StoreID:            arg.StoreID,
		Name:               arg.Name,
		Email:              strings.ToLower(arg.Email),
		Phone:              arg.Phone,
		Role:               arg.Role,
		Status:             arg.Status,
		IsActive:           arg.IsActive,
		InvitedBy:          arg.InvitedBy,
		InviteMethod:       arg.InviteMethod,
		PasswordHash:       arg.PasswordHash,
		PasswordUpdatedAt:  pgtype.Timestamptz{Time: time.Now(), Valid: arg.PasswordHash.Valid},
		MustChangePassword: arg.MustChangePassword,
	}
	s.employees[e.ID] = e
	return e, nil
}

func (s *pwManageMemStore) UpdateEmployee(context.Context, db.UpdateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}

func (s *pwManageMemStore) RemoveEmployee(context.Context, db.RemoveEmployeeParams) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}

func (s *pwManageMemStore) ResetEmployeePassword(_ context.Context, arg db.ResetEmployeePasswordParams) (db.Employee, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	e, ok := s.employees[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid || e.Status == "inactive" {
		return db.Employee{}, pgx.ErrNoRows
	}
	e.PasswordHash = arg.PasswordHash
	e.PasswordUpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	e.MustChangePassword = true
	e.Status = "active"
	e.IsActive = true
	s.employees[e.ID] = e
	return e, nil
}

func (s *pwManageMemStore) InsertAuditLog(_ context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.audits = append(s.audits, arg)
	return uuid.New(), nil
}

func (s *pwManageMemStore) DeleteSessionsByEmployee(_ context.Context, empID uuid.UUID) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.revoked = append(s.revoked, empID)
	return nil
}

func TestCreateEmployeeWithPasswordAndOwnerResetSecurity(t *testing.T) {
	store := newPwManageMemStore()
	hasher := password.NewHasher(2, password.Params{
		Memory:      8 * 1024,
		Iterations:  1,
		Parallelism: 1,
		SaltLen:     16,
		KeyLen:      32,
	})

	ownerA := db.Employee{
		ID: uuid.New(), StoreID: 1, Name: "Owner A", Email: "owner.a@toko.id",
		Role: "owner", Status: "active", IsActive: true,
	}
	cashierA := db.Employee{
		ID: uuid.New(), StoreID: 1, Name: "Kasir A", Email: "kasir.a@toko.id",
		Role: "cashier", Status: "active", IsActive: true,
	}
	ownerB := db.Employee{
		ID: uuid.New(), StoreID: 2, Name: "Owner B", Email: "owner.b@lain.id",
		Role: "owner", Status: "active", IsActive: true,
	}
	store.employees[ownerA.ID] = ownerA
	store.employees[cashierA.ID] = cashierA
	store.employees[ownerB.ID] = ownerB

	disp := &spyDispatcher{}
	svc := NewService(store, store, nil,
		WithInviteMail(InviteMailConfig{Mailer: disp, AppBaseURL: "https://kasir.example.com"}),
		WithPasswordResetConfig(PasswordResetConfig{Store: store, Hasher: hasher}),
	)
	ctxOwnerA := auth.WithEmployee(context.Background(), ownerA)
	ctxCashierA := auth.WithEmployee(context.Background(), cashierA)

	var logBuf bytes.Buffer
	origLog := log.Writer()
	log.SetOutput(&logBuf)
	defer log.SetOutput(origLog)

	// 1. Kasir tidak boleh membuat karyawan atau mereset password karyawan lain.
	if _, err := svc.CreateEmployee(ctxCashierA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "ditolak@toko.id",
		LoginMethod: "email",
		Password:    "Rahasia8",
	})); connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("cashier CreateEmployee code = %v, mau PermissionDenied", connect.CodeOf(err))
	}
	if _, err := svc.ResetEmployeePassword(ctxCashierA, connect.NewRequest(&posv1.ResetEmployeePasswordRequest{
		EmployeeId:  ownerA.ID.String(),
		NewPassword: "RahasiaBaru8",
	})); connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("cashier ResetEmployeePassword code = %v, mau PermissionDenied", connect.CodeOf(err))
	}

	// 2. Password pendek (< 8 karakter) ditolak.
	if _, err := svc.CreateEmployee(ctxOwnerA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "pendek@toko.id",
		LoginMethod: "email",
		Password:    "Abc1234",
	})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("password 7 karakter code = %v, mau InvalidArgument", connect.CodeOf(err))
	}

	// 3. Pembuatan karyawan Email + Password valid (8+ karakter) -> aktif langsung, Argon2id, mustChangePassword=true,
	// tidak ada password di respons/log, dan tidak mengirim email tautan.
	rawSecret := "KopiLuwak88"
	res, err := svc.CreateEmployee(ctxOwnerA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "Baru.Email@Toko.id",
		Name:        "Siti Kasir",
		LoginMethod: "email",
		Password:    rawSecret,
	}))
	if err != nil {
		t.Fatalf("CreateEmployee valid email+password: %v", err)
	}
	created := res.Msg.Employee
	if created.Status != "active" || !created.IsActive || !created.MustChangePassword {
		t.Fatalf("status/active/mustChange = (%s, %v, %v)", created.Status, created.IsActive, created.MustChangePassword)
	}
	if len(created.LoginMethods) != 1 || created.LoginMethods[0] != "email" {
		t.Fatalf("loginMethods = %v, mau [email]", created.LoginMethods)
	}
	if len(disp.snapshot()) != 0 {
		t.Fatalf("tidak boleh mengirim email tautan saat password diisi langsung, terkirim=%d", len(disp.snapshot()))
	}

	// Verifikasi password di DB tersimpan sebagai hash Argon2id (bukan plaintext) dan cocok saat Verify.
	createdID := uuid.MustParse(created.Id)
	savedEmp := store.employees[createdID]
	if !savedEmp.PasswordHash.Valid || !strings.HasPrefix(savedEmp.PasswordHash.String, "$argon2id$") {
		t.Fatalf("password_hash bukan argon2id: %q", savedEmp.PasswordHash.String)
	}
	if ok, vErr := hasher.Verify(context.Background(), rawSecret, savedEmp.PasswordHash.String); vErr != nil || !ok {
		t.Fatalf("verifikasi hash gagal: ok=%v err=%v", ok, vErr)
	}

	// 4. Duplikat email sama toko dan lintas toko ditolak.
	if _, err := svc.CreateEmployee(ctxOwnerA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "baru.email@toko.id",
		LoginMethod: "email",
		Password:    rawSecret,
	})); connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Fatalf("duplikat sama toko code = %v, mau AlreadyExists", connect.CodeOf(err))
	}
	if _, err := svc.CreateEmployee(ctxOwnerA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       ownerB.Email,
		LoginMethod: "email",
		Password:    rawSecret,
	})); connect.CodeOf(err) != connect.CodeAlreadyExists || !strings.Contains(err.Error(), "toko lain") {
		t.Fatalf("lintas toko code/err = (%v, %v)", connect.CodeOf(err), err)
	}

	// 5. Reset password lintas toko ditolak dengan NotFound.
	if _, err := svc.ResetEmployeePassword(ctxOwnerA, connect.NewRequest(&posv1.ResetEmployeePasswordRequest{
		EmployeeId:  ownerB.ID.String(),
		NewPassword: "ResetLuar88",
	})); connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("reset lintas toko code = %v, mau NotFound", connect.CodeOf(err))
	}

	// 6. Owner reset password karyawan di tokonya sendiri -> cabut sesi, audit log, mustChangePassword=true, hash baru.
	resetSecret := "ResetBaru99"
	resetRes, err := svc.ResetEmployeePassword(ctxOwnerA, connect.NewRequest(&posv1.ResetEmployeePasswordRequest{
		EmployeeId:  created.Id,
		NewPassword: resetSecret,
	}))
	if err != nil {
		t.Fatalf("ResetEmployeePassword same store: %v", err)
	}
	if !resetRes.Msg.Employee.MustChangePassword {
		t.Fatalf("mustChangePassword harus true setelah direset owner")
	}
	if len(store.revoked) != 1 || store.revoked[0] != createdID {
		t.Fatalf("sesi karyawan seharusnya dicabut setelah reset password, dapat %v", store.revoked)
	}
	if len(store.audits) != 1 || store.audits[0].Action != "employee_password_reset" {
		t.Fatalf("audit log reset password tidak tercatat: %+v", store.audits)
	}

	// Pastikan tidak ada password mentah maupun hash di JSON respons ataupun di log.
	respBytes, _ := json.Marshal([]any{res.Msg, resetRes.Msg})
	for _, sensitive := range []string{rawSecret, resetSecret, "$argon2id$"} {
		if strings.Contains(string(respBytes), sensitive) {
			t.Fatalf("respons membocorkan %q: %s", sensitive, string(respBytes))
		}
		if strings.Contains(logBuf.String(), rawSecret) || strings.Contains(logBuf.String(), resetSecret) {
			t.Fatalf("log membocorkan password mentah: %s", logBuf.String())
		}
	}
}
