package discount

import (
	"fmt"
	"math"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
)

var wibZone = time.FixedZone("WIB", 7*3600)

type CartLine struct {
	ProductID  uuid.UUID
	CategoryID uuid.UUID
	UnitPrice  int64
	Qty        int64
}

type Rule struct {
	ID                uuid.UUID
	Name              string
	Description       string
	IsActive          bool
	Type              string // "percent" | "fixed"
	Value             int64
	MaxDiscountAmount *int64
	MinPurchaseAmount *int64
	Scope             string // "all" | "categories" | "products"
	Trigger           string // "auto" | "coupon"
	CouponCode        string
	ShowInPOS         bool
	UsageLimit        *int32
	UsedCount         int32
	StartsAt          time.Time
	EndsAt            *time.Time
	DaysOfWeek        int16 // bitmask Sen(1)..Min(64), 0 = semua hari
	TimeStart         string
	TimeEnd           string
	CategoryIDs       map[uuid.UUID]bool
	ProductIDs        map[uuid.UUID]bool
}

type Applied struct {
	ID         uuid.UUID
	Name       string
	Amount     int64
	CouponCode string
	IsCoupon   bool
}

type AvailableRule struct {
	Rule             Rule
	EstimatedAmount  int64
	Eligible         bool
	IneligibleReason string
	RemainingQuota   int32
	HasQuotaLimit    bool
}

type Result struct {
	Subtotal     int64
	Applied      *Applied
	Total        int64
	CouponError  string
	CouponNotice string
}

// CalculateDiscount menghitung subtotal, diskon terbaik, dan total bayar secara deterministik.
// Pembulatan tipe percent menggunakan math.Round (pembulatan standar ke Rupiah terdekat).
func CalculateDiscount(now time.Time, cart []CartLine, rules []Rule, couponCode string) Result {
	return CalculateDiscountWithSelection(now, cart, rules, couponCode, uuid.Nil)
}

// CalculateDiscountWithSelection menghitung diskon dengan dukungan pilihan promo toggle (selectedDiscountID)
// maupun kode kupon manual (couponCode).
func CalculateDiscountWithSelection(
	now time.Time,
	cart []CartLine,
	rules []Rule,
	couponCode string,
	selectedDiscountID uuid.UUID,
) Result {
	var subtotal int64
	for _, line := range cart {
		subtotal += line.UnitPrice * line.Qty
	}

	var bestAuto *Applied
	cleanCode := strings.ToUpper(strings.TrimSpace(couponCode))
	var matchedCouponRule *Rule
	var selectedRule *Rule

	for i := range rules {
		r := &rules[i]
		if r.Trigger == "coupon" {
			if selectedDiscountID != uuid.Nil && r.ID == selectedDiscountID {
				selectedRule = r
			}
			if cleanCode != "" && r.CouponCode != "" && strings.EqualFold(r.CouponCode, cleanCode) {
				matchedCouponRule = r
			}
			continue
		}
		if r.Trigger != "auto" {
			continue
		}
		amt, reason := evaluateRule(now, cart, r)
		if reason != "" || amt <= 0 {
			continue
		}
		if bestAuto == nil || amt > bestAuto.Amount {
			bestAuto = &Applied{
				ID:     r.ID,
				Name:   r.Name,
				Amount: amt,
			}
		}
	}

	var applied *Applied = bestAuto
	var couponErr string
	var couponNotice string

	if selectedDiscountID != uuid.Nil {
		if selectedRule == nil {
			couponErr = "Promo tidak ditemukan."
		} else if !selectedRule.ShowInPOS {
			couponErr = "Promo tidak tersedia di kasir."
		} else {
			amt, reason := evaluateRule(now, cart, selectedRule)
			if reason != "" {
				couponErr = reason
			} else if amt > 0 {
				if bestAuto != nil && bestAuto.Amount > amt {
					couponNotice = fmt.Sprintf(
						"Promo %q tidak dipakai karena diskon otomatis %q memberi potongan lebih besar.",
						selectedRule.Name,
						bestAuto.Name,
					)
				} else {
					applied = &Applied{
						ID:       selectedRule.ID,
						Name:     selectedRule.Name,
						Amount:   amt,
						IsCoupon: true,
					}
				}
			}
		}
	} else if cleanCode != "" {
		if matchedCouponRule == nil {
			couponErr = "Kode kupon tidak ditemukan."
		} else {
			amt, reason := evaluateRule(now, cart, matchedCouponRule)
			if reason != "" {
				couponErr = reason
			} else if amt > 0 {
				if bestAuto != nil && bestAuto.Amount > amt {
					couponNotice = fmt.Sprintf(
						"Kupon tidak dipakai karena diskon otomatis %q memberi potongan lebih besar.",
						bestAuto.Name,
					)
				} else {
					applied = &Applied{
						ID:         matchedCouponRule.ID,
						Name:       matchedCouponRule.Name,
						Amount:     amt,
						CouponCode: strings.ToUpper(matchedCouponRule.CouponCode),
						IsCoupon:   true,
					}
				}
			}
		}
	}

	var discountAmount int64
	if applied != nil {
		discountAmount = applied.Amount
		if discountAmount > subtotal {
			discountAmount = subtotal
			applied.Amount = discountAmount
		}
	}

	return Result{
		Subtotal:     subtotal,
		Applied:      applied,
		Total:        subtotal - discountAmount,
		CouponError:  couponErr,
		CouponNotice: couponNotice,
	}
}

