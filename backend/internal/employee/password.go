package employee

import (
	"context"
	"encoding/json"
	"errors"
	"log"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

// PasswordResetStore adalah subset query DB untuk reset password karyawan oleh owner.
type PasswordResetStore interface {
	ResetEmployeePassword(ctx context.Context, arg db.ResetEmployeePasswordParams) (db.Employee, error)
	InsertAuditLog(ctx context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error)
}

// PasswordResetConfig menyediakan dependensi opsional untuk pengelolaan password karyawan.
type PasswordResetConfig struct {
	Store  PasswordResetStore
	Hasher *password.Hasher
}

func WithPasswordResetConfig(cfg PasswordResetConfig) ServiceOption {
	return func(s *Service) {
		s.pwResetCfg = cfg
	}
}

func (s *Service) effectiveHasher() *password.Hasher {
	if s.pwResetCfg.Hasher != nil {
		return s.pwResetCfg.Hasher
	}
	return s.pinCfg.Hasher
}

// ResetEmployeePassword mengatur password baru untuk karyawan di toko sendiri (khusus owner),
// menandai must_change_password = true, mencabut semua sesi target, dan mencatat audit log.
func (s *Service) ResetEmployeePassword(
	ctx context.Context,
	req *connect.Request[posv1.ResetEmployeePasswordRequest],
) (*connect.Response[posv1.ResetEmployeePasswordResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	caller, ok := auth.FromContext(ctx)
	if !ok || caller.StoreID <= 0 {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	hasher := s.effectiveHasher()
	if s.pwResetCfg.Store == nil || hasher == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("layanan reset password belum tersedia"))
	}

	targetID, err := uuid.Parse(req.Msg.EmployeeId)
	if err != nil {
		return nil, invalid("id karyawan bukan UUID valid")
	}
	if targetID == caller.ID {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("gunakan menu Ubah Password untuk mengganti password sendiri"))
	}

	if err := password.ValidateInitial(req.Msg.NewPassword); err != nil {
		return nil, invalid(err.Error())
	}

	target, err := s.q.GetEmployeeByIDInStore(ctx, db.GetEmployeeByIDInStoreParams{
		ID:      targetID,
		StoreID: caller.StoreID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if target.Status == "inactive" || !target.IsActive {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("akun karyawan tidak aktif"))
	}

	hashed, hErr := hasher.Hash(ctx, req.Msg.NewPassword)
	if errors.Is(hErr, password.ErrBusy) {
		return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
	}
	if hErr != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal memproses password baru"))
	}

	updated, err := s.pwResetCfg.Store.ResetEmployeePassword(ctx, db.ResetEmployeePasswordParams{
		ID:           targetID,
		StoreID:      caller.StoreID,
		PasswordHash: pgtype.Text{String: hashed, Valid: true},
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal mereset password karyawan"))
	}

	if s.inviteCfg.TokenStore != nil {
		_ = s.inviteCfg.TokenStore.RevokeActiveAuthTokensByEmployee(ctx, pgtype.UUID{Bytes: targetID, Valid: true})
	}
	if s.sessions != nil {
		_ = s.sessions.DeleteSessionsByEmployee(ctx, targetID)
	}

	afterJSON, _ := json.Marshal(map[string]any{
		"target_employee_id":   targetID.String(),
		"must_change_password": true,
	})
	_, _ = s.pwResetCfg.Store.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    caller.StoreID,
		ActorID:    caller.ID,
		ActorRole:  caller.Role,
		Action:     "employee_password_reset",
		EntityType: "employee",
		EntityID:   targetID,
		AfterData:  afterJSON,
	})

	log.Printf("security event=employee_password_reset actor_id=%s target_id=%s store_id=%d",
		caller.ID, targetID, caller.StoreID)

	return connect.NewResponse(&posv1.ResetEmployeePasswordResponse{Employee: toProto(updated)}), nil
}
