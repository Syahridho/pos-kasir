package product

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"time"
	"unicode/utf8"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	maxProductPrice = int64(100_000_000)
	maxCategories   = 20
)

type manageStore interface {
	ListProductsAdmin(ctx context.Context, arg db.ListProductsAdminParams) ([]db.Product, error)
	GetProductAnyStatus(ctx context.Context, arg db.GetProductAnyStatusParams) (db.Product, error)
	UpdateProductOptimistic(ctx context.Context, arg db.UpdateProductOptimisticParams) (db.Product, error)
	ArchiveProduct(ctx context.Context, arg db.ArchiveProductParams) (db.Product, error)
	RestoreProduct(ctx context.Context, arg db.RestoreProductParams) (db.Product, error)
	GetCategoriesSeeded(ctx context.Context, storeID int32) (bool, error)
	MarkCategoriesSeeded(ctx context.Context, storeID int32) error
	CountProductCategories(ctx context.Context, storeID int32) (int32, error)
	MaxCategorySortOrder(ctx context.Context, storeID int32) (int32, error)
	CountActiveProductsByCategory(ctx context.Context, storeID int32) ([]db.CountActiveProductsByCategoryRow, error)
	CreateProductCategory(ctx context.Context, arg db.CreateProductCategoryParams) (db.ProductCategory, error)
	UpdateProductCategoryName(ctx context.Context, arg db.UpdateProductCategoryNameParams) (db.ProductCategory, error)
	UpdateProductCategorySortOrder(ctx context.Context, arg db.UpdateProductCategorySortOrderParams) error
	CountProductsInCategory(ctx context.Context, arg db.CountProductsInCategoryParams) (int32, error)
	ListDiscountsUsingCategory(ctx context.Context, arg db.ListDiscountsUsingCategoryParams) ([]uuid.UUID, error)
	DeleteDiscountCategoriesByCategory(ctx context.Context, arg db.DeleteDiscountCategoriesByCategoryParams) ([]uuid.UUID, error)
	DeactivateEmptyCategoryDiscounts(ctx context.Context, arg db.DeactivateEmptyCategoryDiscountsParams) ([]uuid.UUID, error)
	DeleteProductCategory(ctx context.Context, arg db.DeleteProductCategoryParams) (db.ProductCategory, error)
	GetProductCategory(ctx context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error)
	InsertAuditLog(ctx context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error)
}

func (s *Service) manageQueries() manageStore {
	if s.mq != nil {
		return s.mq
	}
	if mq, ok := s.q.(manageStore); ok {
		return mq
	}
	return nil
}

func (s *Service) runManageTx(ctx context.Context, fn func(manageStore) error) error {
	if s.mq != nil || s.pool == nil {
		mq := s.manageQueries()
		if mq == nil {
			return connect.NewError(connect.CodeInternal, errors.New("store tidak mendukung manajemen"))
		}
		return fn(mq)
	}
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx, ok := s.q.(*db.Queries)
	if !ok {
		return connect.NewError(connect.CodeInternal, errors.New("queries tidak valid"))
	}
	if err := fn(qtx.WithTx(tx)); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	return nil
}

