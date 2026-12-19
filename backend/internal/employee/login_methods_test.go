package employee

import (
	"context"
	"encoding/json"
	"strings"
	"sync"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
)

type spyDispatcher struct {
	mu   sync.Mutex
	msgs []mailer.Message
}

func (s *spyDispatcher) Enqueue(msg mailer.Message) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.msgs = append(s.msgs, msg)
	return nil
}

func (s *spyDispatcher) snapshot() []mailer.Message {
	s.mu.Lock()
	defer s.mu.Unlock()
	return append([]mailer.Message(nil), s.msgs...)
}

type loginMethodMemStore struct {
	mu     sync.Mutex
	byID   map[uuid.UUID]db.Employee
	tokens []db.InsertAuthTokenParams
}

func newLoginMethodMemStore() *loginMethodMemStore {
	return &loginMethodMemStore{byID: make(map[uuid.UUID]db.Employee)}
}

func (m *loginMethodMemStore) GetEmployeeByIDInStore(_ context.Context, arg db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	e, ok := m.byID[arg.ID]
	if !ok || e.StoreID != arg.StoreID || e.DeletedAt.Valid {
		return db.Employee{}, pgx.ErrNoRows
	}
	return e, nil
}

func (m *loginMethodMemStore) GetEmployeeByEmail(_ context.Context, email string) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	clean := strings.ToLower(strings.TrimSpace(email))
	for _, e := range m.byID {
		if !e.DeletedAt.Valid && strings.ToLower(e.Email) == clean {
			return e, nil
		}
	}
	return db.Employee{}, pgx.ErrNoRows
}

func (m *loginMethodMemStore) ListEmployees(_ context.Context, storeID int32) ([]db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	out := make([]db.Employee, 0)
	for _, e := range m.byID {
		if e.StoreID == storeID && !e.DeletedAt.Valid {
			out = append(out, e)
		}
	}
	return out, nil
}

func (m *loginMethodMemStore) CreateEmployee(_ context.Context, arg db.CreateEmployeeParams) (db.Employee, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	method := arg.InviteMethod
	if method == "" {
		method = "google"
	}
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
		InviteMethod:       method,
		PasswordHash:       arg.PasswordHash,
		MustChangePassword: arg.MustChangePassword,
	}
	m.byID[e.ID] = e
	return e, nil
}

func (m *loginMethodMemStore) UpdateEmployee(context.Context, db.UpdateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}

func (m *loginMethodMemStore) RemoveEmployee(context.Context, db.RemoveEmployeeParams) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}

func (m *loginMethodMemStore) InsertAuthToken(_ context.Context, arg db.InsertAuthTokenParams) (db.AuthToken, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.tokens = append(m.tokens, arg)
	return db.AuthToken{ID: uuid.New(), Email: arg.Email, Kind: arg.Kind}, nil
}

func (m *loginMethodMemStore) RevokeActiveAuthTokensByEmployee(context.Context, pgtype.UUID) error {
	return nil
}

func (m *loginMethodMemStore) RevokeActiveAuthTokensByEmployeeAndKind(context.Context, db.RevokeActiveAuthTokensByEmployeeAndKindParams) error {
	return nil
}

