package password

import (
	"context"
	"errors"
	"runtime"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestValidatePassword(t *testing.T) {
	cases := []struct {
		name    string
		pw      string
		wantErr bool
	}{
		{"terlalu pendek", "abc123456", true},
		{"tepat 10 karakter non-umum", "kopi-susu9", false},
		{"tanpa simbol tetap valid", "kopisusupagi2026", false},
		{"password umum ditolak", "password123", true},
		{"password umum huruf besar ditolak", "PASSWORD123", true},
		{"terlalu panjang >128", strings.Repeat("a", 129), true},
		{"tepat 128 karakter valid", strings.Repeat("k", 128), false},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := Validate(tc.pw)
			if tc.wantErr && err == nil {
				t.Fatalf("harapan error untuk %q, tetapi nil", tc.pw)
			}
			if !tc.wantErr && err != nil {
				t.Fatalf("harapan valid untuk %q, tetapi error: %v", tc.pw, err)
			}
		})
	}
}

func TestValidateInitialPassword(t *testing.T) {
	if err := ValidateInitial("pendek7"); err == nil {
		t.Fatalf("7 karakter harus ditolak")
	}
	if err := ValidateInitial("Kopi88ab"); err != nil {
		t.Fatalf("8 karakter valid seharusnya diterima: %v", err)
	}
}

func TestHasherHashAndVerify(t *testing.T) {
	h := NewHasher(2, DefaultParams())
	ctx := context.Background()

	hash, err := h.Hash(ctx, "kopi-panas-pagi-2026")
	if err != nil {
		t.Fatalf("Hash gagal: %v", err)
	}
	if !strings.HasPrefix(hash, "$argon2id$v=19$") {
		t.Fatalf("format hash tak terduga: %s", hash)
	}
	ok, err := h.Verify(ctx, "kopi-panas-pagi-2026", hash)
	if err != nil || !ok {
		t.Fatalf("Verify password benar gagal: ok=%v err=%v", ok, err)
	}
	ok, err = h.Verify(ctx, "kopi-dingin-salah-2026", hash)
	if err != nil || ok {
		t.Fatalf("Verify password salah seharusnya false: ok=%v err=%v", ok, err)
	}
	if err := h.VerifyDummy(ctx, "sembarang-password"); err != nil {
		t.Fatalf("VerifyDummy gagal: %v", err)
	}
}

func TestHasherSemaphoreReturnsErrBusyWhenFull(t *testing.T) {
	h := NewHasher(1, DefaultParams())
	// Isi slot semaphore secara manual untuk simulasi antrean penuh.
	h.sem <- struct{}{}
	defer func() { <-h.sem }()

	_, err := h.Hash(context.Background(), "kopi-panas-pagi")
	if !errors.Is(err, ErrBusy) {
		t.Fatalf("Hash saat semaphore penuh harus ErrBusy, dapat: %v", err)
	}
	_, err = h.Verify(context.Background(), "kopi-panas-pagi", h.dummyHash)
	if !errors.Is(err, ErrBusy) {
		t.Fatalf("Verify saat semaphore penuh harus ErrBusy, dapat: %v", err)
	}
	err = h.VerifyDummy(context.Background(), "kopi-panas-pagi")
	if !errors.Is(err, ErrBusy) {
		t.Fatalf("VerifyDummy saat semaphore penuh harus ErrBusy, dapat: %v", err)
	}
}

func TestHasherLoad50WorkersMeasurement(t *testing.T) {
	h := NewHasher(DefaultConcurrency, DefaultParams())
	ctx := context.Background()
	encoded, err := h.Hash(ctx, "kopi-susu-gula-aren")
	if err != nil {
		t.Fatalf("setup hash gagal: %v", err)
	}

	runtime.GC()
	var memBefore, memAfter runtime.MemStats
	runtime.ReadMemStats(&memBefore)

	const workers = 50
	var wg sync.WaitGroup
	var okCount, busyCount int64
	var totalLatencyNs int64

	startAll := time.Now()
	for i := 0; i < workers; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			t0 := time.Now()
			ok, vErr := h.Verify(ctx, "kopi-susu-gula-aren", encoded)
			atomic.AddInt64(&totalLatencyNs, time.Since(t0).Nanoseconds())
			if errors.Is(vErr, ErrBusy) {
				atomic.AddInt64(&busyCount, 1)
				return
			}
			if vErr != nil || !ok {
				t.Errorf("verify gagal: ok=%v err=%v", ok, vErr)
				return
			}
			atomic.AddInt64(&okCount, 1)
		}()
	}
	wg.Wait()
	elapsedAll := time.Since(startAll)
	runtime.ReadMemStats(&memAfter)

	if okCount == 0 {
		t.Fatalf("tidak ada worker yang berhasil verifikasi")
	}
	if busyCount == 0 {
		t.Logf("catatan: semua 50 worker lulus tanpa 503 (CPU cepat); ok=%d", okCount)
	}
	avgMs := float64(totalLatencyNs) / float64(workers) / 1e6
	allocMB := float64(memAfter.TotalAlloc-memBefore.TotalAlloc) / (1024 * 1024)
	heapInuseMB := float64(memAfter.HeapInuse) / (1024 * 1024)
	t.Logf("K4_LOAD_50_WORKERS: concurrency=%d ok=%d busy_503=%d total_wall=%v avg_req_ms=%.2f total_alloc_mb=%.1f heap_inuse_mb=%.1f",
		DefaultConcurrency, okCount, busyCount, elapsedAll.Round(time.Millisecond), avgMs, allocMB, heapInuseMB)
}