// EvaluateAvailableDiscounts mengembalikan promo kupon show_in_pos yang lolos jadwal/aktif/kuota,
// beserta status kelayakan terhadap keranjang dan diskon otomatis terbaik.
func EvaluateAvailableDiscounts(now time.Time, cart []CartLine, rules []Rule) ([]AvailableRule, *Applied) {
	var bestAuto *Applied
	var available []AvailableRule

	for i := range rules {
		r := &rules[i]
		if r.Trigger == "auto" {
			amt, reason := evaluateRule(now, cart, r)
			if reason == "" && amt > 0 {
				if bestAuto == nil || amt > bestAuto.Amount {
					bestAuto = &Applied{
						ID:     r.ID,
						Name:   r.Name,
						Amount: amt,
					}
				}
			}
			continue
		}
		if r.Trigger != "coupon" || !r.ShowInPOS {
			continue
		}
		if !r.IsActive || now.Before(r.StartsAt) || (r.EndsAt != nil && now.After(*r.EndsAt)) {
			continue
		}
		if !matchesRecurringSchedule(now.In(wibZone), r.DaysOfWeek, r.TimeStart, r.TimeEnd) {
			continue
		}
		if r.UsageLimit != nil && r.UsedCount >= *r.UsageLimit {
			continue
		}

		item := AvailableRule{
			Rule: *r,
		}
		if r.UsageLimit != nil {
			item.HasQuotaLimit = true
			rem := *r.UsageLimit - r.UsedCount
			if rem < 0 {
				rem = 0
			}
			item.RemainingQuota = rem
		}

		eligibleSubtotal := eligibleCartSubtotal(cart, r)
		if eligibleSubtotal <= 0 {
			item.Eligible = false
			item.IneligibleReason = "Tidak ada item yang memenuhi"
		} else if r.MinPurchaseAmount != nil && eligibleSubtotal < *r.MinPurchaseAmount {
			item.Eligible = false
			item.IneligibleReason = fmt.Sprintf("Min. belanja Rp%s", formatIntDot(*r.MinPurchaseAmount))
		} else {
			amt, reason := computeAmount(eligibleSubtotal, r)
			if reason != "" || amt <= 0 {
				item.Eligible = false
				item.IneligibleReason = reason
			} else {
				item.Eligible = true
				item.EstimatedAmount = amt
			}
		}
		available = append(available, item)
	}
	return available, bestAuto
}

func formatIntDot(n int64) string {
	s := strconv.FormatInt(n, 10)
	if len(s) <= 3 {
		return s
	}
	var out []byte
	for i, c := range s {
		if i > 0 && (len(s)-i)%3 == 0 {
			out = append(out, '.')
		}
		out = append(out, byte(c))
	}
	return string(out)
}