func (s *Service) UpdateProduct(
	ctx context.Context,
	req *connect.Request[posv1.UpdateProductRequest],
) (*connect.Response[posv1.UpdateProductResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}

	m := req.Msg
	id, err := uuid.Parse(strings.TrimSpace(m.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id produk bukan UUID valid"))
	}
	name := strings.TrimSpace(m.Name)
	if name == "" || utf8.RuneCountInString(name) > 100 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama produk harus 1-100 karakter"))
	}
	if m.Price < 0 || m.Price > maxProductPrice {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("harga tidak valid (0 s/d 100.000.000)"))
	}

	existing, err := mq.GetProductAnyStatus(ctx, db.GetProductAnyStatusParams{ID: id, StoreID: storeID})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	expectedUpdatedAt := existing.UpdatedAt
	if raw := strings.TrimSpace(m.UpdatedAt); raw != "" {
		parsedTime, tErr := time.Parse(time.RFC3339Nano, raw)
		if tErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("format updated_at tidak valid"))
		}
		expectedUpdatedAt = pgtype.Timestamptz{Time: parsedTime.UTC(), Valid: true}
	}

	var categoryID pgtype.UUID
	if rawCat := strings.TrimSpace(m.CategoryId); rawCat != "" {
		parsed, pErr := uuid.Parse(rawCat)
		if pErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("category_id bukan UUID valid"))
		}
		if _, cErr := mq.GetProductCategory(ctx, db.GetProductCategoryParams{ID: parsed, StoreID: storeID}); errors.Is(cErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
		} else if cErr != nil {
			return nil, connect.NewError(connect.CodeInternal, cErr)
		}
		categoryID = pgtype.UUID{Bytes: parsed, Valid: true}
	}

	nextImage := existing.ImageUrl
	if m.ClearImage {
		nextImage = ""
	} else if img := strings.TrimSpace(m.ImageUrl); img != "" {
		nextImage = img
	}

	updated, err := mq.UpdateProductOptimistic(ctx, db.UpdateProductOptimisticParams{
		ID:         id,
		Name:       name,
		Price:      m.Price,
		CategoryID: categoryID,
		ImageUrl:   nextImage,
		UpdatedBy:  pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		UpdatedAt:  expectedUpdatedAt,
		StoreID:    storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("Produk diubah pengguna lain, muat ulang"))
	}
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("nama produk sudah dipakai"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Hapus file gambar lama secara best-effort setelah update sukses.
	if existing.ImageUrl != "" && existing.ImageUrl != updated.ImageUrl {
		s.removeOldUploadBestEffort(existing.ImageUrl)
	}

	s.logAudit(ctx, "update_product", "product", updated.ID,
		map[string]any{"name": existing.Name, "price": existing.Price, "category_id": nullableUUIDStr(existing.CategoryID), "image_url": existing.ImageUrl},
		map[string]any{"name": updated.Name, "price": updated.Price, "category_id": nullableUUIDStr(updated.CategoryID), "image_url": updated.ImageUrl},
	)

	return connect.NewResponse(&posv1.UpdateProductResponse{
		Product: toProto(updated),
	}), nil
}

