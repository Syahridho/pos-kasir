package product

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

type fakeManageStore struct {
	products         map[uuid.UUID]db.Product
	categories       map[uuid.UUID]db.ProductCategory
	categoriesSeeded bool
	seedCalled       int
	discountCats     map[uuid.UUID][]uuid.UUID // catID -> discountIDs
	deactivated      []uuid.UUID
	restoreErr       error
}

func (f *fakeManageStore) CreateProduct(_ context.Context, arg db.CreateProductParams) (db.Product, error) {
	p := db.Product{
		ID:         uuid.New(),
		StoreID:    arg.StoreID,
		Name:       arg.Name,
		Price:      arg.Price,
		IsActive:   true,
		ImageUrl:   arg.ImageUrl,
		CategoryID: arg.CategoryID,
		UpdatedAt:  pgtype.Timestamptz{Time: time.Now(), Valid: true},
	}
	f.products[p.ID] = p
	return p, nil
}
func (f *fakeManageStore) ListProducts(_ context.Context, storeID int32) ([]db.Product, error) {
	var out []db.Product
	for _, p := range f.products {
		if (p.StoreID == 0 || p.StoreID == storeID) && p.IsActive && !p.ArchivedAt.Valid {
			out = append(out, p)
		}
	}
	return out, nil
}
func (f *fakeManageStore) ListProductsAdmin(_ context.Context, arg db.ListProductsAdminParams) ([]db.Product, error) {
	var out []db.Product
	for _, p := range f.products {
		if p.StoreID != 0 && p.StoreID != arg.StoreID {
			continue
		}
		if !arg.IncludeArchived && p.ArchivedAt.Valid {
			continue
		}
		out = append(out, p)
	}
	return out, nil
}
func (f *fakeManageStore) GetProductAnyStatus(_ context.Context, arg db.GetProductAnyStatusParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || (p.StoreID != 0 && p.StoreID != arg.StoreID) {
		return db.Product{}, pgx.ErrNoRows
	}
	return p, nil
}
func (f *fakeManageStore) UpdateProductOptimistic(_ context.Context, arg db.UpdateProductOptimisticParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || (p.StoreID != 0 && p.StoreID != arg.StoreID) || !p.UpdatedAt.Time.Equal(arg.UpdatedAt.Time) {
		return db.Product{}, pgx.ErrNoRows
	}
	p.Name = arg.Name
	p.Price = arg.Price
	p.CategoryID = arg.CategoryID
	p.ImageUrl = arg.ImageUrl
	p.UpdatedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	f.products[p.ID] = p
	return p, nil
}
func (f *fakeManageStore) ArchiveProduct(_ context.Context, arg db.ArchiveProductParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || (p.StoreID != 0 && p.StoreID != arg.StoreID) || p.ArchivedAt.Valid {
		return db.Product{}, pgx.ErrNoRows
	}
	p.IsActive = false
	p.ArchivedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	f.products[p.ID] = p
	return p, nil
}
func (f *fakeManageStore) RestoreProduct(_ context.Context, arg db.RestoreProductParams) (db.Product, error) {
	if f.restoreErr != nil {
		return db.Product{}, f.restoreErr
	}
	p, ok := f.products[arg.ID]
	if !ok || (p.StoreID != 0 && p.StoreID != arg.StoreID) || !p.ArchivedAt.Valid {
		return db.Product{}, pgx.ErrNoRows
	}
	p.IsActive = true
	p.ArchivedAt = pgtype.Timestamptz{}
	f.products[p.ID] = p
	return p, nil
}
func (f *fakeManageStore) ListProductCategories(_ context.Context, storeID int32) ([]db.ProductCategory, error) {
	var out []db.ProductCategory
	for _, c := range f.categories {
		if c.StoreID == 0 || c.StoreID == storeID {
			out = append(out, c)
		}
	}
	return out, nil
}
func (f *fakeManageStore) GetProductCategory(_ context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error) {
	c, ok := f.categories[arg.ID]
	if !ok || (c.StoreID != 0 && c.StoreID != arg.StoreID) {
		return db.ProductCategory{}, pgx.ErrNoRows
	}
	return c, nil
}
func (f *fakeManageStore) SeedDefaultProductCategories(_ context.Context, _ int32) error {
	f.seedCalled++
	return nil
}
func (f *fakeManageStore) GetCategoriesSeeded(_ context.Context, _ int32) (bool, error) {
	return f.categoriesSeeded, nil
}
func (f *fakeManageStore) MarkCategoriesSeeded(_ context.Context, _ int32) error {
	f.categoriesSeeded = true
	return nil
}
func (f *fakeManageStore) CountProductCategories(_ context.Context, storeID int32) (int32, error) {
	var n int32
	for _, c := range f.categories {
		if c.StoreID == 0 || c.StoreID == storeID {
			n++
		}
	}
	return n, nil
}
func (f *fakeManageStore) MaxCategorySortOrder(_ context.Context, storeID int32) (int32, error) {
	var maxOrder int32
	for _, c := range f.categories {
		if (c.StoreID == 0 || c.StoreID == storeID) && c.SortOrder > maxOrder {
			maxOrder = c.SortOrder
		}
	}
	return maxOrder, nil
}
func (f *fakeManageStore) CountActiveProductsByCategory(_ context.Context, _ int32) ([]db.CountActiveProductsByCategoryRow, error) {
	return nil, nil
}
func (f *fakeManageStore) CreateProductCategory(_ context.Context, arg db.CreateProductCategoryParams) (db.ProductCategory, error) {
	c := db.ProductCategory{ID: uuid.New(), StoreID: arg.StoreID, Name: arg.Name, SortOrder: arg.SortOrder}
	f.categories[c.ID] = c
	return c, nil
}
func (f *fakeManageStore) UpdateProductCategoryName(_ context.Context, arg db.UpdateProductCategoryNameParams) (db.ProductCategory, error) {
	c, ok := f.categories[arg.ID]
	if !ok || (c.StoreID != 0 && c.StoreID != arg.StoreID) {
		return db.ProductCategory{}, pgx.ErrNoRows
	}
	c.Name = arg.Name
	f.categories[arg.ID] = c
	return c, nil
}
func (f *fakeManageStore) UpdateProductCategorySortOrder(_ context.Context, _ db.UpdateProductCategorySortOrderParams) error {
	return nil
}
func (f *fakeManageStore) CountProductsInCategory(_ context.Context, _ db.CountProductsInCategoryParams) (int32, error) {
	return 2, nil
}
func (f *fakeManageStore) ListDiscountsUsingCategory(_ context.Context, arg db.ListDiscountsUsingCategoryParams) ([]uuid.UUID, error) {
	return f.discountCats[arg.CategoryID], nil
}
func (f *fakeManageStore) DeleteDiscountCategoriesByCategory(_ context.Context, arg db.DeleteDiscountCategoriesByCategoryParams) ([]uuid.UUID, error) {
	ids := f.discountCats[arg.CategoryID]
	delete(f.discountCats, arg.CategoryID)
	return ids, nil
}
func (f *fakeManageStore) DeactivateEmptyCategoryDiscounts(_ context.Context, arg db.DeactivateEmptyCategoryDiscountsParams) ([]uuid.UUID, error) {
	f.deactivated = append(f.deactivated, arg.DiscountIds...)
	return arg.DiscountIds, nil
}
func (f *fakeManageStore) DeleteProductCategory(_ context.Context, arg db.DeleteProductCategoryParams) (db.ProductCategory, error) {
	c, ok := f.categories[arg.ID]
	if !ok || (c.StoreID != 0 && c.StoreID != arg.StoreID) {
		return db.ProductCategory{}, pgx.ErrNoRows
	}
	delete(f.categories, arg.ID)
	return c, nil
}
func (f *fakeManageStore) InsertAuditLog(_ context.Context, _ db.InsertAuditLogParams) (uuid.UUID, error) {
	return uuid.New(), nil
}
func (f *fakeManageStore) GetProductForUpdate(_ context.Context, _ db.GetProductForUpdateParams) (db.Product, error) {
	return db.Product{}, pgx.ErrNoRows
}
func (f *fakeManageStore) UpdateProductStockDelta(_ context.Context, _ db.UpdateProductStockDeltaParams) (db.Product, error) {
	return db.Product{}, nil
}
func (f *fakeManageStore) SetProductStockAbsolute(_ context.Context, _ db.SetProductStockAbsoluteParams) (db.Product, error) {
	return db.Product{}, nil
}
func (f *fakeManageStore) UpdateProductStockSettings(_ context.Context, _ db.UpdateProductStockSettingsParams) (db.Product, error) {
	return db.Product{}, nil
}
func (f *fakeManageStore) InsertStockMovement(_ context.Context, _ db.InsertStockMovementParams) (db.StockMovement, error) {
	return db.StockMovement{}, nil
}
func (f *fakeManageStore) ListStockMovements(_ context.Context, _ db.ListStockMovementsParams) ([]db.ListStockMovementsRow, error) {
	return nil, nil
}

