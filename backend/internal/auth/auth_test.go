package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

type fakeVerifier struct {
	profiles map[string]GoogleProfile
	errs     map[string]error
}

func (f *fakeVerifier) Verify(_ context.Context, credential string) (GoogleProfile, error) {
	if err := f.errs[credential]; err != nil {
		return GoogleProfile{}, err
	}
	profile, ok := f.profiles[credential]
	if !ok {
		return GoogleProfile{}, errors.New("token tidak dikenal")
	}
	return profile, nil
}

type fakeSession struct {
	employeeID uuid.UUID
	expires    time.Time
	active     bool
}

type fakeSessionManager struct {
	sessions      map[string]fakeSession
	createdHashes []string
	deleted       []string
}

func newFakeSessionManager() *fakeSessionManager {
	return &fakeSessionManager{sessions: map[string]fakeSession{}}
}

func (m *fakeSessionManager) SaveSession(_ context.Context, tokenHash string, employeeID uuid.UUID, ttl time.Duration) error {
	m.createdHashes = append(m.createdHashes, tokenHash)
	m.sessions[tokenHash] = fakeSession{
		employeeID: employeeID,
		expires:    time.Now().Add(ttl),
		active:     true,
	}
	return nil
}

func (m *fakeSessionManager) GetSessionEmployeeID(_ context.Context, tokenHash string) (uuid.UUID, error) {
	s, ok := m.sessions[tokenHash]
	if !ok || !s.active || !time.Now().Before(s.expires) {
		return uuid.Nil, errors.New("session not found")
	}
	return s.employeeID, nil
}

func (m *fakeSessionManager) DeleteSession(_ context.Context, tokenHash string) error {
	m.deleted = append(m.deleted, tokenHash)
	delete(m.sessions, tokenHash)
	return nil
}

func (m *fakeSessionManager) DeleteSessionsByEmployee(_ context.Context, employeeID uuid.UUID) error {
	for k, s := range m.sessions {
		if s.employeeID == employeeID {
			delete(m.sessions, k)
		}
	}
	return nil
}

type fakeStore struct {
	byEmail map[string]db.Employee
	byID    map[uuid.UUID]db.Employee
}

func newFakeStore(employees ...db.Employee) *fakeStore {
	s := &fakeStore{
		byEmail: map[string]db.Employee{},
		byID:    map[uuid.UUID]db.Employee{},
	}
	for _, e := range employees {
		s.byEmail[strings.ToLower(e.Email)] = e
		s.byID[e.ID] = e
	}
	return s
}

func (f *fakeStore) GetEmployee(_ context.Context, id uuid.UUID) (db.Employee, error) {
	e, ok := f.byID[id]
	if !ok {
		return db.Employee{}, pgx.ErrNoRows
	}
	return e, nil
}

func (f *fakeStore) GetEmployeeWithStoreByEmail(_ context.Context, email string) (db.GetEmployeeWithStoreByEmailRow, error) {
	e, ok := f.byEmail[strings.ToLower(email)]
	if !ok || e.DeletedAt.Valid {
		return db.GetEmployeeWithStoreByEmailRow{}, pgx.ErrNoRows
	}
	return db.GetEmployeeWithStoreByEmailRow{
		ID:          e.ID,
		StoreID:     e.StoreID,
		Name:        e.Name,
		Email:       e.Email,
		Phone:       e.Phone,
		Role:        e.Role,
		IsActive:    e.IsActive,
		Status:      e.Status,
		AvatarUrl:   e.AvatarUrl,
		InvitedBy:   e.InvitedBy,
		CreatedAt:   e.CreatedAt,
		DeletedAt:   e.DeletedAt,
		StoreStatus: "active",
	}, nil
}

func (f *fakeStore) ActivateEmployeeFromGoogle(_ context.Context, arg db.ActivateEmployeeFromGoogleParams) (db.Employee, error) {
	e, ok := f.byID[arg.ID]
	if !ok {
		return db.Employee{}, pgx.ErrNoRows
	}
	if strings.TrimSpace(e.Name) == "" {
		e.Name = arg.Name
	}
	if arg.AvatarUrl != "" {
		e.AvatarUrl = arg.AvatarUrl
	}
	if arg.GoogleID != "" && (!e.GoogleID.Valid || e.GoogleID.String == "") {
		e.GoogleID = pgtype.Text{String: arg.GoogleID, Valid: true}
		e.GoogleLinkedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	}
	e.Status = "active"
	e.IsActive = true
	f.byID[e.ID] = e
	f.byEmail[strings.ToLower(e.Email)] = e
	return e, nil
}

