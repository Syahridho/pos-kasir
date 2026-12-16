package workschedule

import (
	"context"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func TestWorkScheduleIsolationBetweenStores(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	st := newFakeWorkStore()
	ownerA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Owner A", Email: "oa@toko.id", Role: "owner", Status: "active"}
	kasirA1 := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Kasir A1", Email: "ka1@toko.id", Role: "cashier", Status: "active"}
	ownerB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Owner B", Email: "ob@toko.id", Role: "owner", Status: "active"}
	kasirB1 := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Kasir B1", Email: "kb1@toko.id", Role: "cashier", Status: "active"}
	kasirB2 := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Kasir B2", Email: "kb2@toko.id", Role: "cashier", Status: "active"}

	for _, e := range []db.Employee{ownerA, kasirA1, ownerB, kasirB1, kasirB2} {
		st.employees[e.ID] = db.ListWorkEmployeesRow{ID: e.ID, Name: e.Name, Email: e.Email, Role: e.Role, Status: e.Status}
		st.empStoreByID[e.ID] = e.StoreID
	}

	svc := NewService(nil, st)
	svc.now = func() time.Time { return time.Date(2026, 12, 15, 9, 0, 0, 0, wibZone) }

	ctxOwnerA := auth.WithEmployee(context.Background(), ownerA)
	ctxKasirA1 := auth.WithEmployee(context.Background(), kasirA1)
	ctxOwnerB := auth.WithEmployee(context.Background(), ownerB)
	ctxKasirB1 := auth.WithEmployee(context.Background(), kasirB1)

	// Aktifkan semua fitur di Toko A dan Toko B.
	for _, ctx := range []context.Context{ctxOwnerA, ctxOwnerB} {
		if _, err := svc.UpdateWorkScheduleSettings(ctx, connect.NewRequest(&posv1.UpdateWorkScheduleSettingsRequest{
			Settings: &posv1.WorkScheduleSettings{
				ScheduleEnabled: true,
				HolidayEnabled:  true,
				SwapEnabled:     true,
				LeaveEnabled:    true,
			},
		})); err != nil {
			t.Fatal(err)
		}
	}

	// Buat template, jadwal, hari libur, cuti, dan tukar shift di Toko B.
	tplB1, err := svc.CreateWorkShiftTemplate(ctxOwnerB, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{
		Name: "Pagi B", StartTime: "07:00", EndTime: "15:00", Color: "#10b981",
	}))
	if err != nil {
		t.Fatal(err)
	}
	tplB2, err := svc.CreateWorkShiftTemplate(ctxOwnerB, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{
		Name: "Siang B", StartTime: "15:00", EndTime: "23:00", Color: "#3b82f6",
	}))
	if err != nil {
		t.Fatal(err)
	}

	if _, err := svc.UpsertWorkSchedules(ctxOwnerB, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: kasirB1.ID.String(), Date: "2026-12-16", Kind: "shift", TemplateId: tplB1.Msg.Template.Id},
			{EmployeeId: kasirB2.ID.String(), Date: "2026-12-16", Kind: "shift", TemplateId: tplB2.Msg.Template.Id},
		},
	})); err != nil {
		t.Fatal(err)
	}

	holB, err := svc.CreateWorkHoliday(ctxOwnerB, connect.NewRequest(&posv1.CreateWorkHolidayRequest{
		Date: "2026-12-25", Name: "Libur B",
	}))
	if err != nil {
		t.Fatal(err)
	}

	leaveB, err := svc.CreateLeaveRequest(ctxKasirB1, connect.NewRequest(&posv1.CreateLeaveRequestRequest{
		Type: "cuti", StartDate: "2026-12-20", EndDate: "2026-12-20", Reason: "Acara keluarga",
	}))
	if err != nil {
		t.Fatal(err)
	}

	swapB, err := svc.CreateShiftSwapRequest(ctxKasirB1, connect.NewRequest(&posv1.CreateShiftSwapRequestRequest{
		TargetId: kasirB2.ID.String(), Date: "2026-12-16", Reason: "Tukar B",
	}))
	if err != nil {
		t.Fatal(err)
	}

	// === Verifikasi isolasi Toko A terhadap semua data Toko B ===

	// 1. Template Toko A tidak melihat template Toko B, dan tidak bisa edit ID template B.
	tplsA, err := svc.ListWorkShiftTemplates(ctxOwnerA, connect.NewRequest(&posv1.ListWorkShiftTemplatesRequest{}))
	if err != nil || len(tplsA.Msg.Templates) != 0 {
		t.Fatalf("Toko A tidak boleh melihat template Toko B: %+v err=%v", tplsA, err)
	}
	_, err = svc.UpdateWorkShiftTemplate(ctxOwnerA, connect.NewRequest(&posv1.UpdateWorkShiftTemplateRequest{
		Id: tplB1.Msg.Template.Id, Name: "Hack", StartTime: "08:00", EndTime: "16:00", IsActive: true,
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("UpdateWorkShiftTemplate lintas toko harus NotFound, dapat %v", err)
	}

	// 2. Jadwal Toko A tidak memuat karyawan/jadwal/libur Toko B.
	schedA, err := svc.ListWorkSchedules(ctxOwnerA, connect.NewRequest(&posv1.ListWorkSchedulesRequest{
		FromDate: "2026-12-15", ToDate: "2026-12-31",
	}))
	if err != nil {
		t.Fatal(err)
	}
	if len(schedA.Msg.Employees) != 1 || schedA.Msg.Employees[0].Id != kasirA1.ID.String() {
		t.Fatalf("employees Toko A bocor: %+v", schedA.Msg.Employees)
	}
	if len(schedA.Msg.Schedules) != 0 || len(schedA.Msg.Holidays) != 0 {
		t.Fatalf("jadwal/libur Toko B bocor ke Toko A: sched=%d hol=%d", len(schedA.Msg.Schedules), len(schedA.Msg.Holidays))
	}

	// Upsert jadwal Toko A memakai karyawan Toko B atau template Toko B -> NotFound.
	_, err = svc.UpsertWorkSchedules(ctxOwnerA, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: kasirB1.ID.String(), Date: "2026-12-16", Kind: "off"},
		},
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("UpsertWorkSchedules untuk karyawan Toko B harus NotFound, dapat %v", err)
	}
	_, err = svc.UpsertWorkSchedules(ctxOwnerA, connect.NewRequest(&posv1.UpsertWorkSchedulesRequest{
		Items: []*posv1.WorkScheduleMutation{
			{EmployeeId: kasirA1.ID.String(), Date: "2026-12-16", Kind: "shift", TemplateId: tplB1.Msg.Template.Id},
		},
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("UpsertWorkSchedules memakai template Toko B harus NotFound, dapat %v", err)
	}

	// 3. Hari libur: list kosong di A; update & delete ID libur B -> NotFound.
	holsA, err := svc.ListWorkHolidays(ctxOwnerA, connect.NewRequest(&posv1.ListWorkHolidaysRequest{}))
	if err != nil || len(holsA.Msg.Holidays) != 0 {
		t.Fatalf("ListWorkHolidays A bocor: %+v err=%v", holsA, err)
	}
	_, err = svc.UpdateWorkHoliday(ctxOwnerA, connect.NewRequest(&posv1.UpdateWorkHolidayRequest{
		Id: holB.Msg.Holiday.Id, Date: "2026-12-25", Name: "Hack",
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("UpdateWorkHoliday lintas toko harus NotFound, dapat %v", err)
	}
	_, err = svc.DeleteWorkHoliday(ctxOwnerA, connect.NewRequest(&posv1.DeleteWorkHolidayRequest{
		Id: holB.Msg.Holiday.Id,
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("DeleteWorkHoliday lintas toko harus NotFound, dapat %v", err)
	}

	// 4. Cuti: list kosong di A; approve/reject/cancel ID cuti B -> NotFound.
	leavesA, err := svc.ListLeaveRequests(ctxOwnerA, connect.NewRequest(&posv1.ListLeaveRequestsRequest{}))
	if err != nil || len(leavesA.Msg.Items) != 0 {
		t.Fatalf("ListLeaveRequests A bocor: %+v err=%v", leavesA, err)
	}
	_, err = svc.ApproveLeaveRequest(ctxOwnerA, connect.NewRequest(&posv1.ReviewLeaveRequestRequest{Id: leaveB.Msg.Item.Id}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("ApproveLeaveRequest lintas toko harus NotFound, dapat %v", err)
	}
	_, err = svc.RejectLeaveRequest(ctxOwnerA, connect.NewRequest(&posv1.ReviewLeaveRequestRequest{Id: leaveB.Msg.Item.Id}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("RejectLeaveRequest lintas toko harus NotFound, dapat %v", err)
	}

	// 5. Tukar shift: list kosong di A; create swap dengan target kasir B -> NotFound; reject swap B -> NotFound.
	swapsA, err := svc.ListShiftSwapRequests(ctxOwnerA, connect.NewRequest(&posv1.ListShiftSwapRequestsRequest{}))
	if err != nil || len(swapsA.Msg.Items) != 0 {
		t.Fatalf("ListShiftSwapRequests A bocor: %+v err=%v", swapsA, err)
	}
	_, err = svc.CreateShiftSwapRequest(ctxKasirA1, connect.NewRequest(&posv1.CreateShiftSwapRequestRequest{
		TargetId: kasirB1.ID.String(), Date: "2026-12-16", Reason: "Lintas toko",
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("CreateShiftSwapRequest ke kasir Toko B harus NotFound, dapat %v", err)
	}
	_, err = svc.RejectShiftSwapRequest(ctxOwnerA, connect.NewRequest(&posv1.ShiftSwapActionRequest{Id: swapB.Msg.Item.Id}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("RejectShiftSwapRequest lintas toko harus NotFound, dapat %v", err)
	}

	// 6. Audit kerja tercatat dengan store_id pemanggil (bukan 1).
	for _, a := range st.audits {
		if a.StoreID != storeA && a.StoreID != storeB {
			t.Fatalf("work_audit_logs tercatat dengan store_id salah: %+v", a)
		}
	}
}
