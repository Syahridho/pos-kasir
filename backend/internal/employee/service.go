package employee

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"net/mail"
	"net/netip"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
)

const (
	addEmployeeLimit  = 20
	addEmployeeWindow = time.Minute
)

// Store adalah query yang dipakai service; *db.Queries memenuhinya.
type Store interface {
	GetEmployeeByIDInStore(ctx context.Context, arg db.GetEmployeeByIDInStoreParams) (db.Employee, error)
	GetEmployeeByEmail(ctx context.Context, email string) (db.Employee, error)
	ListEmployees(ctx context.Context, storeID int32) ([]db.Employee, error)
	CreateEmployee(ctx context.Context, arg db.CreateEmployeeParams) (db.Employee, error)
	UpdateEmployee(ctx context.Context, arg db.UpdateEmployeeParams) (db.Employee, error)
	RemoveEmployee(ctx context.Context, arg db.RemoveEmployeeParams) (db.Employee, error)
}

// SessionRevoker mencabut sesi karyawan di Redis saat akun dinonaktifkan/dihapus.
type SessionRevoker interface {
	DeleteSessionsByEmployee(ctx context.Context, employeeID uuid.UUID) error
}

// InviteTokenStore adalah subset query token autentikasi untuk undangan dan pencabutan token.
type InviteTokenStore interface {
	InsertAuthToken(ctx context.Context, arg db.InsertAuthTokenParams) (db.AuthToken, error)
	RevokeActiveAuthTokensByEmployee(ctx context.Context, employeeID pgtype.UUID) error
	RevokeActiveAuthTokensByEmployeeAndKind(ctx context.Context, arg db.RevokeActiveAuthTokensByEmployeeAndKindParams) error
}

// InviteMailConfig mengatur pengiriman email undangan karyawan (K7, K9).
type InviteMailConfig struct {
	Mailer                mailer.Dispatcher
	TokenStore            InviteTokenStore
	AppBaseURL            string
	TrustedProxies        []netip.Prefix
	MailLimitPerEmailHour int
	MailCooldownSec       int
	MailLimitPerIPHour    int
}

type ServiceOption func(*Service)

func WithInviteMail(cfg InviteMailConfig) ServiceOption {
	return func(s *Service) {
		s.inviteCfg = cfg
	}
}

type Service struct {
	q          Store
	sessions   SessionRevoker
	limiter    auth.RateLimiter
	inviteCfg  InviteMailConfig
	pinCfg     PinConfig
	pwResetCfg PasswordResetConfig
}

func NewService(q Store, sessions SessionRevoker, limiter auth.RateLimiter, opts ...ServiceOption) *Service {
	s := &Service{q: q, sessions: sessions, limiter: limiter}
	if ts, ok := q.(InviteTokenStore); ok {
		s.inviteCfg.TokenStore = ts
	}
	if ps, ok := q.(PinStore); ok {
		s.pinCfg.Store = ps
	}
	if pwr, ok := q.(PasswordResetStore); ok {
		s.pwResetCfg.Store = pwr
	}
	if psm, ok := sessions.(auth.PinSessionManager); ok {
		s.pinCfg.PinSessions = psm
	}
	for _, opt := range opts {
		opt(s)
	}
	return s
}

func (s *Service) GetMe(
	ctx context.Context,
	_ *connect.Request[posv1.GetMeRequest],
) (*connect.Response[posv1.GetMeResponse], error) {
	emp, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	return connect.NewResponse(&posv1.GetMeResponse{Employee: toProto(emp)}), nil
}

