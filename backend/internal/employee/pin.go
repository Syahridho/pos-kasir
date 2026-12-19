package employee

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"math"
	"strings"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

// PinStore adalah subset query DB untuk pengelolaan PIN dan audit log.
type PinStore interface {
	SetEmployeePin(ctx context.Context, arg db.SetEmployeePinParams) (db.Employee, error)
	ResetEmployeePin(ctx context.Context, arg db.ResetEmployeePinParams) (db.Employee, error)
	InsertAuditLog(ctx context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error)
}

// PinConfig menyimpan dependensi untuk fitur PIN setelah login.
type PinConfig struct {
	Store       PinStore
	Hasher      *password.Hasher
	PinLimiter  auth.PinRateLimiter
	PinSessions auth.PinSessionManager
	Verifier    auth.TokenVerifier
}

func WithPinConfig(cfg PinConfig) ServiceOption {
	return func(s *Service) {
		s.pinCfg = cfg
	}
}

func isValidPinFormat(pin string) bool {
	if len(pin) != 6 {
		return false
	}
	for i := 0; i < 6; i++ {
		if pin[i] < '0' || pin[i] > '9' {
			return false
		}
	}
	return true
}

// CreatePin membuat PIN 6 angka untuk pengguna yang belum memiliki PIN.
func (s *Service) CreatePin(
	ctx context.Context,
	req *connect.Request[posv1.CreatePinRequest],
) (*connect.Response[posv1.CreatePinResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok || caller.StoreID <= 0 {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	if s.pinCfg.Store == nil || s.pinCfg.Hasher == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("layanan PIN belum tersedia"))
	}
	if caller.PinHash.Valid && caller.PinHash.String != "" {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("PIN sudah dibuat sebelumnya"))
	}

	pin := strings.TrimSpace(req.Msg.Pin)
	if !isValidPinFormat(pin) {
		return nil, invalid("PIN harus terdiri dari tepat 6 angka")
	}

	hashed, err := s.pinCfg.Hasher.Hash(ctx, pin)
	if errors.Is(err, password.ErrBusy) {
		return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal memproses PIN"))
	}

	if _, err := s.pinCfg.Store.SetEmployeePin(ctx, db.SetEmployeePinParams{
		ID:      caller.ID,
		StoreID: caller.StoreID,
		PinHash: pgtype.Text{String: hashed, Valid: true},
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal menyimpan PIN"))
	}

	if s.pinCfg.PinSessions != nil {
		if tokHash := auth.SessionTokenHashFromContext(ctx); tokHash != "" {
			_ = s.pinCfg.PinSessions.MarkSessionPinVerified(ctx, tokHash)
		}
	}
	log.Printf("security event=employee_pin_created employee_id=%s store_id=%d", caller.ID, caller.StoreID)
	return connect.NewResponse(&posv1.CreatePinResponse{Ok: true}), nil
}