func activeEmployee() db.Employee {
	return db.Employee{
		ID:       uuid.New(),
		StoreID:  1,
		Name:     "Sari",
		Email:    "sari@example.com",
		Phone:    "0812",
		Role:     "cashier",
		Status:   "active",
		IsActive: true,
	}
}

func TestGoogleLogin(t *testing.T) {
	tests := []struct {
		name         string
		verifyErr    error
		employee     *db.Employee
		wantStatus   int
		wantCookie   bool
		wantSessions int
	}{
		{
			name:         "login sukses",
			employee:     ptr(activeEmployee()),
			wantStatus:   http.StatusOK,
			wantCookie:   true,
			wantSessions: 1,
		},
		{
			name: "karyawan pending diaktifkan saat login pertama",
			employee: func() *db.Employee {
				e := activeEmployee()
				e.Name = ""
				e.Status = "pending"
				return &e
			}(),
			wantStatus:   http.StatusOK,
			wantCookie:   true,
			wantSessions: 1,
		},
		{
			name:       "token invalid",
			verifyErr:  errors.New("signature salah"),
			employee:   ptr(activeEmployee()),
			wantStatus: http.StatusUnauthorized,
		},
		{
			name:       "email belum diverifikasi",
			verifyErr:  errors.New("email belum diverifikasi Google"),
			employee:   ptr(activeEmployee()),
			wantStatus: http.StatusUnauthorized,
		},
		{
			name:       "email tidak terdaftar",
			wantStatus: http.StatusForbidden,
		},
		{
			name: "karyawan nonaktif",
			employee: func() *db.Employee {
				e := activeEmployee()
				e.IsActive = false
				e.Status = "inactive"
				return &e
			}(),
			wantStatus: http.StatusForbidden,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			store := newFakeStore()
			if tt.employee != nil {
				store.byEmail[strings.ToLower(tt.employee.Email)] = *tt.employee
				store.byID[tt.employee.ID] = *tt.employee
			}
			sessions := newFakeSessionManager()
			verifier := &fakeVerifier{
				profiles: map[string]GoogleProfile{
					"good": {
						Email:     "sari@example.com",
						Name:      "Sari Google",
						AvatarURL: "https://example.com/avatar.png",
					},
				},
				errs: map[string]error{},
			}
			if tt.verifyErr != nil {
				verifier.errs["good"] = tt.verifyErr
			}
			h := NewHandlers(Config{SessionTTL: time.Hour}, store, sessions, verifier)

			body, _ := json.Marshal(map[string]string{"credential": "good"})
			rec := httptest.NewRecorder()
			h.Google(rec, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(body)))

			if rec.Code != tt.wantStatus {
				t.Fatalf("status = %d, mau %d", rec.Code, tt.wantStatus)
			}
			cookies := rec.Result().Cookies()
			if tt.wantCookie {
				if len(cookies) != 1 {
					t.Fatalf("cookie = %d, mau 1", len(cookies))
				}
				c := cookies[0]
				if c.Name != CookieName || !c.HttpOnly || c.SameSite != http.SameSiteLaxMode || c.Path != "/" {
					t.Fatalf("atribut cookie tidak sesuai: %+v", c)
				}
				if c.MaxAge != 3600 {
					t.Fatalf("MaxAge = %d, mau 3600", c.MaxAge)
				}
				if len(sessions.createdHashes) != tt.wantSessions {
					t.Fatalf("sesi tersimpan = %d, mau %d", len(sessions.createdHashes), tt.wantSessions)
				}
				if sessions.createdHashes[0] == c.Value {
					t.Fatal("token mentah tidak boleh disimpan sebagai hash")
				}
				if hashToken(c.Value) != sessions.createdHashes[0] {
					t.Fatal("hash sesi tidak cocok dengan cookie")
				}
				updated := store.byEmail["sari@example.com"]
				if updated.Status != "active" {
					t.Fatalf("status = %q, mau active", updated.Status)
				}
				if updated.AvatarUrl != "https://example.com/avatar.png" {
					t.Fatalf("avatar = %q", updated.AvatarUrl)
				}
			} else if len(sessions.createdHashes) != 0 {
				t.Fatalf("sesi tidak boleh dibuat, dapat %d", len(sessions.createdHashes))
			}
		})
	}
}

func TestProfileFromClaims(t *testing.T) {
	tests := []struct {
		name    string
		claims  map[string]any
		want    string
		wantErr bool
	}{
		{"valid", map[string]any{"email": "Sari@Example.com", "email_verified": true, "name": "Sari"}, "sari@example.com", false},
		{"tidak terverifikasi", map[string]any{"email": "sari@example.com", "email_verified": false}, "", true},
		{"klaim verifikasi hilang", map[string]any{"email": "sari@example.com"}, "", true},
		{"email kosong", map[string]any{"email": "  ", "email_verified": true}, "", true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := profileFromClaims(tt.claims)
			if (err != nil) != tt.wantErr {
				t.Fatalf("err = %v, mauErr %v", err, tt.wantErr)
			}
			if got.Email != tt.want {
				t.Fatalf("email = %q, mau %q", got.Email, tt.want)
			}
		})
	}
}