func (s *Service) ListEmployees(
	ctx context.Context,
	_ *connect.Request[posv1.ListEmployeesRequest],
) (*connect.Response[posv1.ListEmployeesResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	rows, err := s.q.ListEmployees(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	out := make([]*posv1.Employee, 0, len(rows))
	for _, e := range rows {
		out = append(out, toProto(e))
	}
	return connect.NewResponse(&posv1.ListEmployeesResponse{Employees: out}), nil
}

func (s *Service) CreateEmployee(
	ctx context.Context,
	req *connect.Request[posv1.CreateEmployeeRequest],
) (*connect.Response[posv1.CreateEmployeeResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)

	if s.limiter != nil {
		allowed, err := s.limiter.Allow(ctx, "add_employee:"+caller.ID.String(), addEmployeeLimit, addEmployeeWindow)
		if err == nil && !allowed {
			return nil, connect.NewError(connect.CodeResourceExhausted, errors.New("terlalu banyak permintaan tambah karyawan, coba lagi sebentar"))
		}
	}

	email := strings.ToLower(strings.TrimSpace(req.Msg.Email))
	if !validEmail(email) {
		return nil, invalid("format email tidak valid")
	}

	role := strings.TrimSpace(req.Msg.Role)
	if role == "" {
		role = "cashier"
	}
	if !validRole(role) {
		return nil, invalid("role harus owner atau cashier")
	}

	loginMethod := strings.ToLower(strings.TrimSpace(req.Msg.LoginMethod))
	if loginMethod == "" {
		loginMethod = "google"
	}
	if loginMethod != "google" && loginMethod != "email" {
		return nil, invalid("metode login harus google atau email")
	}

	var (
		pwHash             pgtype.Text
		status             = "pending"
		mustChangePassword = false
	)
	if loginMethod == "email" {
		if err := password.ValidateInitial(req.Msg.Password); err != nil {
			return nil, invalid(err.Error())
		}
		hasher := s.effectiveHasher()
		if hasher == nil {
			return nil, connect.NewError(connect.CodeInternal, errors.New("layanan password belum tersedia"))
		}
		hashed, hErr := hasher.Hash(ctx, req.Msg.Password)
		if errors.Is(hErr, password.ErrBusy) {
			return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
		}
		if hErr != nil {
			return nil, connect.NewError(connect.CodeInternal, errors.New("gagal memproses password"))
		}
		pwHash = pgtype.Text{String: hashed, Valid: true}
		status = "active"
		mustChangePassword = true
	} else if req.Msg.Password != "" {
		return nil, invalid("password hanya digunakan untuk metode login email")
	}

	// Cek keunikan email lintas toko tanpa membocorkan nama toko lain.
	if existing, gErr := s.q.GetEmployeeByEmail(ctx, email); gErr == nil {
		if existing.StoreID != storeID {
			return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("Email ini sudah terdaftar di toko lain"))
		}
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("email sudah terdaftar"))
	} else if !errors.Is(gErr, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, gErr)
	}

	emp, err := s.q.CreateEmployee(ctx, db.CreateEmployeeParams{
		StoreID:            storeID,
		Name:               strings.TrimSpace(req.Msg.Name),
		Email:              email,
		Phone:              strings.TrimSpace(req.Msg.Phone),
		Role:               role,
		Status:             status,
		IsActive:           true,
		InvitedBy:          pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		InviteMethod:       loginMethod,
		PasswordHash:       pwHash,
		MustChangePassword: mustChangePassword,
	})
	if isUniqueViolation(err) {
		if existing, gErr := s.q.GetEmployeeByEmail(ctx, email); gErr == nil && existing.StoreID != storeID {
			return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("Email ini sudah terdaftar di toko lain"))
		}
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("email sudah terdaftar"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if loginMethod == "google" {
		// Metode Google tetap mengirim pemberitahuan tanpa tautan password;
		// karyawan akan aktif saat login Google pertama kali.
		s.enqueueInviteEmail(ctx, emp, "")
	} else {
		log.Printf("security event=employee_created_with_password employee_id=%s store_id=%d actor_id=%s",
			emp.ID, storeID, caller.ID)
	}

	return connect.NewResponse(&posv1.CreateEmployeeResponse{Employee: toProto(emp)}), nil
}

