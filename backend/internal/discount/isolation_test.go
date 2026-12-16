package discount

import (
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func TestDiscountIsolationBetweenStores(t *testing.T) {
	ctxA := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner", IsActive: true})
	ctxB := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 2, Role: "owner", IsActive: true})

	prodA := uuid.New()
	prodB := uuid.New()
	catB := uuid.New()
	discA := uuid.New()
	discB := uuid.New()

	st := &fakeStore{
		products: map[uuid.UUID]db.Product{
			prodA: {ID: prodA, StoreID: 1, Name: "Kopi A", Price: 20000, IsActive: true},
			prodB: {ID: prodB, StoreID: 2, Name: "Teh B", Price: 20000, IsActive: true},
		},
		cats: map[uuid.UUID]db.ProductCategory{
			catB: {ID: catB, StoreID: 2, Name: "Kategori B"},
		},
		discounts: []db.Discount{
			{
				ID: discA, StoreID: 1, Name: "Diskon A", IsActive: true,
				Type: "fixed", Value: 2000, Scope: "all", Trigger: "auto",
				StartsAt: pgtype.Timestamptz{Time: time.Now().Add(-time.Hour), Valid: true},
			},
			{
				ID: discB, StoreID: 2, Name: "Kupon Rahasia B", IsActive: true,
				Type: "fixed", Value: 5000, Scope: "all", Trigger: "coupon",
				CouponCode: pgtype.Text{String: "SECRETB", Valid: true}, ShowInPos: false,
				StartsAt: pgtype.Timestamptz{Time: time.Now().Add(-time.Hour), Valid: true},
			},
		},
	}
	svc := NewService(st, nil)

	// 1. Owner A hanya melihat diskon Toko A.
	listA, err := svc.ListDiscounts(ctxA, connect.NewRequest(&posv1.ListDiscountsRequest{}))
	if err != nil {
		t.Fatalf("ListDiscounts A err=%v", err)
	}
	if len(listA.Msg.Discounts) != 1 || listA.Msg.Discounts[0].Id != discA.String() {
		t.Fatalf("Owner A hanya boleh melihat diskon A, dapat %+v", listA.Msg.Discounts)
	}

	// 2. Owner A tidak bisa membuat diskon memakai product_id atau category_id milik Toko B.
	var cerr *connect.Error
	if _, err := svc.CreateDiscount(ctxA, connect.NewRequest(&posv1.CreateDiscountRequest{
		Name: "Silang Produk", IsActive: true, Type: posv1.DiscountType_FIXED, Value: 1000,
		Scope: posv1.DiscountScope_PRODUCTS, Trigger: posv1.DiscountTrigger_AUTO,
		ProductIds: []string{prodB.String()},
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("CreateDiscount dengan produk B harus NotFound, dapat %v", err)
	}
	if _, err := svc.CreateDiscount(ctxA, connect.NewRequest(&posv1.CreateDiscountRequest{
		Name: "Silang Kategori", IsActive: true, Type: posv1.DiscountType_FIXED, Value: 1000,
		Scope: posv1.DiscountScope_CATEGORIES, Trigger: posv1.DiscountTrigger_AUTO,
		CategoryIds: []string{catB.String()},
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("CreateDiscount dengan kategori B harus NotFound, dapat %v", err)
	}

	// 3. Owner A tidak bisa Update/SetActive/Delete diskon Toko B walau tahu ID-nya.
	if _, err := svc.UpdateDiscount(ctxA, connect.NewRequest(&posv1.UpdateDiscountRequest{
		Id: discB.String(), Name: "Hacked", IsActive: false,
		Type: posv1.DiscountType_FIXED, Value: 1000,
		Scope: posv1.DiscountScope_ALL, Trigger: posv1.DiscountTrigger_AUTO,
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("UpdateDiscount B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.SetDiscountActive(ctxA, connect.NewRequest(&posv1.SetDiscountActiveRequest{
		Id: discB.String(), IsActive: false,
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("SetDiscountActive B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.DeleteDiscount(ctxA, connect.NewRequest(&posv1.DeleteDiscountRequest{
		Id: discB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("DeleteDiscount B oleh A harus NotFound, dapat %v", err)
	}

	// 4. PreviewCart Toko A tidak bisa memakai produk Toko B maupun kupon rahasia Toko B.
	if _, err := svc.PreviewCart(ctxA, connect.NewRequest(&posv1.PreviewCartRequest{
		Items: []*posv1.SaleItemInput{{ProductId: prodB.String(), Qty: 1}},
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("PreviewCart A dengan produk B harus NotFound, dapat %v", err)
	}
	prevA, err := svc.PreviewCart(ctxA, connect.NewRequest(&posv1.PreviewCartRequest{
		Items:      []*posv1.SaleItemInput{{ProductId: prodA.String(), Qty: 1}},
		CouponCode: "SECRETB",
	}))
	if err != nil {
		t.Fatalf("PreviewCart A err=%v", err)
	}
	if prevA.Msg.AppliedDiscount != nil && prevA.Msg.AppliedDiscount.Id == discB.String() {
		t.Fatalf("Kupon Toko B tidak boleh berlaku di Toko A")
	}
	if prevA.Msg.CouponError == "" {
		t.Fatalf("Kupon Toko B harus ditolak dengan coupon_error di Toko A")
	}

	// 5. Pastikan Toko B tetap bisa memakai kuponnya sendiri.
	prevB, err := svc.PreviewCart(ctxB, connect.NewRequest(&posv1.PreviewCartRequest{
		Items:      []*posv1.SaleItemInput{{ProductId: prodB.String(), Qty: 1}},
		CouponCode: "SECRETB",
	}))
	if err != nil {
		t.Fatalf("PreviewCart B err=%v", err)
	}
	if prevB.Msg.AppliedDiscount == nil || prevB.Msg.AppliedDiscount.Id != discB.String() {
		t.Fatalf("Toko B seharusnya mendapat diskon B, dapat %+v", prevB.Msg.AppliedDiscount)
	}
}
