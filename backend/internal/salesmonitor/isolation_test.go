package salesmonitor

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

type multiStoreMonitorFake struct {
	totals map[int32]db.GetTodaySalesTotalsRow
}

func (f *multiStoreMonitorFake) GetTodaySalesTotals(_ context.Context, arg db.GetTodaySalesTotalsParams) (db.GetTodaySalesTotalsRow, error) {
	return f.totals[arg.StoreID], nil
}
func (f *multiStoreMonitorFake) GetTodayTopProducts(_ context.Context, _ db.GetTodayTopProductsParams) ([]db.GetTodayTopProductsRow, error) {
	return nil, nil
}
func (f *multiStoreMonitorFake) GetTodaySalesByCashier(_ context.Context, _ db.GetTodaySalesByCashierParams) ([]db.GetTodaySalesByCashierRow, error) {
	return nil, nil
}
func (f *multiStoreMonitorFake) GetTodayHourlySales(_ context.Context, _ db.GetTodayHourlySalesParams) ([]db.GetTodayHourlySalesRow, error) {
	return nil, nil
}
func (f *multiStoreMonitorFake) ListRecentSales(_ context.Context, _ db.ListRecentSalesParams) ([]db.ListRecentSalesRow, error) {
	return nil, nil
}
func (f *multiStoreMonitorFake) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return nil, nil
}
func (f *multiStoreMonitorFake) GetStoreOpenShiftsTotals(_ context.Context, _ int32) (db.GetStoreOpenShiftsTotalsRow, error) {
	return db.GetStoreOpenShiftsTotalsRow{}, nil
}

func TestSalesMonitorRedisKeysAndStreamIsolation(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	// 1. Format channel & summary cache key wajib per toko, dan detektor key lama akurat.
	if got := salesChannel(storeA); got != "pos:sales:live:10" {
		t.Fatalf("salesChannel(10) = %q, mau pos:sales:live:10", got)
	}
	if got := summaryKey(storeA, "2026-12-15"); got != "pos:sales:summary:10:2026-12-15" {
		t.Fatalf("summaryKey = %q, mau pos:sales:summary:10:2026-12-15", got)
	}
	if !isLegacySummaryKey("pos:sales:summary:2026-12-15") {
		t.Fatal("key lama pos:sales:summary:2026-12-15 harus terdeteksi")
	}
	if isLegacySummaryKey("pos:sales:summary:10:2026-12-15") {
		t.Fatal("key per-toko pos:sales:summary:10:2026-12-15 tidak boleh dianggap key lama")
	}

	// 2. Isolasi stream Pub/Sub: event Toko A tidak boleh masuk ke subscriber Toko B.
	broker := newFakeBroker()
	ctxA, cancelA := context.WithCancel(context.Background())
	defer cancelA()
	ctxB, cancelB := context.WithCancel(context.Background())
	defer cancelB()

	chA, cleanA, err := broker.SubscribeSales(ctxA, storeA)
	if err != nil {
		t.Fatal(err)
	}
	defer cleanA()
	chB, cleanB, err := broker.SubscribeSales(ctxB, storeB)
	if err != nil {
		t.Fatal(err)
	}
	defer cleanB()

	evA := &posv1.SaleEvent{Id: uuid.NewString(), ReceiptNo: "KSR-A-001", Total: 15000}
	if err := broker.PublishSale(context.Background(), storeA, evA); err != nil {
		t.Fatal(err)
	}

	select {
	case got := <-chA:
		if got.ReceiptNo != "KSR-A-001" {
			t.Fatalf("Toko A dapat event salah: %+v", got)
		}
	case <-time.After(time.Second):
		t.Fatal("Toko A tidak menerima event miliknya")
	}

	select {
	case leaked := <-chB:
		t.Fatalf("BOCOR: Toko B menerima event milik Toko A: %+v", leaked)
	case <-time.After(100 * time.Millisecond):
		// OK: tidak ada event bocor ke Toko B.
	}

	// 3. Isolasi ringkasan & cache GetTodaySummary antar toko.
	st := &multiStoreMonitorFake{
		totals: map[int32]db.GetTodaySalesTotalsRow{
			storeA: {TotalRevenue: 111_000, TransactionCount: 1},
			storeB: {TotalRevenue: 999_000, TransactionCount: 9},
		},
	}
	svc := NewService(st, broker)
	ctxOwnerA := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: storeA, Role: "owner", IsActive: true})
	ctxOwnerB := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: storeB, Role: "owner", IsActive: true})

	sumA, err := svc.GetTodaySummary(ctxOwnerA, connect.NewRequest(&posv1.GetTodaySummaryRequest{}))
	if err != nil || sumA.Msg.TotalRevenue != 111_000 {
		t.Fatalf("summary A salah: res=%+v err=%v", sumA, err)
	}
	sumB, err := svc.GetTodaySummary(ctxOwnerB, connect.NewRequest(&posv1.GetTodaySummaryRequest{}))
	if err != nil || sumB.Msg.TotalRevenue != 999_000 {
		t.Fatalf("summary B tercampur cache A: res=%+v err=%v", sumB, err)
	}
}
