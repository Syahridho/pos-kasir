package report

import (
	"bytes"
	"context"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/xuri/excelize/v2"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type multiStoreReportFake struct {
	salesByStore   map[int32][]db.ListSalesCursorRow
	summaryByStore map[int32]db.GetReportSummaryRow
	exportByStore  map[int32][]db.ExportSalesRowsRow
	receiptByID    map[uuid.UUID]struct {
		storeID int32
		row     db.GetReceiptSaleRow
	}
}

func (f *multiStoreReportFake) ListSalesCursor(_ context.Context, arg db.ListSalesCursorParams) ([]db.ListSalesCursorRow, error) {
	return f.salesByStore[arg.StoreID], nil
}
func (f *multiStoreReportFake) GetReceiptSale(_ context.Context, arg db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error) {
	rec, ok := f.receiptByID[arg.ID]
	if !ok || rec.storeID != arg.StoreID {
		return db.GetReceiptSaleRow{}, pgx.ErrNoRows
	}
	return rec.row, nil
}
func (f *multiStoreReportFake) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetStoreReceiptSettings(_ context.Context, _ int32) (db.GetStoreReceiptSettingsRow, error) {
	return db.GetStoreReceiptSettingsRow{StoreName: "Toko"}, nil
}
func (f *multiStoreReportFake) GetReportSummary(_ context.Context, arg db.GetReportSummaryParams) (db.GetReportSummaryRow, error) {
	return f.summaryByStore[arg.StoreID], nil
}
func (f *multiStoreReportFake) GetReportTrendByDay(_ context.Context, _ db.GetReportTrendByDayParams) ([]db.GetReportTrendByDayRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetReportTrendByHour(_ context.Context, _ db.GetReportTrendByHourParams) ([]db.GetReportTrendByHourRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetReportByPaymentMethod(_ context.Context, _ db.GetReportByPaymentMethodParams) ([]db.GetReportByPaymentMethodRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetReportByCashier(_ context.Context, _ db.GetReportByCashierParams) ([]db.GetReportByCashierRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetReportTopProducts(_ context.Context, _ db.GetReportTopProductsParams) ([]db.GetReportTopProductsRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) GetReportByCategory(_ context.Context, _ db.GetReportByCategoryParams) ([]db.GetReportByCategoryRow, error) {
	return nil, nil
}
func (f *multiStoreReportFake) ExportSalesRows(_ context.Context, arg db.ExportSalesRowsParams) ([]db.ExportSalesRowsRow, error) {
	return f.exportByStore[arg.StoreID], nil
}
func (f *multiStoreReportFake) ExportSaleItemRows(_ context.Context, _ db.ExportSaleItemRowsParams) ([]db.ExportSaleItemRowsRow, error) {
	return nil, nil
}

func TestReportAndExportIsolationBetweenStores(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20
	now := time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)

	saleA := uuid.New()
	saleB := uuid.New()

	st := &multiStoreReportFake{
		salesByStore: map[int32][]db.ListSalesCursorRow{
			storeA: {{ID: saleA, ReceiptNo: "KSR-A-001", Total: 100_000, Status: "paid", PaymentMethod: "cash", CreatedAt: pgtype.Timestamptz{Time: now, Valid: true}}},
			storeB: {{ID: saleB, ReceiptNo: "KSR-B-001", Total: 500_000, Status: "paid", PaymentMethod: "qris", CreatedAt: pgtype.Timestamptz{Time: now, Valid: true}}},
		},
		summaryByStore: map[int32]db.GetReportSummaryRow{
			storeA: {GrossSubtotal: 100_000, NetRevenue: 100_000, PaidCount: 1},
			storeB: {GrossSubtotal: 500_000, NetRevenue: 500_000, PaidCount: 2},
		},
		exportByStore: map[int32][]db.ExportSalesRowsRow{
			storeA: {{ID: saleA, ReceiptNo: "KSR-A-001", CreatedAt: pgtype.Timestamptz{Time: now, Valid: true}, CashierName: "Kasir A", PaymentMethod: "cash", SubtotalAmount: 100_000, Total: 100_000, Status: "paid"}},
			storeB: {{ID: saleB, ReceiptNo: "KSR-B-001", CreatedAt: pgtype.Timestamptz{Time: now, Valid: true}, CashierName: "Kasir B", PaymentMethod: "qris", SubtotalAmount: 500_000, Total: 500_000, Status: "paid"}},
		},
		receiptByID: map[uuid.UUID]struct {
			storeID int32
			row     db.GetReceiptSaleRow
		}{
			saleB: {storeID: storeB, row: db.GetReceiptSaleRow{ID: saleB, ReceiptNo: "KSR-B-001", Total: 500_000}},
		},
	}

	svc := &Service{q: st, now: func() time.Time { return now }}
	ctxOwnerA := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: storeA, Role: "owner"})

	// Total laporan A tidak terpengaruh data B.
	repA, err := svc.GetSalesReport(ctxOwnerA, connect.NewRequest(&posv1.GetSalesReportRequest{From: "2026-12-15", To: "2026-12-15"}))
	if err != nil {
		t.Fatalf("GetSalesReport A err = %v", err)
	}
	if repA.Msg.Summary.NetRevenue != 100_000 || repA.Msg.Summary.PaidCount != 1 {
		t.Fatalf("laporan Toko A tercampur: %+v", repA.Msg.Summary)
	}

	// ListSales A hanya memuat transaksi A.
	listA, err := svc.ListSales(ctxOwnerA, connect.NewRequest(&posv1.ListSalesRequest{From: "2026-12-15", To: "2026-12-15"}))
	if err != nil || len(listA.Msg.Sales) != 1 || listA.Msg.Sales[0].ReceiptNo != "KSR-A-001" {
		t.Fatalf("ListSales A tercampur: res=%+v err=%v", listA, err)
	}

	// GetSalesDetail A terhadap ID transaksi B -> NotFound.
	_, err = svc.GetSalesDetail(ctxOwnerA, connect.NewRequest(&posv1.GetSalesDetailRequest{SaleId: saleB.String()}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("GetSalesDetail lintas toko harus NotFound, dapat %v", err)
	}

	// Export Excel A hanya memuat struk A (tidak ada KSR-B-001).
	expA, err := svc.ExportSalesReport(ctxOwnerA, connect.NewRequest(&posv1.ExportSalesReportRequest{From: "2026-12-15", To: "2026-12-15"}))
	if err != nil {
		t.Fatalf("ExportSalesReport A err = %v", err)
	}
	xl, err := excelize.OpenReader(bytes.NewReader(expA.Msg.Data))
	if err != nil {
		t.Fatalf("excel A tidak valid: %v", err)
	}
	defer xl.Close()
	rows, _ := xl.GetRows("Transaksi")
	if len(rows) != 2 || rows[1][0] != "KSR-A-001" {
		t.Fatalf("isi sheet Transaksi Toko A bocor: %+v", rows)
	}
}
