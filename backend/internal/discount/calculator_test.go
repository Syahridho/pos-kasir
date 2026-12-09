package discount

import (
	"testing"
	"time"

	"github.com/google/uuid"
)

func wibTime(year int, month time.Month, day, hour, min int) time.Time {
	return time.Date(year, month, day, hour, min, 0, 0, wibZone)
}

func TestCalculateDiscount(t *testing.T) {
	catDrink := uuid.New()
	catFood := uuid.New()
	prodCoffee := uuid.New()
	prodNasi := uuid.New()

	cart := []CartLine{
		{ProductID: prodCoffee, CategoryID: catDrink, UnitPrice: 18500, Qty: 1},
		{ProductID: prodNasi, CategoryID: catFood, UnitPrice: 25000, Qty: 1},
	}
	now := wibTime(2026, 12, 9, 15, 0) // Rabu 15:00 WIB

	t.Run("percent dengan pembulatan dan plafon", func(t *testing.T) {
		maxAmt := int64(3000)
		rules := []Rule{{
			ID:                uuid.New(),
			Name:              "Diskon 10%",
			IsActive:          true,
			Type:              "percent",
			Value:             10,
			MaxDiscountAmount: &maxAmt,
			Scope:             "all",
			Trigger:           "auto",
			StartsAt:          now.Add(-time.Hour),
		}}
		// subtotal = 43500 -> 10% = 4350 -> capped 3000
		res := CalculateDiscount(now, cart, rules, "")
		if res.Subtotal != 43500 || res.Applied == nil || res.Applied.Amount != 3000 || res.Total != 40500 {
			t.Fatalf("hasil salah: %+v", res)
		}
	})

	t.Run("percent pembulatan half-up ke Rupiah", func(t *testing.T) {
		rules := []Rule{{
			ID:       uuid.New(),
			Name:     "Diskon 10%",
			IsActive: true,
			Type:     "percent",
			Value:    10,
			Scope:    "all",
			Trigger:  "auto",
			StartsAt: now.Add(-time.Hour),
		}}
		// 155 * 10% = 15.5 -> math.Round = 16
		res := CalculateDiscount(now, []CartLine{{ProductID: prodCoffee, UnitPrice: 155, Qty: 1}}, rules, "")
		if res.Applied == nil || res.Applied.Amount != 16 {
			t.Fatalf("pembulatan salah: %+v", res.Applied)
		}
	})

	t.Run("cakupan kategori hanya memotong item yang cocok", func(t *testing.T) {
		rules := []Rule{{
			ID:          uuid.New(),
			Name:        "Promo Minuman 20%",
			IsActive:    true,
			Type:        "percent",
			Value:       20,
			Scope:       "categories",
			Trigger:     "auto",
			StartsAt:    now.Add(-time.Hour),
			CategoryIDs: map[uuid.UUID]bool{catDrink: true},
		}}
		// 20% dari 18500 = 3700
		res := CalculateDiscount(now, cart, rules, "")
		if res.Applied == nil || res.Applied.Amount != 3700 || res.Total != 43500-3700 {
			t.Fatalf("cakupan kategori salah: %+v", res)
		}
	})

	t.Run("potongan fixed tidak melebihi subtotal eligible", func(t *testing.T) {
		rules := []Rule{{
			ID:         uuid.New(),
			Name:       "Potongan 50rb",
			IsActive:   true,
			Type:       "fixed",
			Value:      50000,
			Scope:      "products",
			Trigger:    "auto",
			StartsAt:   now.Add(-time.Hour),
			ProductIDs: map[uuid.UUID]bool{prodCoffee: true},
		}}
		res := CalculateDiscount(now, cart, rules, "")
		if res.Applied == nil || res.Applied.Amount != 18500 {
			t.Fatalf("potongan tidak boleh melebihi subtotal item: %+v", res)
		}
	})

	t.Run("jadwal tanggal sebelum mulai dan sesudah berakhir", func(t *testing.T) {
		end := now.Add(time.Hour)
		rules := []Rule{{
			ID:         uuid.New(),
			Name:       "Kupon",
			IsActive:   true,
			Type:       "fixed",
			Value:      5000,
			Scope:      "all",
			Trigger:    "coupon",
			CouponCode: "HEMAT5K",
			StartsAt:   now,
			EndsAt:     &end,
		}}
		if res := CalculateDiscount(now.Add(-time.Minute), cart, rules, "HEMAT5K"); res.CouponError == "" {
			t.Fatal("sebelum starts_at seharusnya ditolak")
		}
		if res := CalculateDiscount(now, cart, rules, "HEMAT5K"); res.Applied == nil || res.CouponError != "" {
			t.Fatalf("tepat starts_at seharusnya berlaku: %+v", res)
		}
		if res := CalculateDiscount(end, cart, rules, "HEMAT5K"); res.Applied == nil || res.CouponError != "" {
			t.Fatalf("tepat ends_at seharusnya berlaku: %+v", res)
		}
		if res := CalculateDiscount(end.Add(time.Minute), cart, rules, "HEMAT5K"); res.CouponError == "" {
			t.Fatal("setelah ends_at seharusnya ditolak")
		}
	})

	t.Run("jadwal berulang lewat tengah malam 22:00-02:00", func(t *testing.T) {
		// Jumat (bit 4 = 16), 22:00 - 02:00 -> berlaku Jumat 23:00 dan Sabtu 01:00
		rules := []Rule{{
			ID:         uuid.New(),
			Name:       "Midnight",
			IsActive:   true,
			Type:       "fixed",
			Value:      5000,
			Scope:      "all",
			Trigger:    "auto",
			StartsAt:   wibTime(2026, 12, 1, 0, 0),
			DaysOfWeek: 1 << 4, // Jumat
			TimeStart:  "22:00",
			TimeEnd:    "02:00",
		}}
		fri23 := wibTime(2026, 12, 11, 23, 0) // Jumat
		sat01 := wibTime(2026, 12, 12, 1, 0)  // Sabtu dini hari
		sat03 := wibTime(2026, 12, 12, 3, 0)  // Sabtu 03:00 -> di luar
		if res := CalculateDiscount(fri23, cart, rules, ""); res.Applied == nil {
			t.Fatal("Jumat 23:00 seharusnya berlaku")
		}
		if res := CalculateDiscount(sat01, cart, rules, ""); res.Applied == nil {
			t.Fatal("Sabtu 01:00 (kelanjutan Jumat) seharusnya berlaku")
		}
		if res := CalculateDiscount(sat03, cart, rules, ""); res.Applied != nil {
			t.Fatal("Sabtu 03:00 tidak boleh berlaku")
		}
	})

	t.Run("pilih potongan terbesar antara auto dan kupon", func(t *testing.T) {
		rules := []Rule{
			{
				ID:       uuid.New(),
				Name:     "Auto 10rb",
				IsActive: true,
				Type:     "fixed",
				Value:    10000,
				Scope:    "all",
				Trigger:  "auto",
				StartsAt: now.Add(-time.Hour),
			},
			{
				ID:         uuid.New(),
				Name:       "Kupon 5rb",
				IsActive:   true,
				Type:       "fixed",
				Value:      5000,
				Scope:      "all",
				Trigger:    "coupon",
				CouponCode: "HEMAT5K",
				StartsAt:   now.Add(-time.Hour),
			},
		}
		res := CalculateDiscount(now, cart, rules, "HEMAT5K")
		if res.Applied == nil || res.Applied.Amount != 10000 || res.CouponNotice == "" {
			t.Fatalf("seharusnya memilih auto 10rb + beri notice: %+v", res)
		}
	})

	t.Run("EvaluateAvailableDiscounts memfilter show_in_pos, jadwal, kuota, dan kelayakan", func(t *testing.T) {
		min100k := int64(100000)
		limit2 := int32(2)
		showID := uuid.New()
		ineligibleID := uuid.New()
		rules := []Rule{
			{
				ID:        showID,
				Name:      "Promo Tampil",
				IsActive:  true,
				Type:      "fixed",
				Value:     5000,
				Scope:     "all",
				Trigger:   "coupon",
				ShowInPOS: true,
				StartsAt:  now.Add(-time.Hour),
			},
			{
				ID:                ineligibleID,
				Name:              "Min 100rb",
				IsActive:          true,
				Type:              "fixed",
				Value:             10000,
				MinPurchaseAmount: &min100k,
				Scope:             "all",
				Trigger:           "coupon",
				ShowInPOS:         true,
				StartsAt:          now.Add(-time.Hour),
			},
			{
				ID:         uuid.New(),
				Name:       "Kupon Rahasia",
				IsActive:   true,
				Type:       "fixed",
				Value:      5000,
				Scope:      "all",
				Trigger:    "coupon",
				CouponCode: "VIP10",
				ShowInPOS:  false,
				StartsAt:   now.Add(-time.Hour),
			},
			{
				ID:         uuid.New(),
				Name:       "Kuota Habis",
				IsActive:   true,
				Type:       "fixed",
				Value:      5000,
				Scope:      "all",
				Trigger:    "coupon",
				ShowInPOS:  true,
				UsageLimit: &limit2,
				UsedCount:  2,
				StartsAt:   now.Add(-time.Hour),
			},
			{
				ID:        uuid.New(),
				Name:      "Nonaktif",
				IsActive:  false,
				Type:      "fixed",
				Value:     5000,
				Scope:     "all",
				Trigger:   "coupon",
				ShowInPOS: true,
				StartsAt:  now.Add(-time.Hour),
			},
		}

		avail, _ := EvaluateAvailableDiscounts(now, cart, rules)
		if len(avail) != 2 {
			t.Fatalf("expected 2 available promos, got %d", len(avail))
		}
		if avail[0].Rule.ID != showID || !avail[0].Eligible || avail[0].EstimatedAmount != 5000 {
			t.Fatalf("promo pertama salah: %+v", avail[0])
		}
		if avail[1].Rule.ID != ineligibleID || avail[1].Eligible || avail[1].IneligibleReason != "Min. belanja Rp100.000" {
			t.Fatalf("promo kedua salah: %+v", avail[1])
		}
	})

	t.Run("CalculateDiscountWithSelection memilih promo via id tanpa bocorkan kode", func(t *testing.T) {
		promoID := uuid.New()
		rules := []Rule{
			{
				ID:         promoID,
				Name:       "Hemat Toggle",
				IsActive:   true,
				Type:       "fixed",
				Value:      5000,
				Scope:      "all",
				Trigger:    "coupon",
				CouponCode: "RAHASIA",
				ShowInPOS:  true,
				StartsAt:   now.Add(-time.Hour),
			},
		}
		res := CalculateDiscountWithSelection(now, cart, rules, "", promoID)
		if res.Applied == nil || res.Applied.Amount != 5000 || !res.Applied.IsCoupon || res.Applied.CouponCode != "" {
			t.Fatalf("hasil seleksi promo salah: %+v", res)
		}
	})
}
