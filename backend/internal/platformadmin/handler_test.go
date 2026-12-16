package platformadmin

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

type memAdminStore struct {
	mu        sync.Mutex
	admins    map[string]db.PlatformAdmin
	adminsID  map[uuid.UUID]db.PlatformAdmin
	settings  db.PlatformSetting
	auditLogs []db.PlatformAuditLog
	stores    map[int32]db.Store
	storeEmps map[int32][]uuid.UUID
}

func newMemAdminStore() *memAdminStore {
	return &memAdminStore{
		admins:    make(map[string]db.PlatformAdmin),
		adminsID:  make(map[uuid.UUID]db.PlatformAdmin),
		settings:  db.PlatformSetting{ID: 1, RegistrationEnabled: false, RegistrationAllowlist: ""},
		stores:    make(map[int32]db.Store),
		storeEmps: make(map[int32][]uuid.UUID),
	}
}

func (m *memAdminStore) GetPlatformAdminByEmail(_ context.Context, email string) (db.PlatformAdmin, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	a, ok := m.admins[email]
	if !ok {
		return db.PlatformAdmin{}, pgx.ErrNoRows
	}
	return a, nil
}

func (m *memAdminStore) GetPlatformAdminByID(_ context.Context, id uuid.UUID) (db.PlatformAdmin, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	a, ok := m.adminsID[id]
	if !ok || !a.IsActive {
		return db.PlatformAdmin{}, pgx.ErrNoRows
	}
	return a, nil
}

func (m *memAdminStore) UpsertBootstrapPlatformAdmin(_ context.Context, arg db.UpsertBootstrapPlatformAdminParams) (db.PlatformAdmin, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	a := db.PlatformAdmin{
		ID: uuid.New(), Email: arg.Column1, Name: arg.Name,
		PasswordHash: arg.PasswordHash, IsActive: true,
	}
	m.admins[arg.Column1] = a
	m.adminsID[a.ID] = a
	return a, nil
}

func (m *memAdminStore) GetPlatformSettings(_ context.Context) (db.PlatformSetting, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.settings, nil
}

func (m *memAdminStore) UpdatePlatformSettings(_ context.Context, arg db.UpdatePlatformSettingsParams) (db.PlatformSetting, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.settings.RegistrationEnabled = arg.RegistrationEnabled
	m.settings.RegistrationAllowlist = arg.RegistrationAllowlist
	m.settings.UpdatedBy = arg.UpdatedBy
	m.settings.UpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	return m.settings, nil
}

func (m *memAdminStore) InsertPlatformAuditLog(_ context.Context, arg db.InsertPlatformAuditLogParams) (db.PlatformAuditLog, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	entry := db.PlatformAuditLog{
		ID: uuid.New(), AdminID: arg.AdminID, Action: arg.Action,
		TargetStoreID: arg.TargetStoreID, Reason: arg.Reason,
		MetadataJson: arg.MetadataJson, Ip: arg.Ip,
		CreatedAt: pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}
	m.auditLogs = append(m.auditLogs, entry)
	return entry, nil
}

func (m *memAdminStore) ListPlatformAuditLogs(_ context.Context, _ db.ListPlatformAuditLogsParams) ([]db.ListPlatformAuditLogsRow, error) {
	return nil, nil
}

func (m *memAdminStore) AdminGetPlatformOverview(_ context.Context) (db.AdminGetPlatformOverviewRow, error) {
	return db.AdminGetPlatformOverviewRow{TotalStores: int64(len(m.stores)), ActiveStores: 1}, nil
}

func (m *memAdminStore) AdminListStores(_ context.Context, _ db.AdminListStoresParams) ([]db.AdminListStoresRow, error) {
	return nil, nil
}

func (m *memAdminStore) AdminGetStoreDetail(_ context.Context, id int32) (db.AdminGetStoreDetailRow, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	s, ok := m.stores[id]
	if !ok {
		return db.AdminGetStoreDetailRow{}, pgx.ErrNoRows
	}
	return db.AdminGetStoreDetailRow{ID: s.ID, Name: s.Name, Status: s.Status}, nil
}

func (m *memAdminStore) AdminListStoreEmployees(_ context.Context, _ int32) ([]db.AdminListStoreEmployeesRow, error) {
	return nil, nil
}

