package workschedule

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

var wibZone = time.FixedZone("WIB", 7*3600)

const (
	FeatureSchedule = "schedule"
	FeatureHoliday  = "holiday"
	FeatureSwap     = "swap"
	FeatureLeave    = "leave"
)

// Store mendefinisikan query yang dibutuhkan WorkScheduleService; *db.Queries memenuhinya.
type Store interface {
	GetWorkScheduleSettings(ctx context.Context, storeID int32) (db.WorkScheduleSetting, error)
	UpsertWorkScheduleSettings(ctx context.Context, arg db.UpsertWorkScheduleSettingsParams) (db.WorkScheduleSetting, error)

	ListWorkShiftTemplates(ctx context.Context, arg db.ListWorkShiftTemplatesParams) ([]db.WorkShiftTemplate, error)
	GetWorkShiftTemplate(ctx context.Context, arg db.GetWorkShiftTemplateParams) (db.WorkShiftTemplate, error)
	InsertWorkShiftTemplate(ctx context.Context, arg db.InsertWorkShiftTemplateParams) (db.WorkShiftTemplate, error)
	UpdateWorkShiftTemplate(ctx context.Context, arg db.UpdateWorkShiftTemplateParams) (db.WorkShiftTemplate, error)

	ListWorkEmployees(ctx context.Context, storeID int32) ([]db.ListWorkEmployeesRow, error)
	GetEmployeeRoleByID(ctx context.Context, arg db.GetEmployeeRoleByIDParams) (db.GetEmployeeRoleByIDRow, error)
	ListWorkSchedules(ctx context.Context, arg db.ListWorkSchedulesParams) ([]db.ListWorkSchedulesRow, error)
	GetWorkScheduleByEmployeeDate(ctx context.Context, arg db.GetWorkScheduleByEmployeeDateParams) (db.WorkSchedule, error)
	GetWorkScheduleByIDForUpdate(ctx context.Context, arg db.GetWorkScheduleByIDForUpdateParams) (db.WorkSchedule, error)
	UpsertWorkSchedule(ctx context.Context, arg db.UpsertWorkScheduleParams) (db.WorkSchedule, error)
	DeleteWorkScheduleByEmployeeDate(ctx context.Context, arg db.DeleteWorkScheduleByEmployeeDateParams) error
	UpdateWorkScheduleTemplate(ctx context.Context, arg db.UpdateWorkScheduleTemplateParams) (db.WorkSchedule, error)

	ListWorkHolidays(ctx context.Context, storeID int32) ([]db.WorkHoliday, error)
	InsertWorkHoliday(ctx context.Context, arg db.InsertWorkHolidayParams) (db.WorkHoliday, error)
	UpdateWorkHoliday(ctx context.Context, arg db.UpdateWorkHolidayParams) (db.WorkHoliday, error)
	DeleteWorkHoliday(ctx context.Context, arg db.DeleteWorkHolidayParams) (int64, error)

	ListOverlappingLeaveRequests(ctx context.Context, arg db.ListOverlappingLeaveRequestsParams) ([]db.ListOverlappingLeaveRequestsRow, error)
	InsertLeaveRequest(ctx context.Context, arg db.InsertLeaveRequestParams) (db.LeaveRequest, error)
	GetLeaveRequestByIDForUpdate(ctx context.Context, arg db.GetLeaveRequestByIDForUpdateParams) (db.GetLeaveRequestByIDForUpdateRow, error)
	UpdateLeaveRequestStatus(ctx context.Context, arg db.UpdateLeaveRequestStatusParams) (db.LeaveRequest, error)
	ListLeaveRequests(ctx context.Context, arg db.ListLeaveRequestsParams) ([]db.ListLeaveRequestsRow, error)
	ListApprovedLeavesInYear(ctx context.Context, arg db.ListApprovedLeavesInYearParams) ([]db.ListApprovedLeavesInYearRow, error)

	InsertShiftSwapRequest(ctx context.Context, arg db.InsertShiftSwapRequestParams) (db.ShiftSwapRequest, error)
	GetShiftSwapRequestByIDForUpdate(ctx context.Context, arg db.GetShiftSwapRequestByIDForUpdateParams) (db.ShiftSwapRequest, error)
	UpdateShiftSwapRequestStatus(ctx context.Context, arg db.UpdateShiftSwapRequestStatusParams) (db.ShiftSwapRequest, error)
	ListShiftSwapRequests(ctx context.Context, arg db.ListShiftSwapRequestsParams) ([]db.ListShiftSwapRequestsRow, error)

	InsertWorkAuditLog(ctx context.Context, arg db.InsertWorkAuditLogParams) (uuid.UUID, error)
}

