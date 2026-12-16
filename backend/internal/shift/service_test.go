package shift

import (
	"context"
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

type fakeShiftStore struct {
	shifts        map[uuid.UUID]db.Shift
	cashierNames  map[uuid.UUID]string
	totalsByShift map[uuid.UUID]db.GetShiftFinancialTotalsRow
	movements     map[uuid.UUID][]db.CashMovement
	salesByShift  map[uuid.UUID][]db.ListShiftSalesRow
}

func newFakeShiftStore() *fakeShiftStore {
	return &fakeShiftStore{
		shifts:        map[uuid.UUID]db.Shift{},
		cashierNames:  map[uuid.UUID]string{},
		totalsByShift: map[uuid.UUID]db.GetShiftFinancialTotalsRow{},
		movements:     map[uuid.UUID][]db.CashMovement{},
		salesByShift:  map[uuid.UUID][]db.ListShiftSalesRow{},
	}
}

func (f *fakeShiftStore) GetOpenShiftByCashier(_ context.Context, arg db.GetOpenShiftByCashierParams) (db.GetOpenShiftByCashierRow, error) {
	for _, s := range f.shifts {
		if s.StoreID == arg.StoreID && s.CashierID == arg.CashierID && s.Status == "open" {
			return db.GetOpenShiftByCashierRow{
				ID: s.ID, StoreID: s.StoreID, CashierID: s.CashierID,
				OpenedAt: s.OpenedAt, ClosedAt: s.ClosedAt,
				OpeningCash: s.OpeningCash, ClosingCash: s.ClosingCash,
				ExpectedCash: s.ExpectedCash, Difference: s.Difference,
				Status: s.Status, NoteOpen: s.NoteOpen, NoteClose: s.NoteClose,
				CashierName: f.cashierNames[s.CashierID],
			}, nil
		}
	}
	return db.GetOpenShiftByCashierRow{}, pgx.ErrNoRows
}

func (f *fakeShiftStore) GetShiftByID(_ context.Context, arg db.GetShiftByIDParams) (db.GetShiftByIDRow, error) {
	s, ok := f.shifts[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.GetShiftByIDRow{}, pgx.ErrNoRows
	}
	return db.GetShiftByIDRow{
		ID: s.ID, StoreID: s.StoreID, CashierID: s.CashierID,
		OpenedAt: s.OpenedAt, ClosedAt: s.ClosedAt,
		OpeningCash: s.OpeningCash, ClosingCash: s.ClosingCash,
		ExpectedCash: s.ExpectedCash, Difference: s.Difference,
		Status: s.Status, NoteOpen: s.NoteOpen, NoteClose: s.NoteClose,
		CashierName: f.cashierNames[s.CashierID],
	}, nil
}

func (f *fakeShiftStore) GetShiftByIDForUpdate(ctx context.Context, arg db.GetShiftByIDForUpdateParams) (db.GetShiftByIDForUpdateRow, error) {
	r, err := f.GetShiftByID(ctx, db.GetShiftByIDParams{ID: arg.ID, StoreID: arg.StoreID})
	if err != nil {
		return db.GetShiftByIDForUpdateRow{}, err
	}
	return db.GetShiftByIDForUpdateRow(r), nil
}

func (f *fakeShiftStore) InsertShift(_ context.Context, arg db.InsertShiftParams) (db.Shift, error) {
	id := uuid.New()
	now := time.Now().UTC()
	sh := db.Shift{
		ID:          id,
		StoreID:     arg.StoreID,
		CashierID:   arg.CashierID,
		OpenedAt:    pgtype.Timestamptz{Time: now, Valid: true},
		OpeningCash: arg.OpeningCash,
		Status:      "open",
		NoteOpen:    arg.NoteOpen,
	}
	f.shifts[id] = sh
	return sh, nil
}

func (f *fakeShiftStore) CloseShift(_ context.Context, arg db.CloseShiftParams) (db.Shift, error) {
	sh, ok := f.shifts[arg.ID]
	if !ok || sh.StoreID != arg.StoreID || sh.Status != "open" {
		return db.Shift{}, pgx.ErrNoRows
	}
	sh.Status = "closed"
	sh.ClosedAt = pgtype.Timestamptz{Time: time.Now().UTC(), Valid: true}
	sh.ClosingCash = arg.ClosingCash
	sh.ExpectedCash = arg.ExpectedCash
	sh.Difference = arg.Difference
	sh.NoteClose = arg.NoteClose
	f.shifts[arg.ID] = sh
	return sh, nil
}

func (f *fakeShiftStore) InsertCashMovement(_ context.Context, arg db.InsertCashMovementParams) (db.CashMovement, error) {
	mv := db.CashMovement{
		ID:        uuid.New(),
		StoreID:   arg.StoreID,
		ShiftID:   arg.ShiftID,
		Type:      arg.Type,
		Amount:    arg.Amount,
		Reason:    arg.Reason,
		CreatedBy: arg.CreatedBy,
		CreatedAt: pgtype.Timestamptz{Time: time.Now().UTC(), Valid: true},
	}
	f.movements[arg.ShiftID] = append(f.movements[arg.ShiftID], mv)
	tot := f.totalsByShift[arg.ShiftID]
	if arg.Type == "in" {
		tot.CashInTotal += arg.Amount
	} else {
		tot.CashOutTotal += arg.Amount
	}
	f.totalsByShift[arg.ShiftID] = tot
	return mv, nil
}

func (f *fakeShiftStore) ListCashMovementsByShift(_ context.Context, arg db.ListCashMovementsByShiftParams) ([]db.ListCashMovementsByShiftRow, error) {
	var out []db.ListCashMovementsByShiftRow
	for _, m := range f.movements[arg.ShiftID] {
		if m.StoreID != arg.StoreID {
			continue
		}
		out = append(out, db.ListCashMovementsByShiftRow{
			ID: m.ID, StoreID: m.StoreID, ShiftID: m.ShiftID, Type: m.Type, Amount: m.Amount,
			Reason: m.Reason, CreatedBy: m.CreatedBy, CreatedAt: m.CreatedAt,
			CreatedByName: f.cashierNames[m.CreatedBy],
		})
	}
	return out, nil
}

func (f *fakeShiftStore) GetShiftFinancialTotals(_ context.Context, arg db.GetShiftFinancialTotalsParams) (db.GetShiftFinancialTotalsRow, error) {
	sh, ok := f.shifts[uuid.UUID(arg.ShiftID.Bytes)]
	if !ok || sh.StoreID != arg.StoreID {
		return db.GetShiftFinancialTotalsRow{}, nil
	}
	return f.totalsByShift[uuid.UUID(arg.ShiftID.Bytes)], nil
}

func (f *fakeShiftStore) ListShifts(_ context.Context, arg db.ListShiftsParams) ([]db.ListShiftsRow, error) {
	var out []db.ListShiftsRow
	for _, s := range f.shifts {
		if s.StoreID != arg.StoreID {
			continue
		}
		if arg.CashierID.Valid && uuid.UUID(arg.CashierID.Bytes) != s.CashierID {
			continue
		}
		if arg.StatusFilter.Valid && arg.StatusFilter.String != s.Status {
			continue
		}
		out = append(out, db.ListShiftsRow{
			ID: s.ID, StoreID: s.StoreID, CashierID: s.CashierID,
			OpenedAt: s.OpenedAt, ClosedAt: s.ClosedAt,
			OpeningCash: s.OpeningCash, ClosingCash: s.ClosingCash,
			ExpectedCash: s.ExpectedCash, Difference: s.Difference,
			Status: s.Status, NoteOpen: s.NoteOpen, NoteClose: s.NoteClose,
			CashierName: f.cashierNames[s.CashierID],
		})
	}
	return out, nil
}

func (f *fakeShiftStore) ListShiftSales(_ context.Context, arg db.ListShiftSalesParams) ([]db.ListShiftSalesRow, error) {
	sh, ok := f.shifts[uuid.UUID(arg.ShiftID.Bytes)]
	if !ok || sh.StoreID != arg.StoreID {
		return nil, nil
	}
	return f.salesByShift[uuid.UUID(arg.ShiftID.Bytes)], nil
}

func TestComputeExpectedCashAndDifference(t *testing.T) {
	// Contoh: modal 100.000 + tunai bersih 36.200 (bukan uang diterima 41.000) + kas masuk 20.000 - kas keluar 15.000 - refund tunai 5.000
	expected := ComputeExpectedCash(100_000, 36_200, 20_000, 15_000, 5_000)
	if expected != 136_200 {
		t.Fatalf("expected 136200, got %d", expected)
	}
	if d := ComputeDifference(136_200, expected); d != 0 {
		t.Fatalf("pas: expected diff 0, got %d", d)
	}
	if d := ComputeDifference(140_000, expected); d != 3_800 {
		t.Fatalf("lebih: expected diff 3800, got %d", d)
	}
	if d := ComputeDifference(130_000, expected); d != -6_200 {
		t.Fatalf("kurang: expected diff -6200, got %d", d)
	}
}

func TestOneOpenShiftPerCashierAndValidation(t *testing.T) {
	store := newFakeShiftStore()
	cashier := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Siti", Email: "siti@toko.id", Role: "cashier"}
	store.cashierNames[cashier.ID] = "Siti"
	svc := NewService(nil, store)
	ctx := auth.WithEmployee(context.Background(), cashier)

	// Modal negatif ditolak
	_, err := svc.OpenShift(ctx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: -1}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("expected InvalidArgument for negative opening cash, got %v", err)
	}

	// Buka shift pertama berhasil
	res1, err := svc.OpenShift(ctx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 150_000, Note: "Pagi"}))
	if err != nil {
		t.Fatalf("unexpected error opening shift: %v", err)
	}
	if res1.Msg.Shift.Status != "open" || res1.Msg.Summary.ExpectedCash != 150_000 {
		t.Fatalf("unexpected shift state: %+v", res1.Msg)
	}

	// Buka shift kedua ditolak karena masih ada shift open
	_, err = svc.OpenShift(ctx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 50_000}))
	if connect.CodeOf(err) != connect.CodeAlreadyExists {
		t.Fatalf("expected AlreadyExists for second open shift, got %v", err)
	}
}