// VerifyPin memverifikasi PIN 6 angka untuk membuka sesi yang masih pin_pending.
// Salah 5 kali -> terkunci 15 menit (Redis, per user).
func (s *Service) VerifyPin(
	ctx context.Context,
	req *connect.Request[posv1.VerifyPinRequest],
) (*connect.Response[posv1.VerifyPinResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok || caller.StoreID <= 0 {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	if s.pinCfg.Hasher == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("layanan PIN belum tersedia"))
	}

	if s.pinCfg.PinLimiter != nil {
		locked, remaining, lErr := s.pinCfg.PinLimiter.CheckPinLock(ctx, caller.ID)
		if lErr == nil && locked {
			mins := int(math.Ceil(remaining.Minutes()))
			if mins < 1 {
				mins = 1
			}
			return nil, connect.NewError(
				connect.CodeResourceExhausted,
				fmt.Errorf("terlalu banyak percobaan PIN salah, coba lagi dalam %d menit", mins),
			)
		}
	}

	pin := strings.TrimSpace(req.Msg.Pin)
	if !isValidPinFormat(pin) {
		return nil, invalid("PIN harus terdiri dari tepat 6 angka")
	}

	if !caller.PinHash.Valid || caller.PinHash.String == "" {
		if s.pinCfg.PinSessions != nil {
			if tokHash := auth.SessionTokenHashFromContext(ctx); tokHash != "" {
				_ = s.pinCfg.PinSessions.MarkSessionPinVerified(ctx, tokHash)
			}
		}
		return connect.NewResponse(&posv1.VerifyPinResponse{Verified: true}), nil
	}

	matched, err := s.pinCfg.Hasher.Verify(ctx, pin, caller.PinHash.String)
	if errors.Is(err, password.ErrBusy) {
		return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
	}
	if err != nil || !matched {
		if s.pinCfg.PinLimiter != nil {
			attempts, locked, _ := s.pinCfg.PinLimiter.RecordPinFailure(ctx, caller.ID)
			log.Printf("security event=employee_pin_failed employee_id=%s store_id=%d attempts=%d locked=%v",
				caller.ID, caller.StoreID, attempts, locked)
			if locked {
				return nil, connect.NewError(
					connect.CodeResourceExhausted,
					errors.New("terlalu banyak percobaan PIN salah, akun terkunci selama 15 menit"),
				)
			}
			remaining := auth.PinMaxAttempts - int(attempts)
			if remaining > 0 {
				return nil, connect.NewError(
					connect.CodeInvalidArgument,
					fmt.Errorf("PIN salah, sisa percobaan %d kali", remaining),
				)
			}
		}
		return nil, invalid("PIN salah")
	}

	if s.pinCfg.PinLimiter != nil {
		_ = s.pinCfg.PinLimiter.ResetPinFailures(ctx, caller.ID)
	}
	if s.pinCfg.PinSessions != nil {
		if tokHash := auth.SessionTokenHashFromContext(ctx); tokHash != "" {
			if err := s.pinCfg.PinSessions.MarkSessionPinVerified(ctx, tokHash); err != nil {
				return nil, connect.NewError(connect.CodeInternal, errors.New("gagal memperbarui status verifikasi PIN"))
			}
		}
	}
	log.Printf("security event=employee_pin_verified employee_id=%s store_id=%d", caller.ID, caller.StoreID)
	return connect.NewResponse(&posv1.VerifyPinResponse{Verified: true}), nil
}

// ResetEmployeePin mereset PIN karyawan di toko sendiri (khusus owner).
// Mencabut seluruh sesi target dan mencatat audit log.
func (s *Service) ResetEmployeePin(
	ctx context.Context,
	req *connect.Request[posv1.ResetEmployeePinRequest],
) (*connect.Response[posv1.ResetEmployeePinResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	if s.pinCfg.Store == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("layanan PIN belum tersedia"))
	}

	targetID, err := uuid.Parse(strings.TrimSpace(req.Msg.EmployeeId))
	if err != nil {
		return nil, invalid("id karyawan bukan UUID valid")
	}
	if targetID == caller.ID {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("gunakan menu Lupa PIN dengan login ulang untuk mereset PIN sendiri"))
	}

	target, err := s.pinCfg.Store.ResetEmployeePin(ctx, db.ResetEmployeePinParams{
		ID:         targetID,
		StoreID:    storeID,
		PinResetBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal mereset PIN karyawan"))
	}

	if s.pinCfg.PinLimiter != nil {
		_ = s.pinCfg.PinLimiter.ResetPinFailures(ctx, target.ID)
	}
	if s.sessions != nil {
		if err := s.sessions.DeleteSessionsByEmployee(ctx, target.ID); err != nil {
			return nil, connect.NewError(connect.CodeInternal, errors.New("PIN direset tetapi gagal mencabut sesi karyawan"))
		}
	}

	afterData, _ := json.Marshal(map[string]any{
		"target_employee_id": target.ID.String(),
		"target_email":       target.Email,
		"reset_by":           caller.ID.String(),
	})
	_, _ = s.pinCfg.Store.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    storeID,
		ActorID:    caller.ID,
		ActorRole:  caller.Role,
		Action:     "employee_pin_reset",
		EntityType: "employee",
		EntityID:   target.ID,
		AfterData:  afterData,
	})
	log.Printf("security event=employee_pin_reset actor_id=%s target_id=%s store_id=%d", caller.ID, target.ID, storeID)
	return connect.NewResponse(&posv1.ResetEmployeePinResponse{Ok: true}), nil
}

