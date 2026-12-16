package report

import (
	"bytes"
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/xuri/excelize/v2"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeReportStore struct {
	lastListArg db.ListSalesCursorParams
	salesRows   []db.ListSalesCursorRow
	exportSales []db.ExportSalesRowsRow
	exportItems []db.ExportSaleItemRowsRow
}

func (f *fakeReportStore) ListSalesCursor(_ context.Context, arg db.ListSalesCursorParams) ([]db.ListSalesCursorRow, error) {
	f.lastListArg = arg
	return f.salesRows, nil
}
func (f *fakeReportStore) GetReceiptSale(_ context.Context, _ db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error) {
	return db.GetReceiptSaleRow{}, nil
}
func (f *fakeReportStore) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetStoreReceiptSettings(_ context.Context, _ int32) (db.GetStoreReceiptSettingsRow, error) {
	return db.GetStoreReceiptSettingsRow{StoreName: "Toko"}, nil
}
func (f *fakeReportStore) GetReportSummary(_ context.Context, _ db.GetReportSummaryParams) (db.GetReportSummaryRow, error) {
	return db.GetReportSummaryRow{GrossSubtotal: 50000, TotalDiscount: 5000, NetRevenue: 45000, PaidCount: 2}, nil
}
func (f *fakeReportStore) GetReportTrendByDay(_ context.Context, _ db.GetReportTrendByDayParams) ([]db.GetReportTrendByDayRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetReportTrendByHour(_ context.Context, _ db.GetReportTrendByHourParams) ([]db.GetReportTrendByHourRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetReportByPaymentMethod(_ context.Context, _ db.GetReportByPaymentMethodParams) ([]db.GetReportByPaymentMethodRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetReportByCashier(_ context.Context, _ db.GetReportByCashierParams) ([]db.GetReportByCashierRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetReportTopProducts(_ context.Context, _ db.GetReportTopProductsParams) ([]db.GetReportTopProductsRow, error) {
	return nil, nil
}
func (f *fakeReportStore) GetReportByCategory(_ context.Context, _ db.GetReportByCategoryParams) ([]db.GetReportByCategoryRow, error) {
	return nil, nil
}
func (f *fakeReportStore) ExportSalesRows(_ context.Context, _ db.ExportSalesRowsParams) ([]db.ExportSalesRowsRow, error) {
	return f.exportSales, nil
}
func (f *fakeReportStore) ExportSaleItemRows(_ context.Context, _ db.ExportSaleItemRowsParams) ([]db.ExportSaleItemRowsRow, error) {
	return f.exportItems, nil
}

func TestParseWIBDateRangeAndLimits(t *testing.T) {
	now := time.Date(2026, 12, 9, 13, 0, 0, 0, time.UTC) // 20:00 WIB
	fromUTC, toUTC, fLbl, tLbl, err := parseWIBDateRange("2026-12-09", "2026-12-09", now)
	if err != nil {
		t.Fatalf("unexpected err: %v", err)
	}
	if fLbl != "2026-12-09" || tLbl != "2026-12-09" {
		t.Fatalf("label salah: %s - %s", fLbl, tLbl)
	}
	// 2026-12-09 00:00 WIB = 2026-12-08 17:00 UTC
	if !fromUTC.Equal(time.Date(2026, 12, 8, 17, 0, 0, 0, time.UTC)) {
		t.Fatalf("fromUTC salah: %v", fromUTC)
	}
	if !toUTC.Equal(time.Date(2026, 12, 9, 17, 0, 0, 0, time.UTC)) {
		t.Fatalf("toUTC salah: %v", toUTC)
	}

	// Rentang > 366 hari ditolak
	_, _, _, _, err = parseWIBDateRange("2025-01-01", "2026-12-09", now)
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodeInvalidArgument {
		t.Fatalf("rentang > 366 hari harus InvalidArgument, dapat %v", err)
	}
}

func TestListSalesCashierScopeAndExportExcel(t *testing.T) {
	cashierID := uuid.New()
	otherID := uuid.New()
	ownerID := uuid.New()
	now := time.Date(2026, 12, 9, 10, 0, 0, 0, time.UTC)

	st := &fakeReportStore{
		exportSales: []db.ExportSalesRowsRow{
			{
				ID:             uuid.New(),
				ReceiptNo:      "=SUM(1,2)",
				CreatedAt:      pgtype.Timestamptz{Time: now, Valid: true},
				CashierName:    "Kasir 1",
				PaymentMethod:  "cash",
				SubtotalAmount: 20000,
				DiscountAmount: 0,
				Total:          20000,
				Status:         "paid",
			},
		},
	}
	svc := &Service{q: st, now: func() time.Time { return now }}

	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: cashierID, StoreID: 1, Role: "cashier"})
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: ownerID, StoreID: 1, Role: "owner"})

	// Karyawan mengirim filter cashier_id orang lain dan rentang 30 hari -> harus dipaksa ke dirinya & 7 hari
	_, err := svc.ListSales(cashierCtx, connect.NewRequest(&posv1.ListSalesRequest{
		From:      "2026-11-01",
		To:        "2026-12-09",
		CashierId: otherID.String(),
	}))
	if err != nil {
		t.Fatalf("ListSales cashier err=%v", err)
	}
	if !st.lastListArg.CashierID.Valid || uuid.UUID(st.lastListArg.CashierID.Bytes) != cashierID {
		t.Fatalf("karyawan harus dipaksa ke cashierID miliknya")
	}

	// Export Excel ditolak untuk karyawan
	_, err = svc.ExportSalesReport(cashierCtx, connect.NewRequest(&posv1.ExportSalesReportRequest{From: "2026-12-09", To: "2026-12-09"}))
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("ExportSalesReport cashier harus PermissionDenied, dapat %v", err)
	}

	// Owner export Excel -> 6 sheet, formula injection di-escape
	expRes, err := svc.ExportSalesReport(ownerCtx, connect.NewRequest(&posv1.ExportSalesReportRequest{From: "2026-12-09", To: "2026-12-09"}))
	if err != nil {
		t.Fatalf("ExportSalesReport owner err=%v", err)
	}
	xl, err := excelize.OpenReader(bytes.NewReader(expRes.Msg.Data))
	if err != nil {
		t.Fatalf("excel tidak valid: %v", err)
	}
	defer xl.Close()
	if len(xl.GetSheetList()) != 6 {
		t.Fatalf("harus 6 sheet, dapat %v", xl.GetSheetList())
	}
	val, _ := xl.GetCellValue("Transaksi", "A2")
	if val != "'=SUM(1,2)" {
		t.Fatalf("anti formula injection gagal: %q", val)
	}
}