type Service struct {
	pool *pgxpool.Pool
	q    Store
	now  func() time.Time
}

func NewService(pool *pgxpool.Pool, q Store) *Service {
	return &Service{
		pool: pool,
		q:    q,
		now:  time.Now,
	}
}

func (s *Service) runTx(ctx context.Context, fn func(Store) error) error {
	if s.pool == nil {
		return fn(s.q)
	}
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	if err := fn(db.New(tx)); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	return nil
}

// requireFeature memeriksa apakah modul jadwal kerja dan sub-fitur terkait aktif pada toko.
func requireFeature(ctx context.Context, q Store, storeID int32, feature string) error {
	st, err := q.GetWorkScheduleSettings(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewError(connect.CodePermissionDenied, errors.New("feature_disabled: fitur jadwal kerja belum diaktifkan"))
	}
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if !st.ScheduleEnabled {
		return connect.NewError(connect.CodePermissionDenied, errors.New("feature_disabled: fitur jadwal kerja sedang dinonaktifkan"))
	}
	switch feature {
	case FeatureHoliday:
		if !st.HolidayEnabled {
			return connect.NewError(connect.CodePermissionDenied, errors.New("feature_disabled: fitur hari libur sedang dinonaktifkan"))
		}
	case FeatureSwap:
		if !st.SwapEnabled {
			return connect.NewError(connect.CodePermissionDenied, errors.New("feature_disabled: fitur tukar shift sedang dinonaktifkan"))
		}
	case FeatureLeave:
		if !st.LeaveEnabled {
			return connect.NewError(connect.CodePermissionDenied, errors.New("feature_disabled: fitur pengajuan cuti/izin/sakit sedang dinonaktifkan"))
		}
	}
	return nil
}

func requireCaller(ctx context.Context) (db.Employee, error) {
	emp, ok := auth.FromContext(ctx)
	if !ok {
		return db.Employee{}, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return db.Employee{}, err
	}
	emp.StoreID = storeID
	return emp, nil
}

func ensureAssignableCashier(ctx context.Context, q Store, storeID int32, empID uuid.UUID) error {
	emp, err := q.GetEmployeeRoleByID(ctx, db.GetEmployeeRoleByIDParams{
		ID:      empID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewError(connect.CodeNotFound, errors.New("karyawan tidak ditemukan"))
	}
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	if emp.Role == "owner" {
		return connect.NewError(connect.CodeInvalidArgument, errors.New("akun Owner tidak termasuk dalam jadwal kerja karyawan"))
	}
	return nil
}

func writeAudit(ctx context.Context, q Store, storeID int32, actorID uuid.UUID, action, entity string, entityID uuid.UUID, beforeVal, afterVal any) {
	var beforeJSON, afterJSON []byte
	if beforeVal != nil {
		beforeJSON, _ = json.Marshal(beforeVal)
	}
	if afterVal != nil {
		afterJSON, _ = json.Marshal(afterVal)
	}
	_, _ = q.InsertWorkAuditLog(ctx, db.InsertWorkAuditLogParams{
		StoreID:    storeID,
		ActorID:    actorID,
		Action:     action,
		Entity:     entity,
		EntityID:   entityID,
		BeforeJson: beforeJSON,
		AfterJson:  afterJSON,
	})
}

func (s *Service) todayWIB() time.Time {
	now := s.now().In(wibZone)
	return time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, wibZone)
}

func parseDateWIB(raw string) (time.Time, error) {
	t, err := time.ParseInLocation("2006-01-02", strings.TrimSpace(raw), wibZone)
	if err != nil {
		return time.Time{}, err
	}
	return t, nil
}

func pgDate(t time.Time) pgtype.Date {
	return pgtype.Date{Time: time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC), Valid: true}
}

func formatPgDate(d pgtype.Date) string {
	if !d.Valid {
		return ""
	}
	return d.Time.Format("2006-01-02")
}

func parseTimeHM(raw string) (pgtype.Time, error) {
	t, err := time.Parse("15:04", strings.TrimSpace(raw))
	if err != nil {
		return pgtype.Time{}, fmt.Errorf("format jam harus HH:MM")
	}
	us := int64(t.Hour())*3600_000_000 + int64(t.Minute())*60_000_000
	return pgtype.Time{Microseconds: us, Valid: true}, nil
}

func formatPgTime(t pgtype.Time) string {
	if !t.Valid {
		return ""
	}
	totalMin := t.Microseconds / 60_000_000
	h := totalMin / 60
	m := totalMin % 60
	return fmt.Sprintf("%02d:%02d", h, m)
}

func displayName(name, email string) string {
	if n := strings.TrimSpace(name); n != "" {
		return n
	}
	return email
}