func evaluateRule(now time.Time, cart []CartLine, r *Rule) (int64, string) {
	if !r.IsActive {
		return 0, "Kupon tidak aktif."
	}
	if now.Before(r.StartsAt) {
		return 0, "Kupon belum mulai berlaku."
	}
	if r.EndsAt != nil && now.After(*r.EndsAt) {
		return 0, "Kupon sudah berakhir."
	}
	if !matchesRecurringSchedule(now.In(wibZone), r.DaysOfWeek, r.TimeStart, r.TimeEnd) {
		return 0, "Kupon di luar hari atau jam berlaku."
	}
	if r.UsageLimit != nil && r.UsedCount >= *r.UsageLimit {
		return 0, "Kuota kupon sudah habis."
	}

	eligibleSubtotal := eligibleCartSubtotal(cart, r)
	if eligibleSubtotal <= 0 {
		return 0, "Tidak ada item yang memenuhi syarat kupon."
	}
	if r.MinPurchaseAmount != nil && eligibleSubtotal < *r.MinPurchaseAmount {
		return 0, fmt.Sprintf("Belum mencapai minimal belanja Rp%s.", formatIntDot(*r.MinPurchaseAmount))
	}

	return computeAmount(eligibleSubtotal, r)
}

func computeAmount(eligibleSubtotal int64, r *Rule) (int64, string) {
	var amount int64
	switch r.Type {
	case "percent":
		amount = int64(math.Round(float64(eligibleSubtotal) * float64(r.Value) / 100.0))
		if r.MaxDiscountAmount != nil && *r.MaxDiscountAmount > 0 && amount > *r.MaxDiscountAmount {
			amount = *r.MaxDiscountAmount
		}
	case "fixed":
		amount = r.Value
	default:
		return 0, "Tipe diskon tidak valid."
	}

	if amount > eligibleSubtotal {
		amount = eligibleSubtotal
	}
	if amount < 0 {
		amount = 0
	}
	return amount, ""
}

func eligibleCartSubtotal(cart []CartLine, r *Rule) int64 {
	var sum int64
	for _, line := range cart {
		lineTotal := line.UnitPrice * line.Qty
		switch r.Scope {
		case "all":
			sum += lineTotal
		case "categories":
			if line.CategoryID != uuid.Nil && r.CategoryIDs[line.CategoryID] {
				sum += lineTotal
			}
		case "products":
			if r.ProductIDs[line.ProductID] {
				sum += lineTotal
			}
		}
	}
	return sum
}

func weekdayBit(wd time.Weekday) int16 {
	// Senin = bit 0 .. Minggu = bit 6
	switch wd {
	case time.Monday:
		return 1 << 0
	case time.Tuesday:
		return 1 << 1
	case time.Wednesday:
		return 1 << 2
	case time.Thursday:
		return 1 << 3
	case time.Friday:
		return 1 << 4
	case time.Saturday:
		return 1 << 5
	case time.Sunday:
		return 1 << 6
	default:
		return 0
	}
}

func parseHHMM(s string) (int, bool) {
	parts := strings.Split(strings.TrimSpace(s), ":")
	if len(parts) != 2 {
		return 0, false
	}
	h, err1 := strconv.Atoi(parts[0])
	m, err2 := strconv.Atoi(parts[1])
	if err1 != nil || err2 != nil || h < 0 || h > 23 || m < 0 || m > 59 {
		return 0, false
	}
	return h*60 + m, true
}

func matchesRecurringSchedule(nowWIB time.Time, daysMask int16, timeStart, timeEnd string) bool {
	hasTime := strings.TrimSpace(timeStart) != "" && strings.TrimSpace(timeEnd) != ""
	if !hasTime {
		if daysMask == 0 {
			return true
		}
		return (daysMask & weekdayBit(nowWIB.Weekday())) != 0
	}

	startMin, ok1 := parseHHMM(timeStart)
	endMin, ok2 := parseHHMM(timeEnd)
	if !ok1 || !ok2 {
		return false
	}
	curMin := nowWIB.Hour()*60 + nowWIB.Minute()

	if startMin <= endMin {
		if daysMask != 0 && (daysMask&weekdayBit(nowWIB.Weekday())) == 0 {
			return false
		}
		return curMin >= startMin && curMin <= endMin
	}

	// Jendela melewati tengah malam (mis. 22:00 - 02:00):
	if curMin >= startMin {
		return daysMask == 0 || (daysMask&weekdayBit(nowWIB.Weekday())) != 0
	}
	if curMin <= endMin {
		yesterday := nowWIB.AddDate(0, 0, -1)
		return daysMask == 0 || (daysMask&weekdayBit(yesterday.Weekday())) != 0
	}
	return false
}