func TestInviteMethodAndLoginMethodsVisibilityAndIsolation(t *testing.T) {
	store := newLoginMethodMemStore()
	disp := &spyDispatcher{}

	ownerA := db.Employee{
		ID:           uuid.New(),
		StoreID:      1,
		Name:         "Owner A",
		Email:        "owner.a@toko.id",
		Role:         "owner",
		Status:       "active",
		IsActive:     true,
		PasswordHash: pgtype.Text{String: "$argon2id$secret-hash", Valid: true},
		GoogleID:     pgtype.Text{String: "sub-owner-a-secret", Valid: true},
		InviteMethod: "google",
	}
	onlyGoogle := db.Employee{
		ID:           uuid.New(),
		StoreID:      1,
		Name:         "Kasir Google",
		Email:        "g@toko.id",
		Role:         "cashier",
		Status:       "active",
		IsActive:     true,
		GoogleID:     pgtype.Text{String: "sub-kasir-g-secret", Valid: true},
		InviteMethod: "google",
	}
	onlyEmail := db.Employee{
		ID:           uuid.New(),
		StoreID:      1,
		Name:         "Kasir Email",
		Email:        "e@toko.id",
		Role:         "cashier",
		Status:       "active",
		IsActive:     true,
		PasswordHash: pgtype.Text{String: "$argon2id$other-secret", Valid: true},
		InviteMethod: "email",
	}
	ownerB := db.Employee{
		ID:           uuid.New(),
		StoreID:      2,
		Name:         "Owner B",
		Email:        "owner.b@lain.id",
		Role:         "owner",
		Status:       "active",
		IsActive:     true,
		GoogleID:     pgtype.Text{String: "sub-owner-b-secret", Valid: true},
		InviteMethod: "google",
	}
	store.byID[ownerA.ID] = ownerA
	store.byID[onlyGoogle.ID] = onlyGoogle
	store.byID[onlyEmail.ID] = onlyEmail
	store.byID[ownerB.ID] = ownerB

	svc := NewService(store, nil, nil,
		WithInviteMail(InviteMailConfig{
			Mailer:     disp,
			TokenStore: store,
			AppBaseURL: "https://kasir.example.com",
		}),
		WithPasswordResetConfig(PasswordResetConfig{
			Hasher: fastPinHasher(),
		}),
	)
	ctxA := auth.WithEmployee(context.Background(), ownerA)

	// 1. Tambah karyawan metode Google -> pending, inviteMethod="google", email undangan TANPA link password.
	resG, err := svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "pending.google@toko.id",
		Name:        "Pending G",
		LoginMethod: "google",
	}))
	if err != nil {
		t.Fatalf("CreateEmployee google: %v", err)
	}
	if resG.Msg.Employee.InviteMethod != "google" || resG.Msg.Employee.Status != "pending" || len(resG.Msg.Employee.LoginMethods) != 0 {
		t.Fatalf("pending google = (%q, %q, %v)", resG.Msg.Employee.Status, resG.Msg.Employee.InviteMethod, resG.Msg.Employee.LoginMethods)
	}
	if len(store.tokens) != 0 {
		t.Fatalf("undangan google tidak boleh membuat token set-password, dapat %d", len(store.tokens))
	}

	// 2. Tambah karyawan metode Email dengan password langsung -> aktif langsung, loginMethods=["email"], tanpa email tautan.
	resE, err := svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "aktif.email@toko.id",
		Name:        "Aktif E",
		LoginMethod: "email",
		Password:    "KopiPagi2026",
	}))
	if err != nil {
		t.Fatalf("CreateEmployee email: %v", err)
	}
	if resE.Msg.Employee.InviteMethod != "email" || resE.Msg.Employee.Status != "active" ||
		len(resE.Msg.Employee.LoginMethods) != 1 || resE.Msg.Employee.LoginMethods[0] != "email" ||
		!resE.Msg.Employee.MustChangePassword {
		t.Fatalf("created email employee = %+v", resE.Msg.Employee)
	}
	if len(store.tokens) != 0 {
		t.Fatalf("metode email dengan password langsung tidak boleh membuat token undangan, dapat %d", len(store.tokens))
	}

	msgs := disp.snapshot()
	if len(msgs) != 1 {
		t.Fatalf("jumlah email terkirim = %d, mau 1 (khusus undangan Google)", len(msgs))
	}
	if strings.Contains(msgs[0].TextBody, "/atur-password") || strings.Contains(msgs[0].HTMLBody, "/atur-password") {
		t.Fatalf("email undangan google tidak boleh berisi link atur-password: %s", msgs[0].TextBody)
	}
	var _ = password.MinLength

	// 3. Tolak metode tidak valid dan tolak email duplikat lintas toko tanpa membocorkan nama toko lain.
	if _, err := svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       "baru@toko.id",
		LoginMethod: "sms",
	})); connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("metode invalid code = %v, mau InvalidArgument", connect.CodeOf(err))
	}
	if _, err := svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       ownerB.Email,
		LoginMethod: "google",
	})); connect.CodeOf(err) != connect.CodeAlreadyExists || !strings.Contains(err.Error(), "toko lain") {
		t.Fatalf("email lintas toko error = %v", err)
	}
	if _, err := svc.CreateEmployee(ctxA, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email:       onlyEmail.Email,
		LoginMethod: "email",
		Password:    "KopiPagi2026",
	})); connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Fatalf("email duplikat sama toko error = %v", err)
	}

	// 4. ListEmployees mengembalikan login_methods untuk Owner, Google-only, Email-only, dan pending;
	// terisolasi ke toko A; tanpa data sensitif.
	listResp, err := svc.ListEmployees(ctxA, connect.NewRequest(&posv1.ListEmployeesRequest{}))
	if err != nil {
		t.Fatalf("ListEmployees: %v", err)
	}
	if len(listResp.Msg.Employees) != 5 {
		t.Fatalf("jumlah karyawan toko A = %d, mau 5", len(listResp.Msg.Employees))
	}
	byEmail := make(map[string]*posv1.Employee, 5)
	for _, e := range listResp.Msg.Employees {
		if e.Email == ownerB.Email {
			t.Fatalf("kebocoran lintas toko: karyawan toko B ikut tampil")
		}
		byEmail[e.Email] = e
	}
	rawJSON, _ := json.Marshal(listResp.Msg.Employees)
	for _, secret := range []string{"$argon2id$", "sub-owner-a-secret", "sub-kasir-g-secret"} {
		if strings.Contains(string(rawJSON), secret) {
			t.Fatalf("respons ListEmployees membocorkan data sensitif %q", secret)
		}
	}
	if got := byEmail[ownerA.Email].LoginMethods; len(got) != 2 || got[0] != "email" || got[1] != "google" {
		t.Fatalf("Owner A loginMethods = %v, mau [email google]", got)
	}
	if got := byEmail[onlyGoogle.Email].LoginMethods; len(got) != 1 || got[0] != "google" {
		t.Fatalf("onlyGoogle loginMethods = %v, mau [google]", got)
	}
	if got := byEmail[onlyEmail.Email].LoginMethods; len(got) != 1 || got[0] != "email" {
		t.Fatalf("onlyEmail loginMethods = %v, mau [email]", got)
	}
}
