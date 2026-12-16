package sale

import (
	"context"
	"errors"
	"strings"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"golang.org/x/crypto/bcrypt"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeRateLimiter struct {
	attempts map[string]int
}

func (f *fakeRateLimiter) IsLocked(_ context.Context, key string, limit int) (bool, error) {
	return f.attempts[key] >= limit, nil
}
func (f *fakeRateLimiter) IncrementAttempt(_ context.Context, key string, limit int, _ time.Duration) (int, bool, error) {
	if f.attempts == nil {
		f.attempts = map[string]int{}
	}
	f.attempts[key]++
	rem := limit - f.attempts[key]
	if rem < 0 {
		rem = 0
	}
	return rem, f.attempts[key] >= limit, nil
}
func (f *fakeRateLimiter) ResetAttempts(_ context.Context, key string) error {
	delete(f.attempts, key)
	return nil
}

type fakeVoidStore struct {
	pinHash       string
	windowMinutes int32
	sales         map[uuid.UUID]db.Sale
	movesBySale   map[uuid.UUID][]db.ListSaleStockMovementsRow
	stockQty      map[uuid.UUID]int32
	discounts     map[uuid.UUID]db.Discount
	ownerID       uuid.UUID
	audits        []db.InsertAuditLogParams
	stockLogs     []db.InsertStockMovementParams
}

func (f *fakeVoidStore) GetVoidSettings(_ context.Context, _ int32) (db.GetVoidSettingsRow, error) {
	return db.GetVoidSettingsRow{
		VoidPinHash:               f.pinHash,
		EmployeeVoidWindowMinutes: f.windowMinutes,
	}, nil
}
func (f *fakeVoidStore) UpdateVoidPinHash(_ context.Context, arg db.UpdateVoidPinHashParams) error {
	f.pinHash = arg.VoidPinHash.String
	return nil
}
func (f *fakeVoidStore) UpdateVoidWindowMinutes(_ context.Context, arg db.UpdateVoidWindowMinutesParams) (int32, error) {
	f.windowMinutes = arg.EmployeeVoidWindowMinutes
	return arg.EmployeeVoidWindowMinutes, nil
}
func (f *fakeVoidStore) GetSaleForUpdate(_ context.Context, arg db.GetSaleForUpdateParams) (db.Sale, error) {
	s, ok := f.sales[arg.ID]
	if !ok || (s.StoreID != 0 && s.StoreID != arg.StoreID) {
		return db.Sale{}, pgx.ErrNoRows
	}
	return s, nil
}
func (f *fakeVoidStore) MarkSaleVoided(_ context.Context, arg db.MarkSaleVoidedParams) (db.Sale, error) {
	s := f.sales[arg.ID]
	s.Status = "voided"
	s.VoidedAt = arg.VoidedAt
	s.VoidedBy = arg.VoidedBy
	s.AuthorizedBy = arg.AuthorizedBy
	s.VoidReasonCode = arg.VoidReasonCode
	s.VoidNote = arg.VoidNote
	s.RefundAmount = arg.RefundAmount
	s.RefundMethod = arg.RefundMethod
	f.sales[arg.ID] = s
	return s, nil
}
func (f *fakeVoidStore) ListSaleStockMovements(_ context.Context, arg db.ListSaleStockMovementsParams) ([]db.ListSaleStockMovementsRow, error) {
	return f.movesBySale[uuid.UUID(arg.ReferenceID.Bytes)], nil
}
func (f *fakeVoidStore) UpdateProductStockDelta(_ context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error) {
	f.stockQty[arg.ID] += arg.Delta
	return db.Product{ID: arg.ID, Name: "Kopi Susu", StockQuantity: f.stockQty[arg.ID]}, nil
}
func (f *fakeVoidStore) InsertStockMovement(_ context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error) {
	f.stockLogs = append(f.stockLogs, arg)
	return db.StockMovement{}, nil
}
func (f *fakeVoidStore) GetDiscount(_ context.Context, arg db.GetDiscountParams) (db.Discount, error) {
	d, ok := f.discounts[arg.ID]
	if !ok {
		return db.Discount{}, pgx.ErrNoRows
	}
	return d, nil
}
func (f *fakeVoidStore) DecrementDiscountUsage(_ context.Context, arg db.DecrementDiscountUsageParams) (db.Discount, error) {
	d := f.discounts[arg.ID]
	if d.UsedCount > 0 {
		d.UsedCount--
	}
	f.discounts[arg.ID] = d
	return d, nil
}
func (f *fakeVoidStore) GetStoreOwnerID(_ context.Context, _ int32) (uuid.UUID, error) {
	return f.ownerID, nil
}
func (f *fakeVoidStore) InsertAuditLog(_ context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error) {
	f.audits = append(f.audits, arg)
	return uuid.New(), nil
}

func TestVoidSaleRules(t *testing.T) {
	ownerID := uuid.New()
	cashierID := uuid.New()
	otherCashierID := uuid.New()
	prodID := uuid.New()
	discID := uuid.New()
	now := time.Date(2026, 12, 9, 10, 0, 0, 0, time.UTC)

	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: ownerID, StoreID: 1, Role: "owner", Name: "Owner"})
	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: cashierID, StoreID: 1, Role: "cashier", Name: "Kasir 1"})

	pinHashBytes, _ := bcrypt.GenerateFromPassword([]byte("123456"), bcrypt.MinCost)

	t.Run("owner void sukses mengembalikan stok, kupon, dan mencatat audit tanpa PIN", func(t *testing.T) {
		saleID := uuid.New()
		st := &fakeVoidStore{
			pinHash:       string(pinHashBytes),
			windowMinutes: 1440,
			ownerID:       ownerID,
			sales: map[uuid.UUID]db.Sale{
				saleID: {
					ID:            saleID,
					ReceiptNo:     "KSR1-001",
					Total:         25000,
					Status:        "paid",
					PaymentMethod: "cash",
					CashierID:     pgtype.UUID{Bytes: cashierID, Valid: true},
					DiscountID:    pgtype.UUID{Bytes: discID, Valid: true},
					CreatedAt:     pgtype.Timestamptz{Time: now.Add(-time.Hour), Valid: true},
				},
			},
			movesBySale: map[uuid.UUID][]db.ListSaleStockMovementsRow{
				saleID: {{ProductID: prodID, QuantityDelta: -2}},
			},
			stockQty:  map[uuid.UUID]int32{prodID: 3},
			discounts: map[uuid.UUID]db.Discount{discID: {ID: discID, Trigger: "coupon", UsedCount: 2}},
		}
		svc := &Service{vq: st, rl: &fakeRateLimiter{}, now: func() time.Time { return now }}

		res, err := svc.VoidSale(ownerCtx, connect.NewRequest(&posv1.VoidSaleRequest{
			SaleId:     saleID.String(),
			ReasonCode: "salah_input",
		}))
		if err != nil {
			t.Fatalf("VoidSale owner err=%v", err)
		}
		if res.Msg.Status != "voided" || !res.Msg.CouponRestored || st.stockQty[prodID] != 5 || st.discounts[discID].UsedCount != 1 {
			t.Fatalf("efek void tidak sesuai: res=%+v stock=%d used=%d", res.Msg, st.stockQty[prodID], st.discounts[discID].UsedCount)
		}
		if len(st.audits) != 1 || strings.Contains(string(st.audits[0].AfterData), "123456") {
			t.Fatalf("audit log salah: %+v", st.audits)
		}

		// Panggilan kedua harus FailedPrecondition dan tidak mengubah stok lagi.
		_, err2 := svc.VoidSale(ownerCtx, connect.NewRequest(&posv1.VoidSaleRequest{
			SaleId:     saleID.String(),
			ReasonCode: "salah_input",
		}))
		var cerr *connect.Error
		if !errors.As(err2, &cerr) || cerr.Code() != connect.CodeFailedPrecondition {
			t.Fatalf("void kedua seharusnya FailedPrecondition, dapat %v", err2)
		}
		if st.stockQty[prodID] != 5 {
			t.Fatalf("stok tidak boleh dikembalikan dua kali: %d", st.stockQty[prodID])
		}
	})

	t.Run("karyawan: tanpa PIN belum diatur, PIN salah 5x terkunci, transaksi orang lain, lewat waktu", func(t *testing.T) {
		saleOwn := uuid.New()
		saleOther := uuid.New()
		saleOld := uuid.New()
		st := &fakeVoidStore{
			pinHash:       "",
			windowMinutes: 60,
			ownerID:       ownerID,
			sales: map[uuid.UUID]db.Sale{
				saleOwn:   {ID: saleOwn, ReceiptNo: "K1", Total: 10000, Status: "paid", PaymentMethod: "cash", CashierID: pgtype.UUID{Bytes: cashierID, Valid: true}, CreatedAt: pgtype.Timestamptz{Time: now.Add(-10 * time.Minute), Valid: true}},
				saleOther: {ID: saleOther, ReceiptNo: "K2", Total: 10000, Status: "paid", PaymentMethod: "cash", CashierID: pgtype.UUID{Bytes: otherCashierID, Valid: true}, CreatedAt: pgtype.Timestamptz{Time: now.Add(-10 * time.Minute), Valid: true}},
				saleOld:   {ID: saleOld, ReceiptNo: "K3", Total: 10000, Status: "paid", PaymentMethod: "cash", CashierID: pgtype.UUID{Bytes: cashierID, Valid: true}, CreatedAt: pgtype.Timestamptz{Time: now.Add(-2 * time.Hour), Valid: true}},
			},
		}
		rl := &fakeRateLimiter{}
		svc := &Service{vq: st, rl: rl, now: func() time.Time { return now }}

		// Belum ada PIN
		_, err := svc.VoidSale(cashierCtx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: saleOwn.String(), ReasonCode: "salah_input", OwnerPin: "123456"}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeFailedPrecondition {
			t.Fatalf("belum ada PIN harus FailedPrecondition, dapat %v", err)
		}

		st.pinHash = string(pinHashBytes)
		// Void transaksi orang lain ditolak
		_, err = svc.VoidSale(cashierCtx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: saleOther.String(), ReasonCode: "salah_input", OwnerPin: "123456"}))
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("transaksi orang lain harus PermissionDenied, dapat %v", err)
		}

		// Lewat batas waktu ditolak
		_, err = svc.VoidSale(cashierCtx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: saleOld.String(), ReasonCode: "salah_input", OwnerPin: "123456"}))
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("lewat batas waktu harus PermissionDenied, dapat %v", err)
		}

		// PIN salah 5x -> terkunci ResourceExhausted
		for i := 1; i <= 4; i++ {
			_, err = svc.VoidSale(cashierCtx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: saleOwn.String(), ReasonCode: "salah_input", OwnerPin: "000000"}))
			if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
				t.Fatalf("percobaan salah %d harus PermissionDenied, dapat %v", i, err)
			}
		}
		_, err = svc.VoidSale(cashierCtx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: saleOwn.String(), ReasonCode: "salah_input", OwnerPin: "000000"}))
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeResourceExhausted {
			t.Fatalf("percobaan salah ke-5 harus ResourceExhausted, dapat %v", err)
		}
	})
}