func (s *Service) ArchiveProduct(
	ctx context.Context,
	req *connect.Request[posv1.ArchiveProductRequest],
) (*connect.Response[posv1.ArchiveProductResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id produk bukan UUID valid"))
	}

	archived, err := mq.ArchiveProduct(ctx, db.ArchiveProductParams{
		ID:         id,
		ArchivedBy: pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		StoreID:    storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan atau sudah diarsipkan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	s.logAudit(ctx, "archive_product", "product", archived.ID, nil, map[string]any{"archived": true, "name": archived.Name})
	return connect.NewResponse(&posv1.ArchiveProductResponse{Product: toProto(archived)}), nil
}

func (s *Service) RestoreProduct(
	ctx context.Context,
	req *connect.Request[posv1.RestoreProductRequest],
) (*connect.Response[posv1.RestoreProductResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id produk bukan UUID valid"))
	}

	restored, err := mq.RestoreProduct(ctx, db.RestoreProductParams{
		ID:        id,
		UpdatedBy: pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		StoreID:   storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("produk arsip tidak ditemukan"))
	}
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("nama produk bentrok dengan produk aktif, ubah nama terlebih dahulu"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	s.logAudit(ctx, "restore_product", "product", restored.ID, nil, map[string]any{"archived": false, "name": restored.Name})
	return connect.NewResponse(&posv1.RestoreProductResponse{Product: toProto(restored)}), nil
}

func (s *Service) CreateProductCategory(
	ctx context.Context,
	req *connect.Request[posv1.CreateProductCategoryRequest],
) (*connect.Response[posv1.CreateProductCategoryResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}

	name := strings.TrimSpace(req.Msg.Name)
	if name == "" || utf8.RuneCountInString(name) > 30 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama kategori harus 1-30 karakter"))
	}
	count, err := mq.CountProductCategories(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if count >= maxCategories {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("maksimal 20 kategori per toko"))
	}
	maxOrder, _ := mq.MaxCategorySortOrder(ctx, storeID)

	cat, err := mq.CreateProductCategory(ctx, db.CreateProductCategoryParams{
		StoreID:   storeID,
		Name:      name,
		SortOrder: maxOrder + 1,
	})
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("nama kategori sudah ada"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	_ = mq.MarkCategoriesSeeded(ctx, storeID)
	s.logAudit(ctx, "create_category", "product_category", cat.ID, nil, map[string]any{"name": cat.Name})

	return connect.NewResponse(&posv1.CreateProductCategoryResponse{
		Category: &posv1.ProductCategory{Id: cat.ID.String(), Name: cat.Name, SortOrder: cat.SortOrder},
	}), nil
}

func (s *Service) UpdateProductCategory(
	ctx context.Context,
	req *connect.Request[posv1.UpdateProductCategoryRequest],
) (*connect.Response[posv1.UpdateProductCategoryResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}

	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id kategori bukan UUID valid"))
	}
	name := strings.TrimSpace(req.Msg.Name)
	if name == "" || utf8.RuneCountInString(name) > 30 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama kategori harus 1-30 karakter"))
	}

	cat, err := mq.UpdateProductCategoryName(ctx, db.UpdateProductCategoryNameParams{ID: id, Name: name, StoreID: storeID})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
	}
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("nama kategori sudah ada"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	s.logAudit(ctx, "update_category", "product_category", cat.ID, nil, map[string]any{"name": cat.Name})

	return connect.NewResponse(&posv1.UpdateProductCategoryResponse{
		Category: &posv1.ProductCategory{Id: cat.ID.String(), Name: cat.Name, SortOrder: cat.SortOrder},
	}), nil
}

func (s *Service) PreviewDeleteProductCategory(
	ctx context.Context,
	req *connect.Request[posv1.PreviewDeleteProductCategoryRequest],
) (*connect.Response[posv1.PreviewDeleteProductCategoryResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	mq := s.manageQueries()
	if mq == nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("store tidak siap"))
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id kategori bukan UUID valid"))
	}
	if _, err := mq.GetProductCategory(ctx, db.GetProductCategoryParams{ID: id, StoreID: storeID}); errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
	} else if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	prodCount, err := mq.CountProductsInCategory(ctx, db.CountProductsInCategoryParams{
		CategoryID: pgtype.UUID{Bytes: id, Valid: true},
		StoreID:    storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	discIDs, err := mq.ListDiscountsUsingCategory(ctx, db.ListDiscountsUsingCategoryParams{
		CategoryID: id,
		StoreID:    storeID,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.PreviewDeleteProductCategoryResponse{
		AffectedProducts:  prodCount,
		AffectedDiscounts: int32(len(discIDs)),
	}), nil
}

func (s *Service) DeleteProductCategory(
	ctx context.Context,
	req *connect.Request[posv1.DeleteProductCategoryRequest],
) (*connect.Response[posv1.DeleteProductCategoryResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id kategori bukan UUID valid"))
	}

	var affectedProducts int32
	var deactivatedDiscounts int32
	var deletedCat db.ProductCategory

	err = s.runManageTx(ctx, func(qtx manageStore) error {
		var dErr error
		prodCount, pErr := qtx.CountProductsInCategory(ctx, db.CountProductsInCategoryParams{
			CategoryID: pgtype.UUID{Bytes: id, Valid: true},
			StoreID:    storeID,
		})
		if pErr != nil {
			return connect.NewError(connect.CodeInternal, pErr)
		}
		affectedProducts = prodCount

		discIDs, dcErr := qtx.DeleteDiscountCategoriesByCategory(ctx, db.DeleteDiscountCategoriesByCategoryParams{
			CategoryID: id,
			StoreID:    storeID,
		})
		if dcErr != nil {
			return connect.NewError(connect.CodeInternal, dcErr)
		}
		if len(discIDs) > 0 {
			deactivated, daErr := qtx.DeactivateEmptyCategoryDiscounts(ctx, db.DeactivateEmptyCategoryDiscountsParams{
				DiscountIds: discIDs,
				StoreID:     storeID,
			})
			if daErr != nil {
				return connect.NewError(connect.CodeInternal, daErr)
			}
			deactivatedDiscounts = int32(len(deactivated))
		}

		deletedCat, dErr = qtx.DeleteProductCategory(ctx, db.DeleteProductCategoryParams{ID: id, StoreID: storeID})
		if errors.Is(dErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
		}
		if dErr != nil {
			return connect.NewError(connect.CodeInternal, dErr)
		}
		_ = qtx.MarkCategoriesSeeded(ctx, storeID)
		return nil
	})
	if err != nil {
		return nil, err
	}

	s.logAudit(ctx, "delete_category", "product_category", deletedCat.ID,
		map[string]any{"name": deletedCat.Name},
		map[string]any{"affected_products": affectedProducts, "deactivated_discounts": deactivatedDiscounts},
	)

	return connect.NewResponse(&posv1.DeleteProductCategoryResponse{
		AffectedProducts:     affectedProducts,
		DeactivatedDiscounts: deactivatedDiscounts,
	}), nil
}

func (s *Service) ReorderProductCategories(
	ctx context.Context,
	req *connect.Request[posv1.ReorderProductCategoriesRequest],
) (*connect.Response[posv1.ReorderProductCategoriesResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	ids := make([]uuid.UUID, 0, len(req.Msg.Ids))
	for _, raw := range req.Msg.Ids {
		id, err := uuid.Parse(strings.TrimSpace(raw))
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id kategori tidak valid"))
		}
		ids = append(ids, id)
	}

	if err := s.runManageTx(ctx, func(qtx manageStore) error {
		for idx, id := range ids {
			if err := qtx.UpdateProductCategorySortOrder(ctx, db.UpdateProductCategorySortOrderParams{
				ID:        id,
				SortOrder: int32(idx + 1),
				StoreID:   storeID,
			}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
		return nil
	}); err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.ReorderProductCategoriesResponse{}), nil
}

func (s *Service) removeOldUploadBestEffort(imageURL string) {
	if !strings.HasPrefix(imageURL, "/uploads/") {
		return
	}
	base := filepath.Base(imageURL)
	if base == "" || base == "." || base == ".." {
		return
	}
	dir := s.uploadDir
	if dir == "" {
		dir = "uploads"
	}
	_ = os.Remove(filepath.Join(dir, base))
}

func (s *Service) logAudit(ctx context.Context, action, entityType string, entityID uuid.UUID, beforeData, afterData any) {
	mq := s.manageQueries()
	if mq == nil {
		return
	}
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return
	}
	var bJSON, aJSON []byte
	if beforeData != nil {
		bJSON, _ = json.Marshal(beforeData)
	}
	if afterData != nil {
		aJSON, _ = json.Marshal(afterData)
	}
	_, _ = mq.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    caller.StoreID,
		ActorID:    caller.ID,
		ActorRole:  caller.Role,
		Action:     action,
		EntityType: entityType,
		EntityID:   entityID,
		BeforeData: bJSON,
		AfterData:  aJSON,
	})
}

func isUniqueViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505"
}

func nullableUUIDStr(id pgtype.UUID) string {
	if !id.Valid {
		return ""
	}
	return uuid.UUID(id.Bytes).String()
}
