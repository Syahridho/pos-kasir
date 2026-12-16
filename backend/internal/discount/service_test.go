package discount

import (
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeStore struct {
	discounts []db.Discount
	products  map[uuid.UUID]db.Product
	cats      map[uuid.UUID]db.ProductCategory
	createErr error
}

func (f *fakeStore) ListDiscounts(_ context.Context, storeID int32) ([]db.Discount, error) {
	var out []db.Discount
	for _, d := range f.discounts {
		if d.StoreID == 0 || d.StoreID == storeID {
			out = append(out, d)
		}
	}
	return out, nil
}
func (f *fakeStore) ListActiveDiscounts(_ context.Context, storeID int32) ([]db.Discount, error) {
	var out []db.Discount
	for _, d := range f.discounts {
		if (d.StoreID == 0 || d.StoreID == storeID) && d.IsActive {
			out = append(out, d)
		}
	}
	return out, nil
}
func (f *fakeStore) GetDiscount(_ context.Context, arg db.GetDiscountParams) (db.Discount, error) {
	for _, d := range f.discounts {
		if d.ID == arg.ID && (d.StoreID == 0 || d.StoreID == arg.StoreID) {
			return d, nil
		}
	}
	return db.Discount{}, pgx.ErrNoRows
}
func (f *fakeStore) CreateDiscount(_ context.Context, arg db.CreateDiscountParams) (db.Discount, error) {
	if f.createErr != nil {
		return db.Discount{}, f.createErr
	}
	d := db.Discount{
		ID:                uuid.New(),
		StoreID:           arg.StoreID,
		Name:              arg.Name,
		Description:       arg.Description,
		IsActive:          arg.IsActive,
		Type:              arg.Type,
		Value:             arg.Value,
		MaxDiscountAmount: arg.MaxDiscountAmount,
		MinPurchaseAmount: arg.MinPurchaseAmount,
		Scope:             arg.Scope,
		Trigger:           arg.Trigger,
		CouponCode:        arg.CouponCode,
		ShowInPos:         arg.ShowInPos,
		UsageLimit:        arg.UsageLimit,
		StartsAt:          arg.StartsAt,
		EndsAt:            arg.EndsAt,
		DaysOfWeek:        arg.DaysOfWeek,
		TimeStart:         arg.TimeStart,
		TimeEnd:           arg.TimeEnd,
		CreatedAt:         pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}
	f.discounts = append(f.discounts, d)
	return d, nil
}
func (f *fakeStore) UpdateDiscount(_ context.Context, arg db.UpdateDiscountParams) (db.Discount, error) {
	for i, d := range f.discounts {
		if d.ID == arg.ID && (d.StoreID == 0 || d.StoreID == arg.StoreID) {
			f.discounts[i].Name = arg.Name
			return f.discounts[i], nil
		}
	}
	return db.Discount{}, pgx.ErrNoRows
}
func (f *fakeStore) SetDiscountActive(_ context.Context, arg db.SetDiscountActiveParams) (db.Discount, error) {
	for i, d := range f.discounts {
		if d.ID == arg.ID && (d.StoreID == 0 || d.StoreID == arg.StoreID) {
			f.discounts[i].IsActive = arg.IsActive
			return f.discounts[i], nil
		}
	}
	return db.Discount{}, pgx.ErrNoRows
}
func (f *fakeStore) SoftDeleteDiscount(_ context.Context, arg db.SoftDeleteDiscountParams) (db.Discount, error) {
	for _, d := range f.discounts {
		if d.ID == arg.ID && (d.StoreID == 0 || d.StoreID == arg.StoreID) {
			return d, nil
		}
	}
	return db.Discount{}, pgx.ErrNoRows
}
func (f *fakeStore) ListDiscountCategoryIDs(_ context.Context, _ db.ListDiscountCategoryIDsParams) ([]uuid.UUID, error) {
	return nil, nil
}
func (f *fakeStore) ListAllDiscountCategories(_ context.Context, _ int32) ([]db.DiscountCategory, error) {
	return nil, nil
}
func (f *fakeStore) ClearDiscountCategories(_ context.Context, _ db.ClearDiscountCategoriesParams) error {
	return nil
}
func (f *fakeStore) AddDiscountCategory(_ context.Context, _ db.AddDiscountCategoryParams) error {
	return nil
}
func (f *fakeStore) ListDiscountProductIDs(_ context.Context, _ db.ListDiscountProductIDsParams) ([]uuid.UUID, error) {
	return nil, nil
}
func (f *fakeStore) ListAllDiscountProducts(_ context.Context, _ int32) ([]db.DiscountProduct, error) {
	return nil, nil
}
func (f *fakeStore) ClearDiscountProducts(_ context.Context, _ db.ClearDiscountProductsParams) error {
	return nil
}
func (f *fakeStore) AddDiscountProduct(_ context.Context, _ db.AddDiscountProductParams) error {
	return nil
}
func (f *fakeStore) GetProductAnyStatus(_ context.Context, arg db.GetProductAnyStatusParams) (db.Product, error) {
	if p, ok := f.products[arg.ID]; ok && (p.StoreID == 0 || p.StoreID == arg.StoreID) {
		return p, nil
	}
	return db.Product{}, pgx.ErrNoRows
}
func (f *fakeStore) GetProductCategory(_ context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error) {
	if c, ok := f.cats[arg.ID]; ok && (c.StoreID == 0 || c.StoreID == arg.StoreID) {
		return c, nil
	}
	return db.ProductCategory{}, pgx.ErrNoRows
}

func TestDiscountServiceRBACAndValidation(t *testing.T) {
	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner"})
	pid := uuid.New()

	store := &fakeStore{
		products: map[uuid.UUID]db.Product{
			pid: {ID: pid, Name: "Kopi", Price: 20000, IsActive: true},
		},
	}
	svc := NewService(store, nil)

	t.Run("karyawan ditolak Create/SetActive/Delete/List", func(t *testing.T) {
		var cerr *connect.Error
		if _, err := svc.ListDiscounts(cashierCtx, connect.NewRequest(&posv1.ListDiscountsRequest{})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("ListDiscounts cashier err=%v", err)
		}
		if _, err := svc.CreateDiscount(cashierCtx, connect.NewRequest(&posv1.CreateDiscountRequest{Name: "X"})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("CreateDiscount cashier err=%v", err)
		}
		if _, err := svc.SetDiscountActive(cashierCtx, connect.NewRequest(&posv1.SetDiscountActiveRequest{Id: uuid.NewString()})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("SetDiscountActive cashier err=%v", err)
		}
		if _, err := svc.DeleteDiscount(cashierCtx, connect.NewRequest(&posv1.DeleteDiscountRequest{Id: uuid.NewString()})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("DeleteDiscount cashier err=%v", err)
		}
	})

	t.Run("kupon duplikat ditolak AlreadyExists", func(t *testing.T) {
		dupStore := &fakeStore{createErr: &pgconn.PgError{Code: "23505"}}
		dupSvc := NewService(dupStore, nil)
		_, err := dupSvc.CreateDiscount(ownerCtx, connect.NewRequest(&posv1.CreateDiscountRequest{
			Name:       "Kupon",
			IsActive:   true,
			Type:       posv1.DiscountType_FIXED,
			Value:      5000,
			Scope:      posv1.DiscountScope_ALL,
			Trigger:    posv1.DiscountTrigger_COUPON,
			CouponCode: "HEMAT5K",
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeAlreadyExists {
			t.Fatalf("err=%v, mau AlreadyExists", err)
		}
	})

	t.Run("PreviewCart boleh dipanggil karyawan", func(t *testing.T) {
		_, err := svc.CreateDiscount(ownerCtx, connect.NewRequest(&posv1.CreateDiscountRequest{
			Name:       "Promo 5rb",
			IsActive:   true,
			Type:       posv1.DiscountType_FIXED,
			Value:      5000,
			Scope:      posv1.DiscountScope_ALL,
			Trigger:    posv1.DiscountTrigger_COUPON,
			CouponCode: "HEMAT5K",
			StartsAt:   time.Now().Add(-time.Hour).UTC().Format(time.RFC3339),
		}))
		if err != nil {
			t.Fatalf("CreateDiscount err=%v", err)
		}
		res, err := svc.PreviewCart(cashierCtx, connect.NewRequest(&posv1.PreviewCartRequest{
			Items:      []*posv1.SaleItemInput{{ProductId: pid.String(), Qty: 2}},
			CouponCode: "hemat5k",
		}))
		if err != nil {
			t.Fatalf("PreviewCart err=%v", err)
		}
		if res.Msg.Subtotal != 40000 || res.Msg.Total != 35000 || res.Msg.AppliedDiscount.CouponCode != "HEMAT5K" {
			t.Fatalf("PreviewCart salah: %+v", res.Msg)
		}
	})

	t.Run("kupon show_in_pos=true boleh tanpa kode; show_in_pos=false wajib kode", func(t *testing.T) {
		_, err := svc.CreateDiscount(ownerCtx, connect.NewRequest(&posv1.CreateDiscountRequest{
			Name:      "Toggle Tanpa Kode",
			IsActive:  true,
			Type:      posv1.DiscountType_FIXED,
			Value:     3000,
			Scope:     posv1.DiscountScope_ALL,
			Trigger:   posv1.DiscountTrigger_COUPON,
			ShowInPos: true,
			StartsAt:  time.Now().Add(-time.Hour).UTC().Format(time.RFC3339),
		}))
		if err != nil {
			t.Fatalf("seharusnya boleh tanpa kode saat show_in_pos=true: %v", err)
		}

		_, err = svc.CreateDiscount(ownerCtx, connect.NewRequest(&posv1.CreateDiscountRequest{
			Name:      "Rahasia Tanpa Kode",
			IsActive:  true,
			Type:      posv1.DiscountType_FIXED,
			Value:     3000,
			Scope:     posv1.DiscountScope_ALL,
			Trigger:   posv1.DiscountTrigger_COUPON,
			ShowInPos: false,
			StartsAt:  time.Now().Add(-time.Hour).UTC().Format(time.RFC3339),
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeInvalidArgument {
			t.Fatalf("seharusnya ditolak InvalidArgument, dapat: %v", err)
		}
	})

	t.Run("PreviewCart tolak jika selected_discount_id dan coupon_code diisi bersamaan", func(t *testing.T) {
		_, err := svc.PreviewCart(cashierCtx, connect.NewRequest(&posv1.PreviewCartRequest{
			Items:              []*posv1.SaleItemInput{{ProductId: pid.String(), Qty: 1}},
			CouponCode:         "HEMAT5K",
			SelectedDiscountId: uuid.NewString(),
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeInvalidArgument {
			t.Fatalf("err=%v, mau InvalidArgument", err)
		}
	})

	t.Run("ListAvailableDiscounts boleh dipanggil karyawan dan GetDiscountUsageAudit ditolak", func(t *testing.T) {
		res, err := svc.ListAvailableDiscounts(cashierCtx, connect.NewRequest(&posv1.ListAvailableDiscountsRequest{
			Items: []*posv1.SaleItemInput{{ProductId: pid.String(), Qty: 1}},
		}))
		if err != nil {
			t.Fatalf("ListAvailableDiscounts err=%v", err)
		}
		if len(res.Msg.Discounts) == 0 {
			t.Fatalf("expected at least 1 available discount")
		}

		_, err = svc.GetDiscountUsageAudit(cashierCtx, connect.NewRequest(&posv1.GetDiscountUsageAuditRequest{}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("GetDiscountUsageAudit cashier err=%v, mau PermissionDenied", err)
		}
	})
}
