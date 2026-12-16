package product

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

func ownerOfStore(storeID int32) context.Context {
	return auth.WithEmployee(context.Background(), db.Employee{
		ID:       uuid.New(),
		StoreID:  storeID,
		Role:     "owner",
		Status:   "active",
		IsActive: true,
	})
}

func TestProductCategoryStockIsolationBetweenStores(t *testing.T) {
	ctxA := ownerOfStore(1)
	ctxB := ownerOfStore(2)

	t0 := time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)
	catA := uuid.New()
	catB := uuid.New()
	prodA := uuid.New()
	prodB := uuid.New()
	archivedB := uuid.New()

	st := &fakeManageStore{
		categoriesSeeded: true,
		categories: map[uuid.UUID]db.ProductCategory{
			catA: {ID: catA, StoreID: 1, Name: "Kopi A", SortOrder: 1},
			catB: {ID: catB, StoreID: 2, Name: "Teh B", SortOrder: 1},
		},
		products: map[uuid.UUID]db.Product{
			prodA: {
				ID: prodA, StoreID: 1, Name: "Espresso A", Price: 15000,
				IsActive: true, TrackStock: true, StockQuantity: 10,
				UpdatedAt: pgtype.Timestamptz{Time: t0, Valid: true},
			},
			prodB: {
				ID: prodB, StoreID: 2, Name: "Matcha B", Price: 20000,
				IsActive: true, TrackStock: true, StockQuantity: 10,
				UpdatedAt: pgtype.Timestamptz{Time: t0, Valid: true},
			},
			archivedB: {
				ID: archivedB, StoreID: 2, Name: "Arsip B", Price: 10000,
				IsActive: false, ArchivedAt: pgtype.Timestamptz{Time: t0, Valid: true},
				UpdatedAt: pgtype.Timestamptz{Time: t0, Valid: true},
			},
		},
		discountCats: map[uuid.UUID][]uuid.UUID{},
	}
	svc := &Service{q: st, mq: st}

	// 1. Owner A hanya melihat produk & kategori Toko A.
	listA, err := svc.ListProducts(ctxA, connect.NewRequest(&posv1.ListProductsRequest{}))
	if err != nil {
		t.Fatalf("ListProducts A err=%v", err)
	}
	if len(listA.Msg.Products) != 1 || listA.Msg.Products[0].Id != prodA.String() {
		t.Fatalf("Owner A hanya boleh melihat produk A, dapat: %+v", listA.Msg.Products)
	}

	catsA, err := svc.ListProductCategories(ctxA, connect.NewRequest(&posv1.ListProductCategoriesRequest{}))
	if err != nil {
		t.Fatalf("ListProductCategories A err=%v", err)
	}
	if len(catsA.Msg.Categories) != 1 || catsA.Msg.Categories[0].Id != catA.String() {
		t.Fatalf("Owner A hanya boleh melihat kategori A, dapat: %+v", catsA.Msg.Categories)
	}

	// 2. Owner A tidak bisa membuat produk memakai category_id milik Toko B.
	var cerr *connect.Error
	if _, err := svc.CreateProduct(ctxA, connect.NewRequest(&posv1.CreateProductRequest{
		Name:       "Coba Silang",
		Price:      10000,
		CategoryId: catB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("CreateProduct dengan kategori B harus NotFound, dapat %v", err)
	}

	// 3. Owner A tidak bisa mengubah, mengarsipkan, atau memulihkan produk Toko B.
	if _, err := svc.UpdateProduct(ctxA, connect.NewRequest(&posv1.UpdateProductRequest{
		Id: prodB.String(), Name: "Hacked", Price: 1,
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("UpdateProduct B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.ArchiveProduct(ctxA, connect.NewRequest(&posv1.ArchiveProductRequest{
		Id: prodB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("ArchiveProduct B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.RestoreProduct(ctxA, connect.NewRequest(&posv1.RestoreProductRequest{
		Id: archivedB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("RestoreProduct B oleh A harus NotFound, dapat %v", err)
	}

	// 4. Owner A tidak bisa mengubah/preview/menghapus kategori Toko B.
	if _, err := svc.UpdateProductCategory(ctxA, connect.NewRequest(&posv1.UpdateProductCategoryRequest{
		Id: catB.String(), Name: "Hacked",
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("UpdateProductCategory B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.PreviewDeleteProductCategory(ctxA, connect.NewRequest(&posv1.PreviewDeleteProductCategoryRequest{
		Id: catB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("PreviewDeleteProductCategory B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := svc.DeleteProductCategory(ctxA, connect.NewRequest(&posv1.DeleteProductCategoryRequest{
		Id: catB.String(),
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("DeleteProductCategory B oleh A harus NotFound, dapat %v", err)
	}

	// 5. Isolasi stok: Owner A tidak bisa AddStock/AdjustStock/UpdateStockSettings/ListStockMovements produk Toko B.
	stockStore := &fakeStore{
		products: []db.Product{
			{ID: prodA, StoreID: 1, Name: "Espresso A", Price: 15000, IsActive: true, TrackStock: true, StockQuantity: 10},
			{ID: prodB, StoreID: 2, Name: "Matcha B", Price: 20000, IsActive: true, TrackStock: true, StockQuantity: 10},
		},
	}
	stockSvc := NewService(stockStore)
	if _, err := stockSvc.AddStock(ctxB, connect.NewRequest(&posv1.AddStockRequest{
		ProductId: prodB.String(), Quantity: 5, Note: "Restock B",
	})); err != nil {
		t.Fatalf("AddStock B oleh B gagal: %v", err)
	}
	if _, err := stockSvc.AddStock(ctxA, connect.NewRequest(&posv1.AddStockRequest{
		ProductId: prodB.String(), Quantity: 5, Note: "Coba A",
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("AddStock B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := stockSvc.AdjustStock(ctxA, connect.NewRequest(&posv1.AdjustStockRequest{
		ProductId: prodB.String(), NewQuantity: 0, Note: "Coba A",
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("AdjustStock B oleh A harus NotFound, dapat %v", err)
	}
	if _, err := stockSvc.UpdateStockSettings(ctxA, connect.NewRequest(&posv1.UpdateStockSettingsRequest{
		ProductId: prodB.String(), TrackStock: false,
	})); !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
		t.Fatalf("UpdateStockSettings B oleh A harus NotFound, dapat %v", err)
	}
	movsA, err := stockSvc.ListStockMovements(ctxA, connect.NewRequest(&posv1.ListStockMovementsRequest{
		ProductId: prodB.String(),
	}))
	if err != nil {
		t.Fatalf("ListStockMovements err=%v", err)
	}
	if len(movsA.Msg.Movements) != 0 {
		t.Fatalf("Owner A tidak boleh melihat riwayat stok B, dapat %d", len(movsA.Msg.Movements))
	}

	// 6. Verifikasi dua arah ListProductCategories: Owner B hanya melihat kategori B (bukan A).
	catsB, err := svc.ListProductCategories(ctxB, connect.NewRequest(&posv1.ListProductCategoriesRequest{}))
	if err != nil {
		t.Fatalf("ListProductCategories B err=%v", err)
	}
	if len(catsB.Msg.Categories) != 1 || catsB.Msg.Categories[0].Id != catB.String() {
		t.Fatalf("Owner B hanya boleh melihat kategori B, dapat: %+v", catsB.Msg.Categories)
	}
}