func TestProductAndCategoryManagement(t *testing.T) {
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner"})
	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})

	prodID := uuid.New()
	archivedID := uuid.New()
	catID := uuid.New()
	discID := uuid.New()
	t0 := time.Date(2026, 12, 9, 10, 0, 0, 0, time.UTC)

	st := &fakeManageStore{
		categoriesSeeded: true,
		products: map[uuid.UUID]db.Product{
			prodID:     {ID: prodID, Name: "Es Teh", Price: 5000, IsActive: true, UpdatedAt: pgtype.Timestamptz{Time: t0, Valid: true}},
			archivedID: {ID: archivedID, Name: "Lama", Price: 3000, IsActive: false, ArchivedAt: pgtype.Timestamptz{Time: t0, Valid: true}, UpdatedAt: pgtype.Timestamptz{Time: t0, Valid: true}},
		},
		categories: map[uuid.UUID]db.ProductCategory{
			catID: {ID: catID, Name: "Camilan", SortOrder: 1},
		},
		discountCats: map[uuid.UUID][]uuid.UUID{
			catID: {discID},
		},
	}
	svc := &Service{q: st, mq: st}

	t.Run("karyawan ditolak RPC tulis dan ListProducts tidak mengembalikan arsip", func(t *testing.T) {
		var cerr *connect.Error
		if _, err := svc.UpdateProduct(cashierCtx, connect.NewRequest(&posv1.UpdateProductRequest{Id: prodID.String(), Name: "X", Price: 1000})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("UpdateProduct cashier harus PermissionDenied, dapat %v", err)
		}
		if _, err := svc.ArchiveProduct(cashierCtx, connect.NewRequest(&posv1.ArchiveProductRequest{Id: prodID.String()})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("ArchiveProduct cashier harus PermissionDenied, dapat %v", err)
		}
		if _, err := svc.DeleteProductCategory(cashierCtx, connect.NewRequest(&posv1.DeleteProductCategoryRequest{Id: catID.String()})); !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("DeleteProductCategory cashier harus PermissionDenied, dapat %v", err)
		}

		listRes, err := svc.ListProducts(cashierCtx, connect.NewRequest(&posv1.ListProductsRequest{IncludeArchived: true}))
		if err != nil || len(listRes.Msg.Products) != 1 || listRes.Msg.Products[0].Id != prodID.String() {
			t.Fatalf("ListProducts cashier tidak boleh mengembalikan arsip: %+v err=%v", listRes, err)
		}
	})

	t.Run("optimistic concurrency UpdateProduct menolak updated_at kedaluwarsa", func(t *testing.T) {
		stale := t0.Add(-time.Minute).Format(time.RFC3339Nano)
		_, err := svc.UpdateProduct(ownerCtx, connect.NewRequest(&posv1.UpdateProductRequest{
			Id:        prodID.String(),
			Name:      "Es Teh Manis",
			Price:     6000,
			UpdatedAt: stale,
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeFailedPrecondition {
			t.Fatalf("konflik versi harus FailedPrecondition, dapat %v", err)
		}
	})

	t.Run("RestoreProduct bentrok nama ditolak AlreadyExists", func(t *testing.T) {
		st.restoreErr = &pgconn.PgError{Code: "23505"}
		_, err := svc.RestoreProduct(ownerCtx, connect.NewRequest(&posv1.RestoreProductRequest{Id: archivedID.String()}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeAlreadyExists {
			t.Fatalf("bentrok restore harus AlreadyExists, dapat %v", err)
		}
		st.restoreErr = nil
	})

	t.Run("DeleteProductCategory menonaktifkan diskon dan ListProductCategories tidak seed ulang", func(t *testing.T) {
		delRes, err := svc.DeleteProductCategory(ownerCtx, connect.NewRequest(&posv1.DeleteProductCategoryRequest{Id: catID.String()}))
		if err != nil || delRes.Msg.AffectedProducts != 2 || delRes.Msg.DeactivatedDiscounts != 1 {
			t.Fatalf("DeleteProductCategory salah: res=%+v err=%v", delRes, err)
		}
		if _, err := svc.ListProductCategories(ownerCtx, connect.NewRequest(&posv1.ListProductCategoriesRequest{})); err != nil {
			t.Fatalf("ListProductCategories err=%v", err)
		}
		if st.seedCalled != 0 {
			t.Fatalf("tidak boleh men-seed ulang kategori setelah dihapus: seedCalled=%d", st.seedCalled)
		}
	})
}
