package auth

import (
	"context"
	"errors"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/syahridho/pos/internal/db"
)

func TestPGStoreRegistrarAtomicSeedRaceAndIsolation(t *testing.T) {
	dsn := db.RequireTestDSN(t)
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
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
	reg := NewPGStoreRegistrar(pool, q)
	runTag := uuid.NewString()[:8]
	email := fmt.Sprintf("pg-reg-%s@example.com", runTag)
	storePrefix := fmt.Sprintf("Toko Uji %s ", runTag)

	// 1. Jalankan 2 pendaftaran bersamaan dengan email sama -> unique index menang,
	//    hanya 1 sukses, yang kedua ErrEmailAlreadyRegistered, tidak ada toko yatim.
	var wg sync.WaitGroup
	emps := make([]db.Employee, 2)
	errs := make([]error, 2)
	for i := 0; i < 2; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			emps[idx], errs[idx] = reg.RegisterStore(ctx, RegisterStoreInput{
				StoreName: fmt.Sprintf("%s%d", storePrefix, idx),
				OwnerName: "Pemilik Uji",
				Email:     email,
				AvatarURL: "https://img/u.jpg",
				IP:        "127.0.0.1",
				UserAgent: "test",
			})
		}(i)
	}
	wg.Wait()

	var createdEmp db.Employee
	okCount, conflictCount := 0, 0
	for i := 0; i < 2; i++ {
		if errs[i] == nil {
			okCount++
			createdEmp = emps[i]
		} else if errors.Is(errs[i], ErrEmailAlreadyRegistered) {
			conflictCount++
		} else {
			t.Fatalf("error tak terduga pada goroutine %d: %v", i, errs[i])
		}
	}
	if okCount != 1 || conflictCount != 1 {
		t.Fatalf("harus 1 sukses dan 1 ErrEmailAlreadyRegistered, dapat ok=%d conflict=%d errs=%v", okCount, conflictCount, errs)
	}

	t.Cleanup(func() {
		cleanCtx := context.Background()
		sid := createdEmp.StoreID
		_, _ = pool.Exec(cleanCtx, "UPDATE stores SET owner_employee_id = NULL WHERE id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM audit_logs WHERE store_id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM work_schedule_settings WHERE store_id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM product_categories WHERE store_id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM store_settings WHERE store_id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM employees WHERE store_id = $1", sid)
		_, _ = pool.Exec(cleanCtx, "DELETE FROM stores WHERE id = $1", sid)
	})

	// Pastikan hanya bertambah TEPAT 1 toko untuk runTag ini (tidak ada toko yatim dari transaksi yang kalah race).
	var storesCreated int64
	if err := pool.QueryRow(ctx, "SELECT count(*) FROM stores WHERE name LIKE $1", storePrefix+"%").Scan(&storesCreated); err != nil {
		t.Fatal(err)
	}
	if storesCreated != 1 {
		t.Fatalf("ada toko yatim untuk %q: count=%d, mau 1", storePrefix, storesCreated)
	}

	// 2. Pastikan seed awal toko baru lengkap: 3 kategori default, store_settings, work_schedule_settings, owner_employee_id.
	catsNew, err := q.ListProductCategories(ctx, createdEmp.StoreID)
	if err != nil || len(catsNew) != 3 {
		t.Fatalf("toko baru harus punya 3 kategori default, dapat %d err=%v", len(catsNew), err)
	}
	if _, err := q.GetStoreReceiptSettings(ctx, createdEmp.StoreID); err != nil {
		t.Fatalf("store_settings toko baru tidak ter-seed: %v", err)
	}
	if _, err := q.GetWorkScheduleSettings(ctx, createdEmp.StoreID); err != nil {
		t.Fatalf("work_schedule_settings toko baru tidak ter-seed: %v", err)
	}

	// 3. Pastikan isolasi terhadap Toko #1: karyawan Toko #1 tidak muncul di daftar toko baru dan sebaliknya.
	empsNew, err := q.ListEmployees(ctx, createdEmp.StoreID)
	if err != nil || len(empsNew) != 1 || empsNew[0].ID != createdEmp.ID {
		t.Fatalf("ListEmployees toko baru bocor: %+v err=%v", empsNew, err)
	}
	empsStore1, err := q.ListEmployees(ctx, 1)
	if err != nil {
		t.Fatalf("ListEmployees Toko #1 err: %v", err)
	}
	for _, e := range empsStore1 {
		if e.ID == createdEmp.ID {
			t.Fatalf("BOCOR: owner toko baru muncul di Toko #1")
		}
	}
}
