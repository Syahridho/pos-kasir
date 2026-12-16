package product

import (
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeStore struct {
	categories []db.ProductCategory
	products   []db.Product
	movements  []db.StockMovement
	seeded     bool
}

func (f *fakeStore) CreateProduct(_ context.Context, arg db.CreateProductParams) (db.Product, error) {
	p := db.Product{
		ID:         uuid.New(),
		StoreID:    arg.StoreID,
		Name:       arg.Name,
		Price:      arg.Price,
		ImageUrl:   arg.ImageUrl,
		CategoryID: arg.CategoryID,
		IsActive:   true,
	}
	f.products = append(f.products, p)
	return p, nil
}

func (f *fakeStore) ListProducts(_ context.Context, storeID int32) ([]db.Product, error) {
	var out []db.Product
	for _, p := range f.products {
		if p.StoreID == 0 || p.StoreID == storeID {
			out = append(out, p)
		}
	}
	return out, nil
}

func (f *fakeStore) ListProductCategories(_ context.Context, storeID int32) ([]db.ProductCategory, error) {
	var out []db.ProductCategory
	for _, c := range f.categories {
		if c.StoreID == 0 || c.StoreID == storeID {
			out = append(out, c)
		}
	}
	return out, nil
}

func (f *fakeStore) GetProductCategory(_ context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error) {
	for _, c := range f.categories {
		if c.ID == arg.ID && (c.StoreID == 0 || c.StoreID == arg.StoreID) {
			return c, nil
		}
	}
	return db.ProductCategory{}, pgx.ErrNoRows
}

func (f *fakeStore) SeedDefaultProductCategories(_ context.Context, storeID int32) error {
	f.seeded = true
	f.categories = append(f.categories,
		db.ProductCategory{ID: uuid.New(), StoreID: storeID, Name: "Makanan", SortOrder: 1},
		db.ProductCategory{ID: uuid.New(), StoreID: storeID, Name: "Minuman", SortOrder: 2},
		db.ProductCategory{ID: uuid.New(), StoreID: storeID, Name: "Camilan", SortOrder: 3},
	)
	return nil
}

func (f *fakeStore) GetProductForUpdate(_ context.Context, arg db.GetProductForUpdateParams) (db.Product, error) {
	for _, p := range f.products {
		if p.ID == arg.ID && (p.StoreID == 0 || p.StoreID == arg.StoreID) {
			return p, nil
		}
	}
	return db.Product{}, pgx.ErrNoRows
}

func (f *fakeStore) UpdateProductStockDelta(_ context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error) {
	for i, p := range f.products {
		if p.ID == arg.ID && (p.StoreID == 0 || p.StoreID == arg.StoreID) {
			if p.StockQuantity+arg.Delta < 0 {
				return db.Product{}, pgx.ErrNoRows
			}
			f.products[i].StockQuantity += arg.Delta
			return f.products[i], nil
		}
	}
	return db.Product{}, pgx.ErrNoRows
}

func (f *fakeStore) SetProductStockAbsolute(_ context.Context, arg db.SetProductStockAbsoluteParams) (db.Product, error) {
	for i, p := range f.products {
		if p.ID == arg.ID && (p.StoreID == 0 || p.StoreID == arg.StoreID) {
			f.products[i].StockQuantity = arg.StockQuantity
			return f.products[i], nil
		}
	}
	return db.Product{}, pgx.ErrNoRows
}

func (f *fakeStore) UpdateProductStockSettings(_ context.Context, arg db.UpdateProductStockSettingsParams) (db.Product, error) {
	for i, p := range f.products {
		if p.ID == arg.ID && (p.StoreID == 0 || p.StoreID == arg.StoreID) {
			f.products[i].TrackStock = arg.TrackStock
			f.products[i].LowStockThreshold = arg.LowStockThreshold
			return f.products[i], nil
		}
	}
	return db.Product{}, pgx.ErrNoRows
}

func (f *fakeStore) InsertStockMovement(_ context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error) {
	m := db.StockMovement{
		ID:            uuid.New(),
		StoreID:       arg.StoreID,
		ProductID:     arg.ProductID,
		Type:          arg.Type,
		QuantityDelta: arg.QuantityDelta,
		QuantityAfter: arg.QuantityAfter,
		Note:          arg.Note,
		ReferenceID:   arg.ReferenceID,
		CreatedBy:     arg.CreatedBy,
		CreatedAt:     pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}
	f.movements = append(f.movements, m)
	return m, nil
}

func (f *fakeStore) ListStockMovements(_ context.Context, arg db.ListStockMovementsParams) ([]db.ListStockMovementsRow, error) {
	var out []db.ListStockMovementsRow
	for i := len(f.movements) - 1; i >= 0; i-- {
		m := f.movements[i]
		if m.ProductID == arg.ProductID && (m.StoreID == 0 || m.StoreID == arg.StoreID) {
			out = append(out, db.ListStockMovementsRow{
				ID:            m.ID,
				ProductID:     m.ProductID,
				Type:          m.Type,
				QuantityDelta: m.QuantityDelta,
				QuantityAfter: m.QuantityAfter,
				Note:          m.Note,
				ReferenceID:   m.ReferenceID,
				CreatedAt:     m.CreatedAt,
				CreatedByName: "Owner",
			})
		}
	}
	return out, nil
}

func ownerCtx() context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner", IsActive: true})
}

func cashierCtx() context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier", IsActive: true})
}

