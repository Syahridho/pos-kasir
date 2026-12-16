package product

import (
	"context"
	"errors"
	"strings"
	"time"
	"unicode/utf8"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

// Store adalah query yang dipakai service produk; *db.Queries memenuhinya.
type Store interface {
	CreateProduct(ctx context.Context, arg db.CreateProductParams) (db.Product, error)
	ListProducts(ctx context.Context, storeID int32) ([]db.Product, error)
	ListProductCategories(ctx context.Context, storeID int32) ([]db.ProductCategory, error)
	GetProductCategory(ctx context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error)
	SeedDefaultProductCategories(ctx context.Context, storeID int32) error
	GetProductForUpdate(ctx context.Context, arg db.GetProductForUpdateParams) (db.Product, error)
	UpdateProductStockDelta(ctx context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error)
	SetProductStockAbsolute(ctx context.Context, arg db.SetProductStockAbsoluteParams) (db.Product, error)
	UpdateProductStockSettings(ctx context.Context, arg db.UpdateProductStockSettingsParams) (db.Product, error)
	InsertStockMovement(ctx context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error)
	ListStockMovements(ctx context.Context, arg db.ListStockMovementsParams) ([]db.ListStockMovementsRow, error)
}

type Option func(*Service)

func WithPool(pool *pgxpool.Pool) Option {
	return func(s *Service) { s.pool = pool }
}

type Service struct {
	q         Store
	mq        manageStore
	pool      *pgxpool.Pool
	uploadDir string
}

func WithUploadDir(dir string) Option {
	return func(s *Service) { s.uploadDir = dir }
}

func NewService(q Store, opts ...Option) *Service {
	s := &Service{q: q, uploadDir: "uploads"}
	for _, opt := range opts {
		opt(s)
	}
	return s
}

func (s *Service) CreateProduct(
	ctx context.Context,
	req *connect.Request[posv1.CreateProductRequest],
) (*connect.Response[posv1.CreateProductResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	name := strings.TrimSpace(req.Msg.Name)
	if name == "" || utf8.RuneCountInString(name) > 100 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama produk harus 1-100 karakter"))
	}
	if req.Msg.Price < 0 || req.Msg.Price > maxProductPrice {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("harga tidak valid (0 s/d 100.000.000)"))
	}

	var categoryID pgtype.UUID
	if rawCat := strings.TrimSpace(req.Msg.CategoryId); rawCat != "" {
		parsed, err := uuid.Parse(rawCat)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("category_id bukan UUID valid"))
		}
		if _, err := s.q.GetProductCategory(ctx, db.GetProductCategoryParams{
			ID:      parsed,
			StoreID: storeID,
		}); errors.Is(err, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
		} else if err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		categoryID = pgtype.UUID{Bytes: parsed, Valid: true}
	}

	p, err := s.q.CreateProduct(ctx, db.CreateProductParams{
		StoreID:    storeID,
		Name:       name,
		Price:      req.Msg.Price,
		ImageUrl:   strings.TrimSpace(req.Msg.ImageUrl),
		CategoryID: categoryID,
	})
	if isUniqueViolation(err) {
		return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("nama produk sudah dipakai"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	s.logAudit(ctx, "create_product", "product", p.ID, nil, map[string]any{
		"name": p.Name, "price": p.Price, "category_id": nullableUUIDStr(p.CategoryID),
	})

	return connect.NewResponse(&posv1.CreateProductResponse{
		Product: toProto(p),
	}), nil
}

func (s *Service) ListProducts(
	ctx context.Context,
	req *connect.Request[posv1.ListProductsRequest],
) (*connect.Response[posv1.ListProductsResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	isOwner := caller.Role == "owner"

	var rows []db.Product
	if isOwner && (req.Msg.IncludeArchived || strings.TrimSpace(req.Msg.Search) != "" || strings.TrimSpace(req.Msg.CategoryId) != "") {
		if mq := s.manageQueries(); mq != nil {
			var search pgtype.Text
			if sr := strings.TrimSpace(req.Msg.Search); sr != "" {
				search = pgtype.Text{String: sr, Valid: true}
			}
			var catID pgtype.UUID
			if rc := strings.TrimSpace(req.Msg.CategoryId); rc != "" {
				if parsed, pErr := uuid.Parse(rc); pErr == nil {
					catID = pgtype.UUID{Bytes: parsed, Valid: true}
				}
			}
			rows, err = mq.ListProductsAdmin(ctx, db.ListProductsAdminParams{
				StoreID:         storeID,
				IncludeArchived: req.Msg.IncludeArchived,
				Search:          search,
				CategoryID:      catID,
			})
		} else {
			rows, err = s.q.ListProducts(ctx, storeID)
		}
	} else {
		rows, err = s.q.ListProducts(ctx, storeID)
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	out := make([]*posv1.Product, 0, len(rows))
	for _, p := range rows {
		out = append(out, toProto(p))
	}

	return connect.NewResponse(&posv1.ListProductsResponse{Products: out}), nil
}

func (s *Service) ListProductCategories(
	ctx context.Context,
	_ *connect.Request[posv1.ListProductCategoriesRequest],
) (*connect.Response[posv1.ListProductCategoriesResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	mq := s.manageQueries()
	seeded := false
	if mq != nil {
		if v, err := mq.GetCategoriesSeeded(ctx, storeID); err == nil {
			seeded = v
		}
	}

	rows, err := s.q.ListProductCategories(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if len(rows) == 0 && !seeded {
		if err := s.q.SeedDefaultProductCategories(ctx, storeID); err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		if mq != nil {
			_ = mq.MarkCategoriesSeeded(ctx, storeID)
		}
		rows, err = s.q.ListProductCategories(ctx, storeID)
		if err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
	}

	counts := map[uuid.UUID]int32{}
	var uncategorized int32
	if mq != nil {
		if cRows, cErr := mq.CountActiveProductsByCategory(ctx, storeID); cErr == nil {
			for _, c := range cRows {
				cid := uuid.UUID(c.CategoryID.Bytes)
				if !c.CategoryID.Valid || cid == uuid.Nil {
					uncategorized = c.ProductCount
				} else {
					counts[cid] = c.ProductCount
				}
			}
		}
	}

	out := make([]*posv1.ProductCategory, 0, len(rows))
	for _, c := range rows {
		out = append(out, &posv1.ProductCategory{
			Id:           c.ID.String(),
			Name:         c.Name,
			SortOrder:    c.SortOrder,
			ProductCount: counts[c.ID],
		})
	}
	return connect.NewResponse(&posv1.ListProductCategoriesResponse{
		Categories:         out,
		UncategorizedCount: uncategorized,
	}), nil
}

func toProto(p db.Product) *posv1.Product {
	catID := ""
	if p.CategoryID.Valid {
		catID = uuid.UUID(p.CategoryID.Bytes).String()
	}
	archivedAt := ""
	if p.ArchivedAt.Valid {
		archivedAt = p.ArchivedAt.Time.UTC().Format(time.RFC3339)
	}
	updatedAt := ""
	if p.UpdatedAt.Valid {
		updatedAt = p.UpdatedAt.Time.UTC().Format(time.RFC3339Nano)
	}
	return &posv1.Product{
		Id:                p.ID.String(),
		Name:              p.Name,
		Price:             p.Price,
		IsActive:          p.IsActive,
		ImageUrl:          p.ImageUrl,
		CategoryId:        catID,
		TrackStock:        p.TrackStock,
		StockQuantity:     p.StockQuantity,
		LowStockThreshold: p.LowStockThreshold,
		ArchivedAt:        archivedAt,
		UpdatedAt:         updatedAt,
	}
}
