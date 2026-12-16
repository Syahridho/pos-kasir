package workschedule

import (
	"context"
	"strings"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeWorkStore struct {
	settings      map[int32]db.WorkScheduleSetting
	templates     map[uuid.UUID]db.WorkShiftTemplate
	employees     map[uuid.UUID]db.ListWorkEmployeesRow
	empStoreByID  map[uuid.UUID]int32
	schedules     map[uuid.UUID]db.WorkSchedule
	holidays      map[uuid.UUID]db.WorkHoliday
	leaves        map[uuid.UUID]db.LeaveRequest
	swaps         map[uuid.UUID]db.ShiftSwapRequest
	audits        []db.InsertWorkAuditLogParams
}

func newFakeWorkStore() *fakeWorkStore {
	return &fakeWorkStore{
		settings:     map[int32]db.WorkScheduleSetting{},
		templates:    map[uuid.UUID]db.WorkShiftTemplate{},
		employees:    map[uuid.UUID]db.ListWorkEmployeesRow{},
		empStoreByID: map[uuid.UUID]int32{},
		schedules:    map[uuid.UUID]db.WorkSchedule{},
		holidays:     map[uuid.UUID]db.WorkHoliday{},
		leaves:       map[uuid.UUID]db.LeaveRequest{},
		swaps:        map[uuid.UUID]db.ShiftSwapRequest{},
	}
}

func (f *fakeWorkStore) empStore(id uuid.UUID) int32 {
	if s, ok := f.empStoreByID[id]; ok {
		return s
	}
	return 1
}

func (f *fakeWorkStore) GetWorkScheduleSettings(_ context.Context, storeID int32) (db.WorkScheduleSetting, error) {
	st, ok := f.settings[storeID]
	if !ok {
		return db.WorkScheduleSetting{StoreID: storeID}, nil
	}
	return st, nil
}
func (f *fakeWorkStore) UpsertWorkScheduleSettings(_ context.Context, arg db.UpsertWorkScheduleSettingsParams) (db.WorkScheduleSetting, error) {
	st := db.WorkScheduleSetting{
		StoreID:         arg.StoreID,
		ScheduleEnabled: arg.ScheduleEnabled,
		HolidayEnabled:  arg.HolidayEnabled,
		SwapEnabled:     arg.SwapEnabled,
		LeaveEnabled:    arg.LeaveEnabled,
	}
	f.settings[arg.StoreID] = st
	return st, nil
}
func (f *fakeWorkStore) ListWorkShiftTemplates(_ context.Context, arg db.ListWorkShiftTemplatesParams) ([]db.WorkShiftTemplate, error) {
	var out []db.WorkShiftTemplate
	for _, t := range f.templates {
		if t.StoreID != arg.StoreID {
			continue
		}
		if arg.OnlyActive && !t.IsActive {
			continue
		}
		out = append(out, t)
	}
	return out, nil
}
func (f *fakeWorkStore) GetWorkShiftTemplate(_ context.Context, arg db.GetWorkShiftTemplateParams) (db.WorkShiftTemplate, error) {
	t, ok := f.templates[arg.ID]
	if !ok || t.StoreID != arg.StoreID {
		return db.WorkShiftTemplate{}, pgx.ErrNoRows
	}
	return t, nil
}
func (f *fakeWorkStore) InsertWorkShiftTemplate(_ context.Context, arg db.InsertWorkShiftTemplateParams) (db.WorkShiftTemplate, error) {
	id := uuid.New()
	t := db.WorkShiftTemplate{ID: id, StoreID: arg.StoreID, Name: arg.Name, StartTime: arg.StartTime, EndTime: arg.EndTime, Color: arg.Color, IsActive: true}
	f.templates[id] = t
	return t, nil
}
func (f *fakeWorkStore) UpdateWorkShiftTemplate(_ context.Context, arg db.UpdateWorkShiftTemplateParams) (db.WorkShiftTemplate, error) {
	t, ok := f.templates[arg.ID]
	if !ok || t.StoreID != arg.StoreID {
		return db.WorkShiftTemplate{}, pgx.ErrNoRows
	}
	t.Name, t.StartTime, t.EndTime, t.Color, t.IsActive = arg.Name, arg.StartTime, arg.EndTime, arg.Color, arg.IsActive
	f.templates[arg.ID] = t
	return t, nil
}
func (f *fakeWorkStore) ListWorkEmployees(_ context.Context, storeID int32) ([]db.ListWorkEmployeesRow, error) {
	var out []db.ListWorkEmployeesRow
	for _, e := range f.employees {
		if f.empStore(e.ID) != storeID || e.Role == "owner" {
			continue
		}
		out = append(out, e)
	}
	return out, nil
}
func (f *fakeWorkStore) GetEmployeeRoleByID(_ context.Context, arg db.GetEmployeeRoleByIDParams) (db.GetEmployeeRoleByIDRow, error) {
	e, ok := f.employees[arg.ID]
	if !ok || f.empStore(e.ID) != arg.StoreID {
		return db.GetEmployeeRoleByIDRow{}, pgx.ErrNoRows
	}
	return db.GetEmployeeRoleByIDRow{ID: e.ID, Role: e.Role, Status: e.Status}, nil
}
func (f *fakeWorkStore) ListWorkSchedules(_ context.Context, arg db.ListWorkSchedulesParams) ([]db.ListWorkSchedulesRow, error) {
	var out []db.ListWorkSchedulesRow
	for _, s := range f.schedules {
		if s.StoreID != arg.StoreID {
			continue
		}
		if s.Date.Time.Before(arg.FromDate.Time) || s.Date.Time.After(arg.ToDate.Time) {
			continue
		}
		emp := f.employees[s.EmployeeID]
		var tName, tColor, tStart, tEnd, lType string
		if s.TemplateID.Valid {
			if tpl, ok := f.templates[uuid.UUID(s.TemplateID.Bytes)]; ok {
				tName, tColor, tStart, tEnd = tpl.Name, tpl.Color, formatPgTime(tpl.StartTime), formatPgTime(tpl.EndTime)
			}
		}
		if s.LeaveRequestID.Valid {
			if lr, ok := f.leaves[uuid.UUID(s.LeaveRequestID.Bytes)]; ok {
				lType = lr.Type
			}
		}
		out = append(out, db.ListWorkSchedulesRow{
			ID: s.ID, StoreID: s.StoreID, EmployeeID: s.EmployeeID, Date: s.Date,
			TemplateID: s.TemplateID, Kind: s.Kind, LeaveRequestID: s.LeaveRequestID,
			CreatedBy: s.CreatedBy, UpdatedAt: s.UpdatedAt,
			EmployeeName: displayName(emp.Name, emp.Email), EmployeeStatus: emp.Status,
			TemplateName: tName, TemplateColor: tColor, TemplateStartTime: tStart, TemplateEndTime: tEnd,
			LeaveType: lType,
		})
	}
	return out, nil
}
func (f *fakeWorkStore) GetWorkScheduleByEmployeeDate(_ context.Context, arg db.GetWorkScheduleByEmployeeDateParams) (db.WorkSchedule, error) {
	for _, s := range f.schedules {
		if s.StoreID == arg.StoreID && s.EmployeeID == arg.EmployeeID && formatPgDate(s.Date) == formatPgDate(arg.Date) {
			return s, nil
		}
	}
	return db.WorkSchedule{}, pgx.ErrNoRows
}
func (f *fakeWorkStore) GetWorkScheduleByIDForUpdate(_ context.Context, arg db.GetWorkScheduleByIDForUpdateParams) (db.WorkSchedule, error) {
	s, ok := f.schedules[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.WorkSchedule{}, pgx.ErrNoRows
	}
	return s, nil
}
func (f *fakeWorkStore) UpsertWorkSchedule(_ context.Context, arg db.UpsertWorkScheduleParams) (db.WorkSchedule, error) {
	for id, s := range f.schedules {
		if s.EmployeeID == arg.EmployeeID && formatPgDate(s.Date) == formatPgDate(arg.Date) {
			s.StoreID, s.TemplateID, s.Kind, s.LeaveRequestID, s.CreatedBy = arg.StoreID, arg.TemplateID, arg.Kind, arg.LeaveRequestID, arg.CreatedBy
			f.schedules[id] = s
			return s, nil
		}
	}
	id := uuid.New()
	s := db.WorkSchedule{
		ID: id, StoreID: arg.StoreID, EmployeeID: arg.EmployeeID, Date: arg.Date,
		TemplateID: arg.TemplateID, Kind: arg.Kind, LeaveRequestID: arg.LeaveRequestID, CreatedBy: arg.CreatedBy,
	}
	f.schedules[id] = s
	return s, nil
}
func (f *fakeWorkStore) DeleteWorkScheduleByEmployeeDate(_ context.Context, arg db.DeleteWorkScheduleByEmployeeDateParams) error {
	for id, s := range f.schedules {
		if s.StoreID == arg.StoreID && s.EmployeeID == arg.EmployeeID && formatPgDate(s.Date) == formatPgDate(arg.Date) {
			delete(f.schedules, id)
		}
	}
	return nil
}
func (f *fakeWorkStore) UpdateWorkScheduleTemplate(_ context.Context, arg db.UpdateWorkScheduleTemplateParams) (db.WorkSchedule, error) {
	s, ok := f.schedules[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.WorkSchedule{}, pgx.ErrNoRows
	}
	s.TemplateID = arg.TemplateID
	s.Kind = "shift"
	f.schedules[arg.ID] = s
	return s, nil
}
func (f *fakeWorkStore) ListWorkHolidays(_ context.Context, storeID int32) ([]db.WorkHoliday, error) {
	var out []db.WorkHoliday
	for _, h := range f.holidays {
		if h.StoreID != storeID {
			continue
		}
		out = append(out, h)
	}
	return out, nil
}
func (f *fakeWorkStore) InsertWorkHoliday(_ context.Context, arg db.InsertWorkHolidayParams) (db.WorkHoliday, error) {
	id := uuid.New()
	h := db.WorkHoliday{ID: id, StoreID: arg.StoreID, Date: arg.Date, Name: arg.Name, Note: arg.Note, RepeatYearly: arg.RepeatYearly}
	f.holidays[id] = h
	return h, nil
}
func (f *fakeWorkStore) UpdateWorkHoliday(_ context.Context, arg db.UpdateWorkHolidayParams) (db.WorkHoliday, error) {
	h, ok := f.holidays[arg.ID]
	if !ok || h.StoreID != arg.StoreID {
		return db.WorkHoliday{}, pgx.ErrNoRows
	}
	h.Date, h.Name, h.Note, h.RepeatYearly = arg.Date, arg.Name, arg.Note, arg.RepeatYearly
	f.holidays[arg.ID] = h
	return h, nil
}
func (f *fakeWorkStore) DeleteWorkHoliday(_ context.Context, arg db.DeleteWorkHolidayParams) (int64, error) {
	h, ok := f.holidays[arg.ID]
	if !ok || h.StoreID != arg.StoreID {
		return 0, nil
	}
	delete(f.holidays, arg.ID)
	return 1, nil
}
func (f *fakeWorkStore) ListOverlappingLeaveRequests(_ context.Context, arg db.ListOverlappingLeaveRequestsParams) ([]db.ListOverlappingLeaveRequestsRow, error) {
	var out []db.ListOverlappingLeaveRequestsRow
	for _, l := range f.leaves {
		if l.StoreID != arg.StoreID || l.EmployeeID != arg.EmployeeID || (l.Status != "menunggu" && l.Status != "disetujui") {
			continue
		}
		if !l.StartDate.Time.After(arg.EndDate.Time) && !l.EndDate.Time.Before(arg.StartDate.Time) {
			out = append(out, db.ListOverlappingLeaveRequestsRow{ID: l.ID, StartDate: l.StartDate, EndDate: l.EndDate, Type: l.Type, Status: l.Status})
		}
	}
	return out, nil
}
func (f *fakeWorkStore) InsertLeaveRequest(_ context.Context, arg db.InsertLeaveRequestParams) (db.LeaveRequest, error) {
	id := uuid.New()
	lr := db.LeaveRequest{
		ID: id, StoreID: arg.StoreID, EmployeeID: arg.EmployeeID, Type: arg.Type,
		StartDate: arg.StartDate, EndDate: arg.EndDate, Reason: arg.Reason,
		AttachmentUrl: arg.AttachmentUrl, Status: arg.Status, CreatedBy: arg.CreatedBy,
		ReviewedBy: arg.ReviewedBy, ReviewNote: arg.ReviewNote, ReviewedAt: arg.ReviewedAt,
		CreatedAt: pgtype.Timestamptz{Time: time.Now().UTC(), Valid: true},
	}
	f.leaves[id] = lr
	return lr, nil
}
func (f *fakeWorkStore) GetLeaveRequestByIDForUpdate(_ context.Context, arg db.GetLeaveRequestByIDForUpdateParams) (db.GetLeaveRequestByIDForUpdateRow, error) {
	l, ok := f.leaves[arg.ID]
	if !ok || l.StoreID != arg.StoreID {
		return db.GetLeaveRequestByIDForUpdateRow{}, pgx.ErrNoRows
	}
	emp := f.employees[l.EmployeeID]
	return db.GetLeaveRequestByIDForUpdateRow{
		ID: l.ID, StoreID: l.StoreID, EmployeeID: l.EmployeeID, Type: l.Type,
		StartDate: l.StartDate, EndDate: l.EndDate, Reason: l.Reason,
		AttachmentUrl: l.AttachmentUrl, Status: l.Status, CreatedBy: l.CreatedBy,
		ReviewedBy: l.ReviewedBy, ReviewNote: l.ReviewNote, ReviewedAt: l.ReviewedAt,
		CreatedAt: l.CreatedAt, EmployeeName: displayName(emp.Name, emp.Email),
	}, nil
}
func (f *fakeWorkStore) UpdateLeaveRequestStatus(_ context.Context, arg db.UpdateLeaveRequestStatusParams) (db.LeaveRequest, error) {
	l, ok := f.leaves[arg.ID]
	if !ok || l.StoreID != arg.StoreID {
		return db.LeaveRequest{}, pgx.ErrNoRows
	}
	l.Status, l.ReviewedBy, l.ReviewNote = arg.Status, arg.ReviewedBy, arg.ReviewNote
	l.ReviewedAt = pgtype.Timestamptz{Time: time.Now().UTC(), Valid: true}
	f.leaves[arg.ID] = l
	return l, nil
}
func (f *fakeWorkStore) ListLeaveRequests(_ context.Context, arg db.ListLeaveRequestsParams) ([]db.ListLeaveRequestsRow, error) {
	var out []db.ListLeaveRequestsRow
	for _, l := range f.leaves {
		if l.StoreID != arg.StoreID {
			continue
		}
		if arg.EmployeeID.Valid && uuid.UUID(arg.EmployeeID.Bytes) != l.EmployeeID {
			continue
		}
		if arg.StatusFilter.Valid && arg.StatusFilter.String != l.Status {
			continue
		}
		emp := f.employees[l.EmployeeID]
		out = append(out, db.ListLeaveRequestsRow{
			ID: l.ID, StoreID: l.StoreID, EmployeeID: l.EmployeeID, Type: l.Type,
			StartDate: l.StartDate, EndDate: l.EndDate, Reason: l.Reason,
			AttachmentUrl: l.AttachmentUrl, Status: l.Status, CreatedBy: l.CreatedBy,
			ReviewedBy: l.ReviewedBy, ReviewNote: l.ReviewNote, ReviewedAt: l.ReviewedAt,
			CreatedAt: l.CreatedAt, EmployeeName: displayName(emp.Name, emp.Email),
		})
	}
	return out, nil
}
func (f *fakeWorkStore) ListApprovedLeavesInYear(_ context.Context, arg db.ListApprovedLeavesInYearParams) ([]db.ListApprovedLeavesInYearRow, error) {
	var out []db.ListApprovedLeavesInYearRow
	for _, l := range f.leaves {
		if l.StoreID != arg.StoreID {
			continue
		}
		if l.Status != "disetujui" || l.StartDate.Time.After(arg.YearEnd.Time) || l.EndDate.Time.Before(arg.YearStart.Time) {
			continue
		}
		emp := f.employees[l.EmployeeID]
		out = append(out, db.ListApprovedLeavesInYearRow{
			EmployeeID: l.EmployeeID, EmployeeName: displayName(emp.Name, emp.Email),
			Type: l.Type, StartDate: l.StartDate, EndDate: l.EndDate,
		})
	}
	return out, nil
}
func (f *fakeWorkStore) InsertShiftSwapRequest(_ context.Context, arg db.InsertShiftSwapRequestParams) (db.ShiftSwapRequest, error) {
	id := uuid.New()
	sr := db.ShiftSwapRequest{
		ID: id, StoreID: arg.StoreID, RequesterID: arg.RequesterID, TargetID: arg.TargetID,
		Date: arg.Date, RequesterScheduleID: arg.RequesterScheduleID, TargetScheduleID: arg.TargetScheduleID,
		RequesterTemplateID: arg.RequesterTemplateID, TargetTemplateID: arg.TargetTemplateID,
		Reason: arg.Reason, Status: arg.Status, CreatedAt: pgtype.Timestamptz{Time: time.Now().UTC(), Valid: true},
	}
	f.swaps[id] = sr
	return sr, nil
}
func (f *fakeWorkStore) GetShiftSwapRequestByIDForUpdate(_ context.Context, arg db.GetShiftSwapRequestByIDForUpdateParams) (db.ShiftSwapRequest, error) {
	sr, ok := f.swaps[arg.ID]
	if !ok || sr.StoreID != arg.StoreID {
		return db.ShiftSwapRequest{}, pgx.ErrNoRows
	}
	return sr, nil
}
func (f *fakeWorkStore) UpdateShiftSwapRequestStatus(_ context.Context, arg db.UpdateShiftSwapRequestStatusParams) (db.ShiftSwapRequest, error) {
	sr, ok := f.swaps[arg.ID]
	if !ok || sr.StoreID != arg.StoreID {
		return db.ShiftSwapRequest{}, pgx.ErrNoRows
	}
	sr.Status, sr.ReviewedBy, sr.ReviewNote = arg.Status, arg.ReviewedBy, arg.ReviewNote
	f.swaps[arg.ID] = sr
	return sr, nil
}
func (f *fakeWorkStore) ListShiftSwapRequests(_ context.Context, arg db.ListShiftSwapRequestsParams) ([]db.ListShiftSwapRequestsRow, error) {
	var out []db.ListShiftSwapRequestsRow
	for _, sr := range f.swaps {
		if sr.StoreID != arg.StoreID {
			continue
		}
		if arg.InvolvesEmployeeID.Valid {
			id := uuid.UUID(arg.InvolvesEmployeeID.Bytes)
			if sr.RequesterID != id && sr.TargetID != id {
				continue
			}
		}
		out = append(out, db.ListShiftSwapRequestsRow{
			ID: sr.ID, StoreID: sr.StoreID, RequesterID: sr.RequesterID, TargetID: sr.TargetID,
			Date: sr.Date, RequesterScheduleID: sr.RequesterScheduleID, TargetScheduleID: sr.TargetScheduleID,
			RequesterTemplateID: sr.RequesterTemplateID, TargetTemplateID: sr.TargetTemplateID,
			Reason: sr.Reason, Status: sr.Status, ReviewedBy: sr.ReviewedBy, ReviewNote: sr.ReviewNote,
			CreatedAt: sr.CreatedAt,
		})
	}
	return out, nil
}
func (f *fakeWorkStore) InsertWorkAuditLog(_ context.Context, arg db.InsertWorkAuditLogParams) (uuid.UUID, error) {
	f.audits = append(f.audits, arg)
	return uuid.New(), nil
}

func TestFeatureToggleBlocksDisabledRequests(t *testing.T) {
	store := newFakeWorkStore()
	owner := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Owner", Email: "o@toko.id", Role: "owner", Status: "active"}
	svc := NewService(nil, store)
	ctx := auth.WithEmployee(context.Background(), owner)

	// Default semua mati -> ListWorkSchedules ditolak feature_disabled
	_, err := svc.ListWorkSchedules(ctx, connect.NewRequest(&posv1.ListWorkSchedulesRequest{FromDate: "2026-12-07", ToDate: "2026-12-13"}))
	if connect.CodeOf(err) != connect.CodePermissionDenied || !strings.Contains(err.Error(), "feature_disabled") {
		t.Fatalf("expected PermissionDenied feature_disabled, got %v", err)
	}

	// Aktifkan schedule saja, swap tetap mati
	_, err = svc.UpdateWorkScheduleSettings(ctx, connect.NewRequest(&posv1.UpdateWorkScheduleSettingsRequest{
		Settings: &posv1.WorkScheduleSettings{ScheduleEnabled: true},
	}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.ListWorkSchedules(ctx, connect.NewRequest(&posv1.ListWorkSchedulesRequest{FromDate: "2026-12-07", ToDate: "2026-12-13"})); err != nil {
		t.Fatalf("expected ListWorkSchedules to succeed when enabled: %v", err)
	}
	_, err = svc.ListShiftSwapRequests(ctx, connect.NewRequest(&posv1.ListShiftSwapRequestsRequest{}))
	if connect.CodeOf(err) != connect.CodePermissionDenied || !strings.Contains(err.Error(), "feature_disabled") {
		t.Fatalf("expected swap feature_disabled, got %v", err)
	}
}

func TestLeaveOverlapApprovalAndSchedulePrivacy(t *testing.T) {
	store := newFakeWorkStore()
	owner := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Owner", Email: "o@toko.id", Role: "owner", Status: "active"}
	empA := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Andi", Email: "a@toko.id", Role: "cashier", Status: "active"}
	empB := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Budi", Email: "b@toko.id", Role: "cashier", Status: "active"}
	store.employees[empA.ID] = db.ListWorkEmployeesRow{ID: empA.ID, Name: "Andi", Role: "cashier", Status: "active"}
	store.employees[empB.ID] = db.ListWorkEmployeesRow{ID: empB.ID, Name: "Budi", Role: "cashier", Status: "active"}
	store.settings[1] = db.WorkScheduleSetting{StoreID: 1, ScheduleEnabled: true, LeaveEnabled: true}

	svc := NewService(nil, store)
	svc.now = func() time.Time { return time.Date(2026, 12, 10, 10, 0, 0, 0, wibZone) }

	ctxA := auth.WithEmployee(context.Background(), empA)
	ctxB := auth.WithEmployee(context.Background(), empB)
	ctxO := auth.WithEmployee(context.Background(), owner)

	// Ajukan cuti 2 hari
	lr, err := svc.CreateLeaveRequest(ctxA, connect.NewRequest(&posv1.CreateLeaveRequestRequest{
		Type: "cuti", StartDate: "2026-12-12", EndDate: "2026-12-13", Reason: "Urusan keluarga",
	}))
	if err != nil {
		t.Fatal(err)
	}

	// Tumpang tindih ditolak
	_, err = svc.CreateLeaveRequest(ctxA, connect.NewRequest(&posv1.CreateLeaveRequestRequest{
		Type: "izin", StartDate: "2026-12-13", EndDate: "2026-12-14", Reason: "Bentrok",
	}))
	if connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Fatalf("expected FailedPrecondition for overlapping leave, got %v", err)
	}

	// Karyawan tidak bisa approve
	_, err = svc.ApproveLeaveRequest(ctxA, connect.NewRequest(&posv1.ReviewLeaveRequestRequest{Id: lr.Msg.Item.Id}))
	if connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("expected PermissionDenied for cashier approve, got %v", err)
	}

	// Owner approve -> otomatis isi work_schedules kind = 'leave'
	if _, err := svc.ApproveLeaveRequest(ctxO, connect.NewRequest(&posv1.ReviewLeaveRequestRequest{Id: lr.Msg.Item.Id})); err != nil {
		t.Fatal(err)
	}

	// Rekan (empB) melihat jadwal Andi kind=leave tetapi leave_type disembunyikan
	listB, err := svc.ListWorkSchedules(ctxB, connect.NewRequest(&posv1.ListWorkSchedulesRequest{FromDate: "2026-12-12", ToDate: "2026-12-13"}))
	if err != nil {
		t.Fatal(err)
	}
	if len(listB.Msg.Schedules) != 2 {
		t.Fatalf("expected 2 leave schedule entries, got %d", len(listB.Msg.Schedules))
	}
	for _, sc := range listB.Msg.Schedules {
		if sc.Kind != "leave" || sc.LeaveType != "" {
			t.Fatalf("expected kind=leave with hidden LeaveType for peer, got %+v", sc)
		}
	}

	// Rekap cuti untuk Owner
	sum, err := svc.GetLeaveSummary(ctxO, connect.NewRequest(&posv1.GetLeaveSummaryRequest{Year: 2026, Month: 12}))
	if err != nil {
		t.Fatal(err)
	}
	if len(sum.Msg.Rows) != 1 || sum.Msg.Rows[0].CutiDays != 2 {
		t.Fatalf("expected 2 cuti days in summary, got %+v", sum.Msg.Rows)
	}
}

func TestAtomicSwapAndConflictDetection(t *testing.T) {
	store := newFakeWorkStore()
	owner := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Owner", Email: "o@toko.id", Role: "owner", Status: "active"}
	empA := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Andi", Email: "a@toko.id", Role: "cashier", Status: "active"}
	empB := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Budi", Email: "b@toko.id", Role: "cashier", Status: "active"}
	store.employees[empA.ID] = db.ListWorkEmployeesRow{ID: empA.ID, Name: "Andi", Role: "cashier", Status: "active"}
	store.employees[empB.ID] = db.ListWorkEmployeesRow{ID: empB.ID, Name: "Budi", Role: "cashier", Status: "active"}
	store.settings[1] = db.WorkScheduleSetting{StoreID: 1, ScheduleEnabled: true, SwapEnabled: true}

	svc := NewService(nil, store)
	svc.now = func() time.Time { return time.Date(2026, 12, 10, 10, 0, 0, 0, wibZone) }
	ctxO := auth.WithEmployee(context.Background(), owner)
	ctxA := auth.WithEmployee(context.Background(), empA)
	ctxB := auth.WithEmployee(context.Background(), empB)

	tPagi, _ := svc.CreateWorkShiftTemplate(ctxO, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{Name: "Pagi", StartTime: "07:00", EndTime: "15:00", Color: "#3b82f6"}))
	tSiang, _ := svc.CreateWorkShiftTemplate(ctxO, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{Name: "Siang", StartTime: "15:00", EndTime: "23:00", Color: "#f59e0b"}))

	// Tetapkan jadwal tgl 2026-12-12: Andi = Pagi, Budi = Siang
	_, err := svc.UpsertWorkSchedules(ctxO, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: empA.ID.String(), Date: "2026-12-12", Kind: "shift", TemplateId: tPagi.Msg.Template.Id},
			{EmployeeId: empB.ID.String(), Date: "2026-12-12", Kind: "shift", TemplateId: tSiang.Msg.Template.Id},
		},
	}))
	if err != nil {
		t.Fatal(err)
	}

	// Andi ajukan tukar ke Budi
	sw, err := svc.CreateShiftSwapRequest(ctxA, connect.NewRequest(&posv1.CreateShiftSwapRequestRequest{
		TargetId: empB.ID.String(), Date: "2026-12-12", Reason: "Ada keperluan pagi",
	}))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.AcceptShiftSwapRequest(ctxB, connect.NewRequest(&posv1.ShiftSwapActionRequest{Id: sw.Msg.Item.Id})); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.ApproveShiftSwapRequest(ctxO, connect.NewRequest(&posv1.ShiftSwapActionRequest{Id: sw.Msg.Item.Id})); err != nil {
		t.Fatal(err)
	}

	// Pastikan jadwal sudah tertukar: Andi = Siang, Budi = Pagi
	sA, _ := store.GetWorkScheduleByEmployeeDate(ctxO, db.GetWorkScheduleByEmployeeDateParams{EmployeeID: empA.ID, Date: pgDate(time.Date(2026, 12, 12, 0, 0, 0, 0, wibZone)), StoreID: 1})
	sB, _ := store.GetWorkScheduleByEmployeeDate(ctxO, db.GetWorkScheduleByEmployeeDateParams{EmployeeID: empB.ID, Date: pgDate(time.Date(2026, 12, 12, 0, 0, 0, 0, wibZone)), StoreID: 1})
	if uuid.UUID(sA.TemplateID.Bytes).String() != tSiang.Msg.Template.Id || uuid.UUID(sB.TemplateID.Bytes).String() != tPagi.Msg.Template.Id {
		t.Fatalf("expected swapped templates, got A=%s B=%s", uuid.UUID(sA.TemplateID.Bytes), uuid.UUID(sB.TemplateID.Bytes))
	}

	// Buat swap baru lalu ubah jadwal sebelum Owner menyetujui -> harus ditolak konflik
	sw2, _ := svc.CreateShiftSwapRequest(ctxA, connect.NewRequest(&posv1.CreateShiftSwapRequestRequest{
		TargetId: empB.ID.String(), Date: "2026-12-12", Reason: "Tukar lagi",
	}))
	_, _ = svc.AcceptShiftSwapRequest(ctxB, connect.NewRequest(&posv1.ShiftSwapActionRequest{Id: sw2.Msg.Item.Id}))
	// Owner ubah jadwal Andi jadi Off sebelum approve
	_, _ = svc.UpsertWorkSchedules(ctxO, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{{EmployeeId: empA.ID.String(), Date: "2026-12-12", Kind: "off"}},
	}))
	_, err = svc.ApproveShiftSwapRequest(ctxO, connect.NewRequest(&posv1.ShiftSwapActionRequest{Id: sw2.Msg.Item.Id}))
	if connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Fatalf("expected FailedPrecondition conflict error, got %v", err)
	}
}