func (s *Service) enqueueInviteEmail(ctx context.Context, emp db.Employee, clientIP string) {
	if s.inviteCfg.Mailer == nil {
		return
	}
	method := auth.NormalizeInviteMethod(emp.InviteMethod)
	if method == "email" && s.inviteCfg.TokenStore == nil {
		return
	}
	if !auth.CheckEmailSendRateLimit(
		ctx,
		s.limiter,
		emp.Email,
		clientIP,
		s.inviteCfg.MailLimitPerEmailHour,
		s.inviteCfg.MailCooldownSec,
		s.inviteCfg.MailLimitPerIPHour,
	) {
		log.Printf("security event=mail_rate_limited kind=invite employee_id=%s store_id=%d", emp.ID, emp.StoreID)
		return
	}
	if method == "google" {
		_ = s.inviteCfg.Mailer.Enqueue(mailer.BuildGoogleInviteEmail(s.inviteCfg.AppBaseURL, emp.Email))
		return
	}
	empUUID := pgtype.UUID{Bytes: emp.ID, Valid: true}
	_ = s.inviteCfg.TokenStore.RevokeActiveAuthTokensByEmployeeAndKind(ctx, db.RevokeActiveAuthTokensByEmployeeAndKindParams{
		EmployeeID: empUUID,
		Kind:       auth.TokenKindInvite,
	})
	rawTok, tokHash, err := auth.GenerateAuthToken()
	if err != nil {
		return
	}
	if _, err := s.inviteCfg.TokenStore.InsertAuthToken(ctx, db.InsertAuthTokenParams{
		StoreID:    pgtype.Int4{Int32: emp.StoreID, Valid: true},
		EmployeeID: empUUID,
		Email:      emp.Email,
		Kind:       auth.TokenKindInvite,
		TokenHash:  tokHash,
		ExpiresAt:  pgtype.Timestamptz{Time: time.Now().Add(auth.InviteTokenTTL), Valid: true},
	}); err != nil {
		return
	}
	_ = s.inviteCfg.Mailer.Enqueue(mailer.BuildInviteEmail(s.inviteCfg.AppBaseURL, emp.Email, rawTok))
}

// ResendInviteHandler melayani POST /auth/employees/{id}/resend-invite (khusus owner, store_id dari sesi, K9).
func (s *Service) ResendInviteHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeHTTPJSON(w, http.StatusMethodNotAllowed, map[string]string{"error": "Hanya metode POST yang didukung."})
		return
	}
	if err := auth.RequireOwner(r.Context()); err != nil {
		writeHTTPJSON(w, http.StatusForbidden, map[string]string{"error": "Aksi ini hanya untuk pemilik toko."})
		return
	}
	storeID, err := auth.StoreIDFromContext(r.Context())
	if err != nil {
		writeHTTPJSON(w, http.StatusUnauthorized, map[string]string{"error": "Sesi tidak valid."})
		return
	}
	idStr := strings.TrimSpace(r.PathValue("id"))
	empID, err := uuid.Parse(idStr)
	if err != nil {
		writeHTTPJSON(w, http.StatusBadRequest, map[string]string{"error": "ID karyawan tidak valid."})
		return
	}
	emp, err := s.q.GetEmployeeByIDInStore(r.Context(), db.GetEmployeeByIDInStoreParams{
		ID:      empID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		writeHTTPJSON(w, http.StatusNotFound, map[string]string{"error": "Karyawan tidak ditemukan."})
		return
	}
	if err != nil {
		writeHTTPJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat data karyawan."})
		return
	}
	if emp.Status != "pending" {
		writeHTTPJSON(w, http.StatusBadRequest, map[string]string{"error": "Undangan hanya dapat dikirim ulang untuk karyawan yang belum aktif."})
		return
	}

	clientIP := auth.ClientIP(r, s.inviteCfg.TrustedProxies)
	s.enqueueInviteEmail(r.Context(), emp, clientIP)

	// K7: selalu balas sukses generik walau batas kirim tercapai.
	writeHTTPJSON(w, http.StatusOK, map[string]string{"message": "Undangan telah dikirim ulang."})
}