func TestCloseShiftReconciliationAndClosedImmutability(t *testing.T) {
	store := newFakeShiftStore()
	cashier := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Budi", Email: "budi@toko.id", Role: "cashier"}
	store.cashierNames[cashier.ID] = "Budi"
	svc := NewService(nil, store)
	ctx := auth.WithEmployee(context.Background(), cashier)

	opened, err := svc.OpenShift(ctx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 200_000}))
	if err != nil {
		t.Fatal(err)
	}
	shiftUUID := uuid.MustParse(opened.Msg.Shift.Id)

	// Simulasikan penjualan tunai bersih Rp36.200, QRIS Rp50.000 (tidak masuk laci), refund tunai Rp6.200
	store.totalsByShift[shiftUUID] = db.GetShiftFinancialTotalsRow{
		CashSalesTotal:    36_200,
		NonCashSalesTotal: 50_000,
		CashRefundTotal:   6_200,
		PaidSalesCount:    2,
	}

	// Kas masuk Rp10.000 & kas keluar Rp25.000
	if _, err := svc.CreateCashMovement(ctx, connect.NewRequest(&posv1.CreateCashMovementRequest{
		ShiftId: shiftUUID.String(), Type: "in", Amount: 10_000, Reason: "Tambah receh",
	})); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.CreateCashMovement(ctx, connect.NewRequest(&posv1.CreateCashMovementRequest{
		ShiftId: shiftUUID.String(), Type: "out", Amount: 25_000, Reason: "Beli es batu",
	})); err != nil {
		t.Fatal(err)
	}

	// Expected = 200.000 + 36.200 + 10.000 - 25.000 - 6.200 = 215.000
	// Tutup dengan closing_cash = 212.000 -> selisih = -3.000 (kurang)
	closed, err := svc.CloseShift(ctx, connect.NewRequest(&posv1.CloseShiftRequest{
		ClosingCash: 212_000,
		Note:        "Kurang 3rb",
	}))
	if err != nil {
		t.Fatal(err)
	}
	if closed.Msg.Shift.ExpectedCash != 215_000 {
		t.Fatalf("expected 215000, got %d", closed.Msg.Shift.ExpectedCash)
	}
	if closed.Msg.Shift.Difference != -3_000 {
		t.Fatalf("expected difference -3000, got %d", closed.Msg.Shift.Difference)
	}

	// Shift yang sudah ditutup tidak bisa ditambah kas masuk/keluar atau ditutup lagi
	_, err = svc.CreateCashMovement(ctx, connect.NewRequest(&posv1.CreateCashMovementRequest{
		ShiftId: shiftUUID.String(), Type: "in", Amount: 1000, Reason: "Telat",
	}))
	if connect.CodeOf(err) != connect.CodeFailedPrecondition {
		t.Fatalf("expected FailedPrecondition editing closed shift, got %v", err)
	}
}