func TestCreateProductWithCategory(t *testing.T) {
	catID := uuid.New()
	store := &fakeStore{
		categories: []db.ProductCategory{{ID: catID, Name: "Minuman", SortOrder: 2}},
	}
	svc := NewService(store)

	t.Run("karyawan ditolak membuat produk", func(t *testing.T) {
		_, err := svc.CreateProduct(cashierCtx(), connect.NewRequest(&posv1.CreateProductRequest{
			Name:       "Es Teh",
			Price:      5000,
			CategoryId: catID.String(),
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("err = %v, mau PermissionDenied", err)
		}
	})

	t.Run("category_id tidak ditemukan ditolak", func(t *testing.T) {
		_, err := svc.CreateProduct(ownerCtx(), connect.NewRequest(&posv1.CreateProductRequest{
			Name:       "Es Teh",
			Price:      5000,
			CategoryId: uuid.NewString(),
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
			t.Fatalf("err = %v, mau NotFound", err)
		}
	})

	t.Run("category_id tidak valid ditolak", func(t *testing.T) {
		_, err := svc.CreateProduct(ownerCtx(), connect.NewRequest(&posv1.CreateProductRequest{
			Name:       "Es Teh",
			Price:      5000,
			CategoryId: "bukan-uuid",
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeInvalidArgument {
			t.Fatalf("err = %v, mau InvalidArgument", err)
		}
	})

	t.Run("owner berhasil membuat produk dengan kategori", func(t *testing.T) {
		res, err := svc.CreateProduct(ownerCtx(), connect.NewRequest(&posv1.CreateProductRequest{
			Name:       "Es Teh",
			Price:      5000,
			CategoryId: catID.String(),
		}))
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		if res.Msg.Product.CategoryId != catID.String() {
			t.Fatalf("category_id = %q, mau %q", res.Msg.Product.CategoryId, catID.String())
		}
	})
}

func TestListProductCategoriesSeedsDefaults(t *testing.T) {
	store := &fakeStore{}
	svc := NewService(store)

	res, err := svc.ListProductCategories(cashierCtx(), connect.NewRequest(&posv1.ListProductCategoriesRequest{}))
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if !store.seeded || len(res.Msg.Categories) != 3 {
		t.Fatalf("seeded=%v len=%d, mau 3", store.seeded, len(res.Msg.Categories))
	}
}

func TestStockManagementAndRBAC(t *testing.T) {
	pid := uuid.New()
	store := &fakeStore{
		products: []db.Product{{
			ID:                pid,
			Name:              "Kopi Susu",
			Price:             18000,
			IsActive:          true,
			TrackStock:        false,
			StockQuantity:     0,
			LowStockThreshold: 5,
		}},
	}
	svc := NewService(store)

	t.Run("karyawan ditolak AddStock dan AdjustStock", func(t *testing.T) {
		_, err := svc.AddStock(cashierCtx(), connect.NewRequest(&posv1.AddStockRequest{
			ProductId: pid.String(),
			Quantity:  5,
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("AddStock cashier: err=%v, mau PermissionDenied", err)
		}

		_, err = svc.AdjustStock(cashierCtx(), connect.NewRequest(&posv1.AdjustStockRequest{
			ProductId:   pid.String(),
			NewQuantity: 5,
			Note:        "opname",
		}))
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("AdjustStock cashier: err=%v, mau PermissionDenied", err)
		}
	})

	t.Run("aktifkan track_stock dengan stok awal lalu AddStock dan AdjustStock", func(t *testing.T) {
		setRes, err := svc.UpdateStockSettings(ownerCtx(), connect.NewRequest(&posv1.UpdateStockSettingsRequest{
			ProductId:         pid.String(),
			TrackStock:        true,
			LowStockThreshold: 3,
			InitialStock:      5,
		}))
		if err != nil {
			t.Fatalf("UpdateStockSettings err = %v", err)
		}
		if !setRes.Msg.Product.TrackStock || setRes.Msg.Product.StockQuantity != 5 {
			t.Fatalf("settings/stock salah: %+v", setRes.Msg.Product)
		}

		addRes, err := svc.AddStock(ownerCtx(), connect.NewRequest(&posv1.AddStockRequest{
			ProductId: pid.String(),
			Quantity:  10,
			Note:      "Kulakan pagi",
		}))
		if err != nil {
			t.Fatalf("AddStock err = %v", err)
		}
		if addRes.Msg.Product.StockQuantity != 15 || addRes.Msg.Movement.QuantityDelta != 10 {
			t.Fatalf("addRes salah: %+v", addRes.Msg)
		}

		adjRes, err := svc.AdjustStock(ownerCtx(), connect.NewRequest(&posv1.AdjustStockRequest{
			ProductId:   pid.String(),
			NewQuantity: 12,
			Note:        "Selisih opname",
		}))
		if err != nil {
			t.Fatalf("AdjustStock err = %v", err)
		}
		if adjRes.Msg.Product.StockQuantity != 12 || adjRes.Msg.Movement.QuantityDelta != -3 {
			t.Fatalf("adjRes salah: %+v", adjRes.Msg)
		}

		histRes, err := svc.ListStockMovements(ownerCtx(), connect.NewRequest(&posv1.ListStockMovementsRequest{
			ProductId: pid.String(),
		}))
		if err != nil || len(histRes.Msg.Movements) != 3 {
			t.Fatalf("movements = %d, err = %v", len(histRes.Msg.Movements), err)
		}
	})
}
