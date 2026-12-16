package salesmonitor

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/gen/pos/v1/posv1connect"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeStore struct {
	totals      db.GetTodaySalesTotalsRow
	topProducts []db.GetTodayTopProductsRow
	byCashier   []db.GetTodaySalesByCashierRow
	hourly      []db.GetTodayHourlySalesRow
	recent      []db.ListRecentSalesRow
	recentItems []db.ListSaleItemsBySaleIDsRow
}

func (f *fakeStore) GetTodaySalesTotals(_ context.Context, _ db.GetTodaySalesTotalsParams) (db.GetTodaySalesTotalsRow, error) {
	return f.totals, nil
}
func (f *fakeStore) GetTodayTopProducts(_ context.Context, _ db.GetTodayTopProductsParams) ([]db.GetTodayTopProductsRow, error) {
	return f.topProducts, nil
}
func (f *fakeStore) GetTodaySalesByCashier(_ context.Context, _ db.GetTodaySalesByCashierParams) ([]db.GetTodaySalesByCashierRow, error) {
	return f.byCashier, nil
}
func (f *fakeStore) GetTodayHourlySales(_ context.Context, _ db.GetTodayHourlySalesParams) ([]db.GetTodayHourlySalesRow, error) {
	return f.hourly, nil
}
func (f *fakeStore) ListRecentSales(_ context.Context, _ db.ListRecentSalesParams) ([]db.ListRecentSalesRow, error) {
	return f.recent, nil
}
func (f *fakeStore) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return f.recentItems, nil
}
func (f *fakeStore) GetStoreOpenShiftsTotals(_ context.Context, _ int32) (db.GetStoreOpenShiftsTotalsRow, error) {
	return db.GetStoreOpenShiftsTotalsRow{}, nil
}

type fakeBroker struct {
	mu    sync.Mutex
	subs  map[int32][]chan *posv1.SaleEvent
	cache map[string]*posv1.GetTodaySummaryResponse
}

func newFakeBroker() *fakeBroker {
	return &fakeBroker{
		subs:  map[int32][]chan *posv1.SaleEvent{},
		cache: map[string]*posv1.GetTodaySummaryResponse{},
	}
}

func (b *fakeBroker) PublishSale(_ context.Context, storeID int32, ev *posv1.SaleEvent) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	for _, ch := range b.subs[storeID] {
		select {
		case ch <- ev:
		default:
		}
	}
	return nil
}

func (b *fakeBroker) SubscribeSales(ctx context.Context, storeID int32) (<-chan *posv1.SaleEvent, func(), error) {
	ch := make(chan *posv1.SaleEvent, 8)
	b.mu.Lock()
	b.subs[storeID] = append(b.subs[storeID], ch)
	b.mu.Unlock()

	var once sync.Once
	cleanup := func() {
		once.Do(func() {
			b.mu.Lock()
			list := b.subs[storeID]
			for i, s := range list {
				if s == ch {
					b.subs[storeID] = append(list[:i], list[i+1:]...)
					break
				}
			}
			b.mu.Unlock()
			close(ch)
		})
	}
	go func() {
		<-ctx.Done()
		cleanup()
	}()
	return ch, cleanup, nil
}

func (b *fakeBroker) GetSummaryCache(_ context.Context, storeID int32, key string) (*posv1.GetTodaySummaryResponse, bool) {
	b.mu.Lock()
	defer b.mu.Unlock()
	v, ok := b.cache[summaryKey(storeID, key)]
	return v, ok
}

func (b *fakeBroker) SetSummaryCache(_ context.Context, storeID int32, key string, res *posv1.GetTodaySummaryResponse) {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.cache[summaryKey(storeID, key)] = res
}

func ownerCtx() context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner", IsActive: true})
}

func cashierCtx() context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier", IsActive: true})
}

func TestGetTodaySummary(t *testing.T) {
	pid := uuid.New()
	cid := uuid.New()
	store := &fakeStore{
		totals: db.GetTodaySalesTotalsRow{TotalRevenue: 150000, TransactionCount: 3},
		topProducts: []db.GetTodayTopProductsRow{
			{ProductID: pid, ProductName: "Kopi Susu", TotalQty: 5, TotalRevenue: 100000},
		},
		byCashier: []db.GetTodaySalesByCashierRow{
			{CashierID: pgtype.UUID{Bytes: cid, Valid: true}, CashierName: "Budi", TransactionCount: 3, TotalRevenue: 150000},
		},
		hourly: []db.GetTodayHourlySalesRow{
			{Hour: 14, TransactionCount: 3, TotalRevenue: 150000},
		},
	}
	svc := NewService(store, newFakeBroker())

	res, err := svc.GetTodaySummary(ownerCtx(), connect.NewRequest(&posv1.GetTodaySummaryRequest{}))
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if res.Msg.TotalRevenue != 150000 || res.Msg.TransactionCount != 3 || res.Msg.AverageOrderValue != 50000 {
		t.Fatalf("ringkasan tidak sesuai: %+v", res.Msg)
	}
	if len(res.Msg.Hourly) != 24 || res.Msg.Hourly[14].TotalRevenue != 150000 {
		t.Fatalf("data per jam tidak sesuai: len=%d jam14=%+v", len(res.Msg.Hourly), res.Msg.Hourly[14])
	}
	if len(res.Msg.TopProducts) != 1 || res.Msg.TopProducts[0].ProductName != "Kopi Susu" {
		t.Fatalf("top products tidak sesuai: %+v", res.Msg.TopProducts)
	}
}