func (m *memAdminStore) AdminListStoreEmployeeIDs(_ context.Context, storeID int32) ([]uuid.UUID, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.storeEmps[storeID], nil
}

func (m *memAdminStore) AdminSuspendStore(_ context.Context, arg db.AdminSuspendStoreParams) (db.Store, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	s, ok := m.stores[arg.ID]
	if !ok {
		return db.Store{}, pgx.ErrNoRows
	}
	s.Status = "suspended"
	s.SuspendedReason = arg.SuspendedReason
	m.stores[arg.ID] = s
	return s, nil
}

func (m *memAdminStore) AdminActivateStore(_ context.Context, id int32) (db.Store, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	s, ok := m.stores[id]
	if !ok {
		return db.Store{}, pgx.ErrNoRows
	}
	s.Status = "active"
	s.SuspendedReason = ""
	m.stores[id] = s
	return s, nil
}

type memAdminSessions struct {
	mu   sync.Mutex
	data map[string]uuid.UUID
}

func (s *memAdminSessions) SaveAdminSession(_ context.Context, h string, id uuid.UUID, _ time.Duration) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.data[h] = id
	return nil
}

func (s *memAdminSessions) GetAdminSessionID(_ context.Context, h string) (uuid.UUID, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	id, ok := s.data[h]
	if !ok {
		return uuid.Nil, pgx.ErrNoRows
	}
	return id, nil
}

func (s *memAdminSessions) DeleteAdminSession(_ context.Context, h string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.data, h)
	return nil
}

type stubEmpSessions struct {
	revoked []uuid.UUID
}

func (s *stubEmpSessions) SaveSession(context.Context, string, uuid.UUID, time.Duration) error {
	return nil
}
func (s *stubEmpSessions) GetSessionEmployeeID(context.Context, string) (uuid.UUID, error) {
	return uuid.Nil, pgx.ErrNoRows
}
func (s *stubEmpSessions) DeleteSession(context.Context, string) error { return nil }
func (s *stubEmpSessions) DeleteSessionsByEmployee(_ context.Context, id uuid.UUID) error {
	s.revoked = append(s.revoked, id)
	return nil
}