func TestPastScheduleAllowedAndOwnerRejected(t *testing.T) {
	store := newFakeWorkStore()
	owner := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Owner", Email: "o@toko.id", Role: "owner", Status: "active"}
	empA := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Andi", Email: "a@toko.id", Role: "cashier", Status: "active"}
	store.employees[owner.ID] = db.ListWorkEmployeesRow{ID: owner.ID, Name: "Owner", Role: "owner", Status: "active"}
	store.employees[empA.ID] = db.ListWorkEmployeesRow{ID: empA.ID, Name: "Andi", Role: "cashier", Status: "active"}
	store.settings[1] = db.WorkScheduleSetting{StoreID: 1, ScheduleEnabled: true, LeaveEnabled: true, SwapEnabled: true}

	svc := NewService(nil, store)
	svc.now = func() time.Time { return time.Date(2026, 12, 10, 10, 0, 0, 0, wibZone) }
	ctxO := auth.WithEmployee(context.Background(), owner)

	tPagi, _ := svc.CreateWorkShiftTemplate(ctxO, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{Name: "Pagi", StartTime: "07:00", EndTime: "15:00", Color: "#3b82f6"}))

	// Edit jadwal tanggal lampau diizinkan tanpa confirm_past & audit log tercatat diam-diam
	auditsBefore := len(store.audits)
	_, err := svc.UpsertWorkSchedules(ctxO, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: empA.ID.String(), Date: "2026-12-01", Kind: "shift", TemplateId: tPagi.Msg.Template.Id},
		},
	}))
	if err != nil {
		t.Fatalf("expected past schedule edit to succeed without confirm flag, got %v", err)
	}
	if len(store.audits) <= auditsBefore {
		t.Fatalf("expected audit log to be recorded on past schedule edit")
	}

	// Owner ditolak saat dijadwalkan di UpsertWorkSchedules
	_, err = svc.UpsertWorkSchedules(ctxO, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: owner.ID.String(), Date: "2026-12-12", Kind: "shift", TemplateId: tPagi.Msg.Template.Id},
		},
	}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("expected InvalidArgument when assigning schedule to Owner, got %v", err)
	}

	// Owner ditolak saat dicatat cuti
	_, err = svc.CreateLeaveRequest(ctxO, connect.NewRequest(&posv1.CreateLeaveRequestRequest{
		EmployeeId: owner.ID.String(), Type: "cuti", StartDate: "2026-12-12", EndDate: "2026-12-12", Reason: "Libur",
	}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("expected InvalidArgument when creating leave for Owner, got %v", err)
	}

	// ListWorkSchedules hanya mengembalikan karyawan (bukan Owner)
	listRes, err := svc.ListWorkSchedules(ctxO, connect.NewRequest(&posv1.ListWorkSchedulesRequest{FromDate: "2026-12-07", ToDate: "2026-12-13"}))
	if err != nil {
		t.Fatal(err)
	}
	for _, e := range listRes.Msg.Employees {
		if e.Id == owner.ID.String() {
			t.Fatalf("owner should not appear in ListWorkSchedules employees")
		}
	}
}