func TestSalesMonitorRBAC(t *testing.T) {
	svc := NewService(&fakeStore{}, newFakeBroker())

	_, err := svc.GetTodaySummary(cashierCtx(), connect.NewRequest(&posv1.GetTodaySummaryRequest{}))
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("GetTodaySummary cashier: err=%v, mau PermissionDenied", err)
	}

	_, err = svc.ListRecentSales(cashierCtx(), connect.NewRequest(&posv1.ListRecentSalesRequest{}))
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("ListRecentSales cashier: err=%v, mau PermissionDenied", err)
	}
}

func TestListRecentSalesReconnectCatchUp(t *testing.T) {
	sid := uuid.New()
	cid := uuid.New()
	pid := uuid.New()
	now := time.Now().UTC()

	store := &fakeStore{
		recent: []db.ListRecentSalesRow{
			{
				ID:           sid,
				ReceiptNo:    "KSR1-20261209-0101",
				Total:        45000,
				CreatedAt:    pgtype.Timestamptz{Time: now, Valid: true},
				CashReceived: 50000,
				ChangeAmount: 5000,
				CashierID:    pgtype.UUID{Bytes: cid, Valid: true},
				CashierName:  "Sari",
			},
		},
		recentItems: []db.ListSaleItemsBySaleIDsRow{
			{
				SaleID:        sid,
				ProductID:     pid,
				NameSnapshot:  "Matcha Latte",
				PriceSnapshot: 22500,
				Qty:           2,
				Subtotal:      45000,
			},
		},
	}
	svc := NewService(store, newFakeBroker())

	res, err := svc.ListRecentSales(ownerCtx(), connect.NewRequest(&posv1.ListRecentSalesRequest{
		SinceTime: now.Add(-time.Minute).Format(time.RFC3339),
		Limit:     10,
	}))
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if len(res.Msg.Sales) != 1 || len(res.Msg.Sales[0].Items) != 1 {
		t.Fatalf("sales = %+v", res.Msg.Sales)
	}
	if res.Msg.Sales[0].ReceiptNo != "KSR1-20261209-0101" {
		t.Fatalf("receipt = %q", res.Msg.Sales[0].ReceiptNo)
	}
}

func TestStreamSalesIntegrationAndMaxStreams(t *testing.T) {
	broker := newFakeBroker()
	svc := NewService(&fakeStore{}, broker)
	ownerID := uuid.New()

	mux := http.NewServeMux()
	path, handler := posv1connect.NewSalesMonitorServiceHandler(svc, connect.WithInterceptors(auth.NewRBACInterceptor()))
	mux.Handle(path, authInjectMiddleware(ownerID, handler))

	srv := httptest.NewServer(mux)
	defer srv.Close()

	client := posv1connect.NewSalesMonitorServiceClient(srv.Client(), srv.URL)
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()

	stream, err := client.StreamSales(ctx, connect.NewRequest(&posv1.StreamSalesRequest{}))
	if err != nil {
		t.Fatalf("StreamSales err = %v", err)
	}
	defer stream.Close()

	// Terima heartbeat awal yang menandakan subscription sudah aktif.
	if !stream.Receive() || stream.Msg().GetHeartbeat() == nil {
		t.Fatalf("gagal menerima heartbeat awal, err=%v", stream.Err())
	}

	_ = broker.PublishSale(context.Background(), 1, &posv1.SaleEvent{
		Id:          uuid.NewString(),
		ReceiptNo:   "KSR1-20261209-0999",
		Total:       25000,
		CashierName: "Budi",
	})

	if !stream.Receive() {
		t.Fatalf("stream.Receive() false, err=%v", stream.Err())
	}
	saleEv := stream.Msg().GetSale()
	if saleEv == nil || saleEv.ReceiptNo != "KSR1-20261209-0999" {
		t.Fatalf("event tidak sesuai: %+v", stream.Msg())
	}

	// Uji batas maksimum 3 stream per owner.
	r1, ok1 := svc.tracker.Acquire(ownerID)
	r2, ok2 := svc.tracker.Acquire(ownerID)
	_, ok3 := svc.tracker.Acquire(ownerID)
	if !ok1 || !ok2 || ok3 {
		t.Fatalf("tracker limit tidak bekerja: ok1=%v ok2=%v ok3=%v", ok1, ok2, ok3)
	}
	r1()
	r2()
}

func authInjectMiddleware(ownerID uuid.UUID, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ctx := auth.WithEmployee(r.Context(), db.Employee{ID: ownerID, StoreID: 1, Role: "owner", IsActive: true})
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}