func TestPlatformAdminAuthIsolationSuspendAndPolicy(t *testing.T) {
	store := newMemAdminStore()
	adminSess := &memAdminSessions{data: make(map[string]uuid.UUID)}
	empSess := &stubEmpSessions{}
	hasher := password.NewHasher(2, password.Params{
		Memory: 8 * 1024, Iterations: 1, Parallelism: 1, SaltLen: 16, KeyLen: 32,
	})

	// 1. Bootstrap admin dari env.
	if err := BootstrapPlatformAdmin(context.Background(), store, hasher, "admin@platform.id", "admin-rahasia-2026", "Super Admin"); err != nil {
		t.Fatalf("BootstrapPlatformAdmin gagal: %v", err)
	}

	empID := uuid.New()
	store.stores[2] = db.Store{ID: 2, Name: "Warung Uji", Status: "active"}
	store.storeEmps[2] = []uuid.UUID{empID}

	h := NewHandlers(Config{SessionTTL: time.Hour}, store, adminSess, empSess, hasher, nil, HealthChecker{})

	// 2. Login password salah -> 401.
	badBody, _ := json.Marshal(map[string]string{"email": "admin@platform.id", "password": "salah-sekali-2026"})
	recBad := httptest.NewRecorder()
	h.Login(recBad, httptest.NewRequest(http.MethodPost, "/api/admin/auth/login", bytes.NewReader(badBody)))
	if recBad.Code != http.StatusUnauthorized {
		t.Fatalf("password salah harus 401, dapat %d", recBad.Code)
	}

	// 3. Login benar -> 200 + cookie pos_admin_session (SameSite=Strict).
	okBody, _ := json.Marshal(map[string]string{"email": "admin@platform.id", "password": "admin-rahasia-2026"})
	recOK := httptest.NewRecorder()
	h.Login(recOK, httptest.NewRequest(http.MethodPost, "/api/admin/auth/login", bytes.NewReader(okBody)))
	if recOK.Code != http.StatusOK {
		t.Fatalf("login admin benar gagal: %d %s", recOK.Code, recOK.Body.String())
	}
	cookies := recOK.Result().Cookies()
	if len(cookies) == 0 || cookies[0].Name != AdminCookieName || cookies[0].SameSite != http.SameSiteStrictMode {
		t.Fatalf("cookie pos_admin_session tidak sesuai: %+v", cookies)
	}
	adminCookie := cookies[0]

	// 4. Isolasi sesi: cookie karyawan pos_session ditolak 401 oleh RequireAdmin.
	protected := h.RequireAdmin(http.HandlerFunc(h.Overview))
	reqEmpCookie := httptest.NewRequest(http.MethodGet, "/api/admin/overview", nil)
	reqEmpCookie.AddCookie(&http.Cookie{Name: "pos_session", Value: "tok-karyawan"})
	recIso := httptest.NewRecorder()
	protected.ServeHTTP(recIso, reqEmpCookie)
	if recIso.Code != http.StatusUnauthorized {
		t.Fatalf("cookie pos_session harus ditolak 401 di /api/admin/*, dapat %d", recIso.Code)
	}

	// 5. Suspend toko: wajib alasan, cabut sesi karyawan toko, catat audit log.
	mux := http.NewServeMux()
	mux.Handle("POST /api/admin/stores/{id}/suspend", h.RequireAdmin(http.HandlerFunc(h.SuspendStore)))
	mux.Handle("PUT /api/admin/settings/registration", h.RequireAdmin(http.HandlerFunc(h.UpdateRegistrationSettings)))

	reqNoReason := httptest.NewRequest(http.MethodPost, "/api/admin/stores/2/suspend", bytes.NewBufferString(`{"reason":""}`))
	reqNoReason.AddCookie(adminCookie)
	recNoReason := httptest.NewRecorder()
	mux.ServeHTTP(recNoReason, reqNoReason)
	if recNoReason.Code != http.StatusBadRequest {
		t.Fatalf("suspend tanpa alasan harus 400, dapat %d", recNoReason.Code)
	}

	reqSuspend := httptest.NewRequest(http.MethodPost, "/api/admin/stores/2/suspend", bytes.NewBufferString(`{"reason":"Tunggakan langganan"}`))
	reqSuspend.AddCookie(adminCookie)
	recSuspend := httptest.NewRecorder()
	mux.ServeHTTP(recSuspend, reqSuspend)
	if recSuspend.Code != http.StatusOK {
		t.Fatalf("suspend valid gagal: %d %s", recSuspend.Code, recSuspend.Body.String())
	}
	if store.stores[2].Status != "suspended" || len(empSess.revoked) != 1 || empSess.revoked[0] != empID {
		t.Fatalf("status toko / pencabutan sesi salah: status=%s revoked=%v", store.stores[2].Status, empSess.revoked)
	}

	// 6. Update pengaturan pendaftaran di /admin langsung mengubah DBRegistrationPolicyProvider.
	policy := NewDBRegistrationPolicyProvider(store, false, nil)
	if open, _, _ := policy.GetRegistrationPolicy(context.Background()); open {
		t.Fatal("sebelum diubah, pendaftaran harus false")
	}

	reqPolicy := httptest.NewRequest(http.MethodPut, "/api/admin/settings/registration",
		bytes.NewBufferString(`{"registrationEnabled":true,"registrationAllowlist":"Beta@Toko.id, uji@toko.id","reason":"Buka beta"}`))
	reqPolicy.AddCookie(adminCookie)
	recPolicy := httptest.NewRecorder()
	mux.ServeHTTP(recPolicy, reqPolicy)
	if recPolicy.Code != http.StatusOK {
		t.Fatalf("update registration settings gagal: %d %s", recPolicy.Code, recPolicy.Body.String())
	}
	open, allow, err := policy.GetRegistrationPolicy(context.Background())
	if err != nil || !open {
		t.Fatalf("kebijakan DB harus langsung aktif: open=%v err=%v", open, err)
	}
	if _, ok := allow["beta@toko.id"]; !ok {
		t.Fatalf("allowlist tidak dinormalisasi: %+v", allow)
	}
	if len(store.auditLogs) < 3 {
		t.Fatalf("harapan minimal 3 audit log (login, suspend, settings), dapat %d", len(store.auditLogs))
	}
}