func TestShiftRBACListAndDetail(t *testing.T) {
	store := newFakeShiftStore()
	owner := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Owner", Email: "owner@toko.id", Role: "owner"}
	kasirA := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Kasir A", Email: "a@toko.id", Role: "cashier"}
	kasirB := db.Employee{ID: uuid.New(), StoreID: 1, Name: "Kasir B", Email: "b@toko.id", Role: "cashier"}
	store.cashierNames[kasirA.ID] = "Kasir A"
	store.cashierNames[kasirB.ID] = "Kasir B"

	svc := NewService(nil, store)
	shA, _ := svc.OpenShift(auth.WithEmployee(context.Background(), kasirA), connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 100_000}))
	_, _ = svc.OpenShift(auth.WithEmployee(context.Background(), kasirB), connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 200_000}))

	// Kasir B hanya melihat shift miliknya sendiri saat ListShifts
	listB, err := svc.ListShifts(auth.WithEmployee(context.Background(), kasirB), connect.NewRequest(&posv1.ListShiftsRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if len(listB.Msg.Shifts) != 1 || listB.Msg.Shifts[0].CashierId != kasirB.ID.String() {
		t.Fatalf("expected only Kasir B shift, got %+v", listB.Msg.Shifts)
	}

	// Kasir B ditolak saat GetShiftDetail milik Kasir A
	_, err = svc.GetShiftDetail(auth.WithEmployee(context.Background(), kasirB), connect.NewRequest(&posv1.GetShiftDetailRequest{ShiftId: shA.Msg.Shift.Id}))
	if connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("expected PermissionDenied, got %v", err)
	}

	// Owner melihat semua shift
	listOwner, err := svc.ListShifts(auth.WithEmployee(context.Background(), owner), connect.NewRequest(&posv1.ListShiftsRequest{}))
	if err != nil {
		t.Fatal(err)
	}
	if len(listOwner.Msg.Shifts) != 2 {
		t.Fatalf("expected 2 shifts for owner, got %d", len(listOwner.Msg.Shifts))
	}
}