func writeHTTPJSON(w http.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func (s *Service) UpdateEmployee(
	ctx context.Context,
	req *connect.Request[posv1.UpdateEmployeeRequest],
) (*connect.Response[posv1.UpdateEmployeeResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	id, err := uuid.Parse(req.Msg.Id)
	if err != nil {
		return nil, invalid("id karyawan bukan UUID valid")
	}
	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, invalid("nama wajib diisi")
	}
	role := strings.TrimSpace(req.Msg.Role)
	if !validRole(role) {
		return nil, invalid("role harus owner atau cashier")
	}

	emp, err := s.q.UpdateEmployee(ctx, db.UpdateEmployeeParams{
		ID:       id,
		Name:     name,
		Phone:    strings.TrimSpace(req.Msg.Phone),
		Role:     role,
		IsActive: req.Msg.IsActive,
		StoreID:  storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		if _, getErr := s.q.GetEmployeeByIDInStore(ctx, db.GetEmployeeByIDInStoreParams{
			ID:      id,
			StoreID: storeID,
		}); errors.Is(getErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
		}
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			errors.New("owner terakhir yang aktif tidak boleh dinonaktifkan atau diturunkan perannya"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Sesi dan token aktif karyawan yang dinonaktifkan langsung dicabut (K10).
	if !emp.IsActive {
		if s.inviteCfg.TokenStore != nil {
			_ = s.inviteCfg.TokenStore.RevokeActiveAuthTokensByEmployee(ctx, pgtype.UUID{Bytes: emp.ID, Valid: true})
		}
		if s.sessions != nil {
			if err := s.sessions.DeleteSessionsByEmployee(ctx, emp.ID); err != nil {
				return nil, connect.NewError(connect.CodeInternal, err)
			}
		}
	}

	return connect.NewResponse(&posv1.UpdateEmployeeResponse{Employee: toProto(emp)}), nil
}

func (s *Service) RemoveEmployee(
	ctx context.Context,
	req *connect.Request[posv1.RemoveEmployeeRequest],
) (*connect.Response[posv1.RemoveEmployeeResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)

	id, err := uuid.Parse(req.Msg.Id)
	if err != nil {
		return nil, invalid("id karyawan bukan UUID valid")
	}
	if id == caller.ID {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("tidak dapat menghapus akun sendiri"))
	}

	emp, err := s.q.RemoveEmployee(ctx, db.RemoveEmployeeParams{
		ID:      id,
		ID_2:    caller.ID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		if _, getErr := s.q.GetEmployeeByIDInStore(ctx, db.GetEmployeeByIDInStoreParams{
			ID:      id,
			StoreID: storeID,
		}); errors.Is(getErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
		}
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			errors.New("owner terakhir yang aktif tidak boleh dihapus"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if s.inviteCfg.TokenStore != nil {
		_ = s.inviteCfg.TokenStore.RevokeActiveAuthTokensByEmployee(ctx, pgtype.UUID{Bytes: emp.ID, Valid: true})
	}
	if s.sessions != nil {
		if err := s.sessions.DeleteSessionsByEmployee(ctx, emp.ID); err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
	}

	return connect.NewResponse(&posv1.RemoveEmployeeResponse{Employee: toProto(emp)}), nil
}

func validRole(role string) bool {
	return role == "owner" || role == "cashier"
}

func validEmail(email string) bool {
	if email == "" || strings.ContainsAny(email, " \t\n\r") {
		return false
	}
	addr, err := mail.ParseAddress(email)
	if err != nil || addr.Address != email {
		return false
	}
	at := strings.IndexByte(email, '@')
	return at > 0 && strings.Contains(email[at+1:], ".")
}

func invalid(msg string) error {
	return connect.NewError(connect.CodeInvalidArgument, errors.New(msg))
}

func isUniqueViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505"
}

func toProto(e db.Employee) *posv1.Employee {
	createdAt := ""
	if e.CreatedAt.Valid {
		createdAt = e.CreatedAt.Time.Format(time.RFC3339)
	}
	return &posv1.Employee{
		Id:                 e.ID.String(),
		Name:               e.Name,
		Email:              e.Email,
		Phone:              e.Phone,
		Role:               e.Role,
		IsActive:           e.IsActive,
		Status:             e.Status,
		AvatarUrl:          e.AvatarUrl,
		CreatedAt:          createdAt,
		HasPin:             e.PinHash.Valid && e.PinHash.String != "",
		LoginMethods:       auth.ComputeLoginMethods(e),
		InviteMethod:       auth.NormalizeInviteMethod(e.InviteMethod),
		MustChangePassword: e.MustChangePassword,
	}
}
