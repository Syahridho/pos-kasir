package security_test

import (
	"context"
	"os"
	"sort"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/product"
	"github.com/syahridho/pos/internal/report"
	"github.com/syahridho/pos/internal/sale"
)

// TestPhase6CLargeDataLoad hanya berjalan bila BENCH_DATABASE_URL di-set
// (menunjuk ke database uji terpisah pos_bench berisi 200 toko & 100k transaksi).
func TestPhase6CLargeDataLoad(t *testing.T) {
	dsn := os.Getenv("BENCH_DATABASE_URL")
	requireDestructiveGuard(t, dsn)
	ctx := context.Background()
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Fatalf("connect bench DB: %v", err)
	}
	defer pool.Close()

	q := db.New(pool)
	prodSvc := product.NewService(q)
	saleSvc := sale.NewService(pool, q)
	repSvc := report.NewService(q)

	// Ambil 20 toko pertama beserta owner & 1 produk aktifnya.
	type benchActor struct {
		ctx       context.Context
		productID string
	}
	rows, err := pool.Query(ctx, `
		SELECT e.id, e.store_id, e.name, e.email,
		       (SELECT p.id FROM products p WHERE p.store_id = e.store_id AND p.is_active = true AND p.archived_at IS NULL LIMIT 1)
		FROM employees e
		WHERE e.role = 'owner' AND e.is_active = true
		ORDER BY e.store_id ASC
		LIMIT 20
	`)
	if err != nil {
		t.Fatalf("load 20 bench actors: %v", err)
	}
	var actors []benchActor
	for rows.Next() {
		var empID, prodID uuid.UUID
		var sid int32
		var name, email string
		if err := rows.Scan(&empID, &sid, &name, &email, &prodID); err != nil {
			t.Fatalf("scan bench actor: %v", err)
		}
		emp := db.Employee{
			ID:       empID,
			StoreID:  sid,
			Name:     name,
			Email:    email,
			Role:     "owner",
			Status:   "active",
			IsActive: true,
		}
		actors = append(actors, benchActor{
			ctx:       auth.WithEmployee(ctx, emp),
			productID: prodID.String(),
		})
	}
	rows.Close()
	if len(actors) < 20 {
		t.Fatalf("butuh minimal 20 toko di pos_bench, dapat %d", len(actors))
	}

	const workers = 50
	latencies := make([]time.Duration, workers*3)
	var errCount int64
	var wg sync.WaitGroup

	startAll := time.Now()
	for w := 0; w < workers; w++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			act := actors[idx%len(actors)]

			t0 := time.Now()
			if _, err := prodSvc.ListProducts(act.ctx, connect.NewRequest(&posv1.ListProductsRequest{})); err != nil {
				atomic.AddInt64(&errCount, 1)
				t.Errorf("ListProducts err: %v", err)
			}
			latencies[idx*3] = time.Since(t0)

			t1 := time.Now()
			if _, err := saleSvc.CreateSale(act.ctx, connect.NewRequest(&posv1.CreateSaleRequest{
				Id:            uuid.NewString(),
				Items:         []*posv1.SaleItemInput{{ProductId: act.productID, Qty: 1}},
				CashReceived:  50000,
				PaymentMethod: posv1.PaymentMethod_CASH,
			})); err != nil {
				atomic.AddInt64(&errCount, 1)
				t.Errorf("CreateSale err: %v", err)
			}
			latencies[idx*3+1] = time.Since(t1)

			t2 := time.Now()
			if _, err := repSvc.ListSales(act.ctx, connect.NewRequest(&posv1.ListSalesRequest{PageSize: 20})); err != nil {
				atomic.AddInt64(&errCount, 1)
				t.Errorf("ListSales err: %v", err)
			}
			latencies[idx*3+2] = time.Since(t2)
		}(w)
	}
	wg.Wait()
	totalDur := time.Since(startAll)

	sort.Slice(latencies, func(i, j int) bool { return latencies[i] < latencies[j] })
	p50 := latencies[len(latencies)*50/100]
	p95 := latencies[len(latencies)*95/100]
	p99 := latencies[len(latencies)*99/100]

	t.Logf("LARGE_LOAD_RESULT workers=%d stores=20 ops=%d total=%s errors=%d p50=%s p95=%s p99=%s",
		workers, len(latencies), totalDur, errCount, p50, p95, p99)
	if errCount > 0 {
		t.Fatalf("uji beban data besar menghasilkan %d error", errCount)
	}
}