// ResetOwnPin memungkinkan owner yang lupa PIN sendiri untuk membuat PIN baru
// setelah verifikasi ulang dengan password saat ini atau ID token Google segar.
func (s *Service) ResetOwnPin(
	ctx context.Context,
	req *connect.Request[posv1.ResetOwnPinRequest],
) (*connect.Response[posv1.ResetOwnPinResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	caller, ok := auth.FromContext(ctx)
	if !ok || caller.StoreID <= 0 {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	if s.pinCfg.Store == nil || s.pinCfg.Hasher == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("layanan PIN belum tersedia"))
	}

	newPin := strings.TrimSpace(req.Msg.NewPin)
	if !isValidPinFormat(newPin) {
		return nil, invalid("PIN baru harus terdiri dari tepat 6 angka")
	}

	reauthed := false
	if pw := req.Msg.CurrentPassword; pw != "" {
		if caller.PasswordHash.Valid && caller.PasswordHash.String != "" {
			matched, err := s.pinCfg.Hasher.Verify(ctx, pw, caller.PasswordHash.String)
			if errors.Is(err, password.ErrBusy) {
				return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
			}
			if err == nil && matched {
				reauthed = true
			}
		}
	} else if cred := strings.TrimSpace(req.Msg.GoogleCredential); cred != "" && s.pinCfg.Verifier != nil {
		profile, err := s.pinCfg.Verifier.Verify(ctx, cred)
		if err == nil && strings.EqualFold(profile.Email, caller.Email) {
			reauthed = true
		}
	}

	if !reauthed {
		return nil, connect.NewError(
			connect.CodeUnauthenticated,
			errors.New("verifikasi ulang dengan password atau akun Google Anda gagal"),
		)
	}

	hashed, err := s.pinCfg.Hasher.Hash(ctx, newPin)
	if errors.Is(err, password.ErrBusy) {
		return nil, connect.NewError(connect.CodeUnavailable, errors.New("layanan sedang sibuk, coba lagi sebentar"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal memproses PIN baru"))
	}

	if _, err := s.pinCfg.Store.SetEmployeePin(ctx, db.SetEmployeePinParams{
		ID:      caller.ID,
		StoreID: caller.StoreID,
		PinHash: pgtype.Text{String: hashed, Valid: true},
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal menyimpan PIN baru"))
	}

	if s.pinCfg.PinLimiter != nil {
		_ = s.pinCfg.PinLimiter.ResetPinFailures(ctx, caller.ID)
	}
	if s.pinCfg.PinSessions != nil {
		if tokHash := auth.SessionTokenHashFromContext(ctx); tokHash != "" {
			_ = s.pinCfg.PinSessions.MarkSessionPinVerified(ctx, tokHash)
		}
	}

	afterData, _ := json.Marshal(map[string]any{
		"target_employee_id": caller.ID.String(),
		"self_reset":         true,
	})
	_, _ = s.pinCfg.Store.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    caller.StoreID,
		ActorID:    caller.ID,
		ActorRole:  caller.Role,
		Action:     "owner_pin_reset",
		EntityType: "employee",
		EntityID:   caller.ID,
		AfterData:  afterData,
	})
	log.Printf("security event=owner_pin_reset employee_id=%s store_id=%d", caller.ID, caller.StoreID)
	return connect.NewResponse(&posv1.ResetOwnPinResponse{Ok: true}), nil
}
