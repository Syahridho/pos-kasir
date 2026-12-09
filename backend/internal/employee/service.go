package employee

import (
	"context"
	"errors"
	"net/mail"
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
)

const (
	addEmployeeLimit  = 20
	addEmployeeWindow = time.Minute
)

// Store adalah query yang dipakai service; *db.Queries memenuhinya.
type Store interface {
	GetEmployee(ctx context.Context, id uuid.UUID) (db.Employee, error)
	ListEmployees(ctx context.Context) ([]db.Employee, error)
	CreateEmployee(ctx context.Context, arg db.CreateEmployeeParams) (db.Employee, error)
	UpdateEmployee(ctx context.Context, arg db.UpdateEmployeeParams) (db.Employee, error)
	RemoveEmployee(ctx context.Context, arg db.RemoveEmployeeParams) (db.Employee, error)
}

// SessionRevoker mencabut sesi karyawan di Redis saat akun dinonaktifkan/dihapus.
type SessionRevoker interface {
	DeleteSessionsByEmployee(ctx context.Context, employeeID uuid.UUID) error
}

type Service struct {
	q        Store
	sessions SessionRevoker
	limiter  auth.RateLimiter
}

func NewService(q Store, sessions SessionRevoker, limiter auth.RateLimiter) *Service {
	return &Service{q: q, sessions: sessions, limiter: limiter}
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
	rows, err := s.q.ListEmployees(ctx)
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

	emp, err := s.q.CreateEmployee(ctx, db.CreateEmployeeParams{
		Name:      strings.TrimSpace(req.Msg.Name),
		Email:     email,
		Phone:     strings.TrimSpace(req.Msg.Phone),
		Role:      role,
		Status:    "pending",
		IsActive:  true,
		InvitedBy: pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
	})
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("email sudah terdaftar"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.CreateEmployeeResponse{Employee: toProto(emp)}), nil
}

func (s *Service) UpdateEmployee(
	ctx context.Context,
	req *connect.Request[posv1.UpdateEmployeeRequest],
) (*connect.Response[posv1.UpdateEmployeeResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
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
	})
	if errors.Is(err, pgx.ErrNoRows) {
		if _, getErr := s.q.GetEmployee(ctx, id); errors.Is(getErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
		}
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			errors.New("owner terakhir yang aktif tidak boleh dinonaktifkan atau diturunkan perannya"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Sesi karyawan yang dinonaktifkan langsung tidak berlaku.
	if !emp.IsActive && s.sessions != nil {
		if err := s.sessions.DeleteSessionsByEmployee(ctx, emp.ID); err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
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
	caller, _ := auth.FromContext(ctx)

	id, err := uuid.Parse(req.Msg.Id)
	if err != nil {
		return nil, invalid("id karyawan bukan UUID valid")
	}
	if id == caller.ID {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("tidak dapat menghapus akun sendiri"))
	}

	emp, err := s.q.RemoveEmployee(ctx, db.RemoveEmployeeParams{
		ID:   id,
		ID_2: caller.ID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		if _, getErr := s.q.GetEmployee(ctx, id); errors.Is(getErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
		}
		return nil, connect.NewError(connect.CodeFailedPrecondition,
			errors.New("owner terakhir yang aktif tidak boleh dihapus"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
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
		Id:        e.ID.String(),
		Name:      e.Name,
		Email:     e.Email,
		Phone:     e.Phone,
		Role:      e.Role,
		IsActive:  e.IsActive,
		Status:    e.Status,
		AvatarUrl: e.AvatarUrl,
		CreatedAt: createdAt,
	}
}