func TestRequireSession(t *testing.T) {
	emp := activeEmployee()
	tests := []struct {
		name       string
		cookie     string
		session    *fakeSession
		empActive  bool
		wantStatus int
	}{
		{name: "tanpa cookie", empActive: true, wantStatus: http.StatusUnauthorized},
		{name: "token tak dikenal", cookie: "unknown", empActive: true, wantStatus: http.StatusUnauthorized},
		{
			name:   "sesi kedaluwarsa",
			cookie: "expired",
			session: &fakeSession{
				employeeID: emp.ID, expires: time.Now().Add(-time.Minute), active: true,
			},
			empActive:  true,
			wantStatus: http.StatusUnauthorized,
		},
		{
			name:   "karyawan dinonaktifkan",
			cookie: "inactive",
			session: &fakeSession{
				employeeID: emp.ID, expires: time.Now().Add(time.Hour), active: true,
			},
			empActive:  false,
			wantStatus: http.StatusUnauthorized,
		},
		{
			name:   "sesi valid",
			cookie: "valid",
			session: &fakeSession{
				employeeID: emp.ID, expires: time.Now().Add(time.Hour), active: true,
			},
			empActive:  true,
			wantStatus: http.StatusOK,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			e := emp
			if !tt.empActive {
				e.IsActive = false
				e.Status = "inactive"
			}
			store := newFakeStore(e)
			sessions := newFakeSessionManager()
			if tt.session != nil {
				sessions.sessions[hashToken(tt.cookie)] = *tt.session
			}
			next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				got, ok := FromContext(r.Context())
				if !ok || got.ID != emp.ID {
					t.Errorf("karyawan tidak ada di context")
				}
				w.WriteHeader(http.StatusOK)
			})

			req := httptest.NewRequest(http.MethodPost, "/pos.v1.ProductService/ListProducts", nil)
			if tt.cookie != "" {
				req.AddCookie(&http.Cookie{Name: CookieName, Value: tt.cookie})
			}
			rec := httptest.NewRecorder()
			RequireSession(store, sessions, next).ServeHTTP(rec, req)

			if rec.Code != tt.wantStatus {
				t.Fatalf("status = %d, mau %d", rec.Code, tt.wantStatus)
			}
			if tt.wantStatus == http.StatusUnauthorized && !strings.Contains(rec.Body.String(), "unauthenticated") {
				t.Fatalf("body tidak memuat kode unauthenticated: %s", rec.Body.String())
			}
		})
	}
}

func TestCheckOrigin(t *testing.T) {
	allowed := []string{"http://localhost:5173"}
	tests := []struct {
		name       string
		method     string
		origin     string
		wantStatus int
	}{
		{"POST tanpa origin", http.MethodPost, "", http.StatusOK},
		{"POST origin diizinkan", http.MethodPost, "http://localhost:5173", http.StatusOK},
		{"POST origin asing", http.MethodPost, "http://evil.example", http.StatusForbidden},
		{"GET origin asing tetap boleh", http.MethodGet, "http://evil.example", http.StatusOK},
		{"OPTIONS preflight", http.MethodOptions, "http://evil.example", http.StatusOK},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			next := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
				w.WriteHeader(http.StatusOK)
			})
			req := httptest.NewRequest(tt.method, "/auth/google", nil)
			if tt.origin != "" {
				req.Header.Set("Origin", tt.origin)
			}
			rec := httptest.NewRecorder()
			CheckOrigin(allowed, next).ServeHTTP(rec, req)

			if rec.Code != tt.wantStatus {
				t.Fatalf("status = %d, mau %d", rec.Code, tt.wantStatus)
			}
		})
	}
}

func TestLimitLogins(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	})
	h := LimitLogins(2, time.Minute, next)

	for i := 0; i < 2; i++ {
		rec := httptest.NewRecorder()
		h.ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/auth/google", nil))
		if rec.Code != http.StatusOK {
			t.Fatalf("percobaan %d = %d, mau 200", i+1, rec.Code)
		}
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/auth/google", nil))
	if rec.Code != http.StatusTooManyRequests {
		t.Fatalf("percobaan ke-3 = %d, mau 429", rec.Code)
	}
}

func ptr[T any](v T) *T { return &v }
