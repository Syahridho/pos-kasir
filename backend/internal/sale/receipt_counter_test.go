package sale

import (
	"context"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/syahridho/pos/internal/db"
)

type fakeReceiptSeqStore struct {
	mu   sync.Mutex
	seqs map[string]int32
}

func (f *fakeReceiptSeqStore) NextReceiptSeq(_ context.Context, arg db.NextReceiptSeqParams) (int32, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	k := fmt.Sprintf("%d:%s", arg.StoreID, arg.DayKey.Time.Format("2006-01-02"))
	f.seqs[k]++
	return f.seqs[k], nil
}

func TestGenerateServerReceiptNoConcurrentPerStore(t *testing.T) {
	st := &fakeReceiptSeqStore{seqs: map[string]int32{}}
	now := time.Date(2026, 12, 15, 14, 0, 0, 0, wibZone)

	const perStore = 20
	var wg sync.WaitGroup
	resA := make([]string, perStore)
	resB := make([]string, perStore)

	for i := 0; i < perStore; i++ {
		wg.Add(2)
		go func(idx int) {
			defer wg.Done()
			no, err := generateServerReceiptNo(context.Background(), st, 10, now)
			if err != nil {
				t.Errorf("store A err: %v", err)
				return
			}
			resA[idx] = no
		}(i)
		go func(idx int) {
			defer wg.Done()
			no, err := generateServerReceiptNo(context.Background(), st, 20, now)
			if err != nil {
				t.Errorf("store B err: %v", err)
				return
			}
			resB[idx] = no
		}(i)
	}
	wg.Wait()

	seenA := map[string]bool{}
	seenB := map[string]bool{}
	for i := 0; i < perStore; i++ {
		if seenA[resA[i]] {
			t.Fatalf("nomor struk duplikat di Toko A: %s", resA[i])
		}
		seenA[resA[i]] = true
		if seenB[resB[i]] {
			t.Fatalf("nomor struk duplikat di Toko B: %s", resB[i])
		}
		seenB[resB[i]] = true
	}

	// Kedua toko memiliki urutan terpisah mulai dari 0001.
	if !seenA["KSR1-20261215-0001"] || !seenA["KSR1-20261215-0020"] {
		t.Fatalf("urutan Toko A tidak lengkap: %v", seenA)
	}
	if !seenB["KSR1-20261215-0001"] || !seenB["KSR1-20261215-0020"] {
		t.Fatalf("urutan Toko B tidak lengkap: %v", seenB)
	}
}

func TestNextReceiptSeqPostgresConcurrent(t *testing.T) {
	dsn := db.RequireTestDSN(t)
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Skipf("postgres tidak tersedia: %v", err)
	}
	defer pool.Close()
	if err := pool.Ping(ctx); err != nil {
		t.Skipf("postgres tidak merespons: %v", err)
	}

	q := db.New(pool)
	// Buat 2 toko sementara dan bersihkan di akhir test.
	storeA, err := q.CreateInitialStore(ctx, "Test Receipt A")
	if err != nil {
		t.Fatalf("CreateInitialStore A: %v", err)
	}
	storeB, err := q.CreateInitialStore(ctx, "Test Receipt B")
	if err != nil {
		t.Fatalf("CreateInitialStore B: %v", err)
	}
	t.Cleanup(func() {
		cleanCtx := context.Background()
		_, _ = pool.Exec(cleanCtx, "DELETE FROM receipt_counters WHERE store_id IN ($1, $2)", storeA, storeB)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM stores WHERE id IN ($1, $2)", storeA, storeB)
	})

	now := time.Date(2026, 12, 15, 10, 0, 0, 0, wibZone)
	const n = 10
	var wg sync.WaitGroup
	gotA := make([]string, n)
	gotB := make([]string, n)

	for i := 0; i < n; i++ {
		wg.Add(2)
		go func(idx int) {
			defer wg.Done()
			no, err := generateServerReceiptNo(ctx, q, storeA, now)
			if err != nil {
				t.Errorf("PG NextReceiptSeq A: %v", err)
				return
			}
			gotA[idx] = no
		}(i)
		go func(idx int) {
			defer wg.Done()
			no, err := generateServerReceiptNo(ctx, q, storeB, now)
			if err != nil {
				t.Errorf("PG NextReceiptSeq B: %v", err)
				return
			}
			gotB[idx] = no
		}(i)
	}
	wg.Wait()

	setA := map[string]bool{}
	setB := map[string]bool{}
	for i := 0; i < n; i++ {
		if setA[gotA[i]] {
			t.Fatalf("PG: nomor struk kembar di Toko A: %s", gotA[i])
		}
		setA[gotA[i]] = true
		if setB[gotB[i]] {
			t.Fatalf("PG: nomor struk kembar di Toko B: %s", gotB[i])
		}
		setB[gotB[i]] = true
	}
	if !setA["KSR1-20261215-0001"] || !setA["KSR1-20261215-0010"] || !setB["KSR1-20261215-0001"] || !setB["KSR1-20261215-0010"] {
		t.Fatalf("PG: urutan tidak sesuai A=%v B=%v", setA, setB)
	}
}
