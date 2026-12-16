package discount

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const maxFixedDiscount = int64(100_000_000)

var couponRegex = regexp.MustCompile(`^[A-Z0-9-]{3,20}$`)

type Store interface {
	ListDiscounts(ctx context.Context, storeID int32) ([]db.Discount, error)
	ListActiveDiscounts(ctx context.Context, storeID int32) ([]db.Discount, error)
	GetDiscount(ctx context.Context, arg db.GetDiscountParams) (db.Discount, error)
	CreateDiscount(ctx context.Context, arg db.CreateDiscountParams) (db.Discount, error)
	UpdateDiscount(ctx context.Context, arg db.UpdateDiscountParams) (db.Discount, error)
	SetDiscountActive(ctx context.Context, arg db.SetDiscountActiveParams) (db.Discount, error)
	SoftDeleteDiscount(ctx context.Context, arg db.SoftDeleteDiscountParams) (db.Discount, error)
	ListDiscountCategoryIDs(ctx context.Context, arg db.ListDiscountCategoryIDsParams) ([]uuid.UUID, error)
	ListAllDiscountCategories(ctx context.Context, storeID int32) ([]db.DiscountCategory, error)
	ClearDiscountCategories(ctx context.Context, arg db.ClearDiscountCategoriesParams) error
	AddDiscountCategory(ctx context.Context, arg db.AddDiscountCategoryParams) error
	ListDiscountProductIDs(ctx context.Context, arg db.ListDiscountProductIDsParams) ([]uuid.UUID, error)
	ListAllDiscountProducts(ctx context.Context, storeID int32) ([]db.DiscountProduct, error)
	ClearDiscountProducts(ctx context.Context, arg db.ClearDiscountProductsParams) error
	AddDiscountProduct(ctx context.Context, arg db.AddDiscountProductParams) error
	GetProductAnyStatus(ctx context.Context, arg db.GetProductAnyStatusParams) (db.Product, error)
	GetProductCategory(ctx context.Context, arg db.GetProductCategoryParams) (db.ProductCategory, error)
}

type Service struct {
	q    Store
	pool *pgxpool.Pool
	now  func() time.Time
}

func NewService(q Store, pool *pgxpool.Pool) *Service {
	return &Service{q: q, pool: pool, now: time.Now}
}

func (s *Service) withTx(ctx context.Context, fn func(Store) error) error {
	if s.pool == nil {
		return fn(s.q)
	}
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx, ok := s.q.(*db.Queries)
	if !ok {
		return fn(s.q)
	}
	if err := fn(qtx.WithTx(tx)); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	return nil
}

func (s *Service) ListDiscounts(
	ctx context.Context,
	_ *connect.Request[posv1.ListDiscountsRequest],
) (*connect.Response[posv1.ListDiscountsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	rows, err := s.q.ListDiscounts(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	catRows, err := s.q.ListAllDiscountCategories(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	prodRows, err := s.q.ListAllDiscountProducts(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	catMap := map[uuid.UUID][]string{}
	for _, r := range catRows {
		catMap[r.DiscountID] = append(catMap[r.DiscountID], r.CategoryID.String())
	}
	prodMap := map[uuid.UUID][]string{}
	for _, r := range prodRows {
		prodMap[r.DiscountID] = append(prodMap[r.DiscountID], r.ProductID.String())
	}

	out := make([]*posv1.Discount, 0, len(rows))
	for _, d := range rows {
		out = append(out, toProto(d, catMap[d.ID], prodMap[d.ID]))
	}
	return connect.NewResponse(&posv1.ListDiscountsResponse{Discounts: out}), nil
}

type validatedInput struct {
	name        string
	description string
	isActive    bool
	dtype       string
	value       int64
	maxAmt      pgtype.Int8
	minAmt      pgtype.Int8
	scope       string
	trigger     string
	couponCode  pgtype.Text
	showInPos   bool
	usageLimit  pgtype.Int4
	startsAt    time.Time
	endsAt      pgtype.Timestamptz
	daysOfWeek  int16
	timeStart   string
	timeEnd     string
	catIDs      []uuid.UUID
	prodIDs     []uuid.UUID
}

func validateDiscountInput(
	ctx context.Context,
	q Store,
	storeID int32,
	name, description string,
	isActive bool,
	dtypeEnum posv1.DiscountType,
	value, maxAmt, minAmt int64,
	scopeEnum posv1.DiscountScope,
	triggerEnum posv1.DiscountTrigger,
	couponRaw string,
	showInPos bool,
	usageLimit int32,
	startsRaw, endsRaw string,
	daysOfWeek int32,
	timeStart, timeEnd string,
	catStrs, prodStrs []string,
) (validatedInput, error) {
	var v validatedInput
	v.name = strings.TrimSpace(name)
	if v.name == "" {
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("nama diskon wajib diisi"))
	}
	v.description = strings.TrimSpace(description)
	v.isActive = isActive

	switch dtypeEnum {
	case posv1.DiscountType_PERCENT:
		v.dtype = "percent"
		if value < 1 || value > 100 {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("persentase diskon harus antara 1 dan 100"))
		}
	case posv1.DiscountType_FIXED:
		v.dtype = "fixed"
		if value <= 0 || value > maxFixedDiscount {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("nominal diskon tidak valid"))
		}
	default:
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("tipe diskon tidak valid"))
	}
	v.value = value

	if maxAmt > 0 && v.dtype == "percent" {
		v.maxAmt = pgtype.Int8{Int64: maxAmt, Valid: true}
	}
	if minAmt > 0 {
		v.minAmt = pgtype.Int8{Int64: minAmt, Valid: true}
	}

	switch scopeEnum {
	case posv1.DiscountScope_ALL:
		v.scope = "all"
	case posv1.DiscountScope_CATEGORIES:
		v.scope = "categories"
		if len(catStrs) == 0 {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("pilih minimal satu kategori"))
		}
		for _, s := range catStrs {
			id, err := uuid.Parse(s)
			if err != nil {
				return v, connect.NewError(connect.CodeInvalidArgument, errors.New("category_id tidak valid"))
			}
			if _, err := q.GetProductCategory(ctx, db.GetProductCategoryParams{ID: id, StoreID: storeID}); errors.Is(err, pgx.ErrNoRows) {
				return v, connect.NewError(connect.CodeNotFound, errors.New("kategori tidak ditemukan"))
			} else if err != nil {
				return v, connect.NewError(connect.CodeInternal, err)
			}
			v.catIDs = append(v.catIDs, id)
		}
	case posv1.DiscountScope_PRODUCTS:
		v.scope = "products"
		if len(prodStrs) == 0 {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("pilih minimal satu produk"))
		}
		for _, s := range prodStrs {
			id, err := uuid.Parse(s)
			if err != nil {
				return v, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id tidak valid"))
			}
			if _, err := q.GetProductAnyStatus(ctx, db.GetProductAnyStatusParams{ID: id, StoreID: storeID}); errors.Is(err, pgx.ErrNoRows) {
				return v, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
			} else if err != nil {
				return v, connect.NewError(connect.CodeInternal, err)
			}
			v.prodIDs = append(v.prodIDs, id)
		}
	default:
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("cakupan diskon tidak valid"))
	}

	switch triggerEnum {
	case posv1.DiscountTrigger_AUTO:
		v.trigger = "auto"
		v.showInPos = true
	case posv1.DiscountTrigger_COUPON:
		v.trigger = "coupon"
		v.showInPos = showInPos
		code := strings.ToUpper(strings.TrimSpace(couponRaw))
		if code == "" {
			if !showInPos {
				return v, connect.NewError(connect.CodeInvalidArgument, errors.New("kode kupon wajib diisi untuk kupon rahasia"))
			}
		} else {
			if !couponRegex.MatchString(code) {
				return v, connect.NewError(connect.CodeInvalidArgument, errors.New("kode kupon harus 3-20 karakter (A-Z, 0-9, atau -)"))
			}
			v.couponCode = pgtype.Text{String: code, Valid: true}
		}
	default:
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("pemicu diskon tidak valid"))
	}

	if usageLimit > 0 {
		v.usageLimit = pgtype.Int4{Int32: usageLimit, Valid: true}
	}

	if strings.TrimSpace(startsRaw) == "" {
		v.startsAt = time.Now().UTC()
	} else {
		t, err := time.Parse(time.RFC3339, startsRaw)
		if err != nil {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal mulai tidak valid"))
		}
		v.startsAt = t.UTC()
	}

	if strings.TrimSpace(endsRaw) != "" {
		t, err := time.Parse(time.RFC3339, endsRaw)
		if err != nil {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("format tanggal selesai tidak valid"))
		}
		if !t.After(v.startsAt) {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("tanggal selesai harus setelah tanggal mulai"))
		}
		v.endsAt = pgtype.Timestamptz{Time: t.UTC(), Valid: true}
	}

	if daysOfWeek < 0 || daysOfWeek > 127 {
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("hari berlaku tidak valid"))
	}
	v.daysOfWeek = int16(daysOfWeek)

	ts := strings.TrimSpace(timeStart)
	te := strings.TrimSpace(timeEnd)
	if (ts != "" && te == "") || (ts == "" && te != "") {
		return v, connect.NewError(connect.CodeInvalidArgument, errors.New("jam mulai dan jam selesai harus diisi keduanya"))
	}
	if ts != "" {
		if _, ok := parseHHMM(ts); !ok {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("format jam mulai harus HH:MM"))
		}
		if _, ok := parseHHMM(te); !ok {
			return v, connect.NewError(connect.CodeInvalidArgument, errors.New("format jam selesai harus HH:MM"))
		}
	}
	v.timeStart = ts
	v.timeEnd = te

	return v, nil
}

func (s *Service) CreateDiscount(
	ctx context.Context,
	req *connect.Request[posv1.CreateDiscountRequest],
) (*connect.Response[posv1.CreateDiscountResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)
	m := req.Msg

	v, err := validateDiscountInput(
		ctx, s.q, storeID,
		m.Name, m.Description, m.IsActive,
		m.Type, m.Value, m.MaxDiscountAmount, m.MinPurchaseAmount,
		m.Scope, m.Trigger, m.CouponCode, m.ShowInPos, m.UsageLimit,
		m.StartsAt, m.EndsAt, m.DaysOfWeek, m.TimeStart, m.TimeEnd,
		m.CategoryIds, m.ProductIds,
	)
	if err != nil {
		return nil, err
	}

	var created db.Discount
	err = s.withTx(ctx, func(q Store) error {
		var createErr error
		created, createErr = q.CreateDiscount(ctx, db.CreateDiscountParams{
			StoreID:           storeID,
			Name:              v.name,
			Description:       v.description,
			IsActive:          v.isActive,
			Type:              v.dtype,
			Value:             v.value,
			MaxDiscountAmount: v.maxAmt,
			MinPurchaseAmount: v.minAmt,
			Scope:             v.scope,
			Trigger:           v.trigger,
			CouponCode:        v.couponCode,
			ShowInPos:         v.showInPos,
			UsageLimit:        v.usageLimit,
			StartsAt:          pgtype.Timestamptz{Time: v.startsAt, Valid: true},
			EndsAt:            v.endsAt,
			DaysOfWeek:        v.daysOfWeek,
			TimeStart:         v.timeStart,
			TimeEnd:           v.timeEnd,
			CreatedBy:         pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		})
		if isUniqueViolation(createErr) {
			return connect.NewError(connect.CodeAlreadyExists, errors.New("kode kupon sudah dipakai diskon lain"))
		}
		if createErr != nil {
			return connect.NewError(connect.CodeInternal, createErr)
		}
		for _, cid := range v.catIDs {
			if err := q.AddDiscountCategory(ctx, db.AddDiscountCategoryParams{StoreID: storeID, DiscountID: created.ID, CategoryID: cid}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
		for _, pid := range v.prodIDs {
			if err := q.AddDiscountProduct(ctx, db.AddDiscountProductParams{StoreID: storeID, DiscountID: created.ID, ProductID: pid}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.CreateDiscountResponse{
		Discount: toProto(created, m.CategoryIds, m.ProductIds),
	}), nil
}

func (s *Service) UpdateDiscount(
	ctx context.Context,
	req *connect.Request[posv1.UpdateDiscountRequest],
) (*connect.Response[posv1.UpdateDiscountResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	m := req.Msg
	id, err := uuid.Parse(strings.TrimSpace(m.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id diskon bukan UUID valid"))
	}

	v, err := validateDiscountInput(
		ctx, s.q, storeID,
		m.Name, m.Description, m.IsActive,
		m.Type, m.Value, m.MaxDiscountAmount, m.MinPurchaseAmount,
		m.Scope, m.Trigger, m.CouponCode, m.ShowInPos, m.UsageLimit,
		m.StartsAt, m.EndsAt, m.DaysOfWeek, m.TimeStart, m.TimeEnd,
		m.CategoryIds, m.ProductIds,
	)
	if err != nil {
		return nil, err
	}

	var updated db.Discount
	err = s.withTx(ctx, func(q Store) error {
		var upErr error
		updated, upErr = q.UpdateDiscount(ctx, db.UpdateDiscountParams{
			ID:                id,
			Name:              v.name,
			Description:       v.description,
			IsActive:          v.isActive,
			Type:              v.dtype,
			Value:             v.value,
			MaxDiscountAmount: v.maxAmt,
			MinPurchaseAmount: v.minAmt,
			Scope:             v.scope,
			Trigger:           v.trigger,
			CouponCode:        v.couponCode,
			ShowInPos:         v.showInPos,
			UsageLimit:        v.usageLimit,
			StartsAt:          pgtype.Timestamptz{Time: v.startsAt, Valid: true},
			EndsAt:            v.endsAt,
			DaysOfWeek:        v.daysOfWeek,
			TimeStart:         v.timeStart,
			TimeEnd:           v.timeEnd,
			StoreID:           storeID,
		})
		if errors.Is(upErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("diskon tidak ditemukan"))
		}
		if isUniqueViolation(upErr) {
			return connect.NewError(connect.CodeAlreadyExists, errors.New("kode kupon sudah dipakai diskon lain"))
		}
		if upErr != nil {
			return connect.NewError(connect.CodeInternal, upErr)
		}

		if err := q.ClearDiscountCategories(ctx, db.ClearDiscountCategoriesParams{DiscountID: id, StoreID: storeID}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		if err := q.ClearDiscountProducts(ctx, db.ClearDiscountProductsParams{DiscountID: id, StoreID: storeID}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}
		for _, cid := range v.catIDs {
			if err := q.AddDiscountCategory(ctx, db.AddDiscountCategoryParams{StoreID: storeID, DiscountID: id, CategoryID: cid}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
		for _, pid := range v.prodIDs {
			if err := q.AddDiscountProduct(ctx, db.AddDiscountProductParams{StoreID: storeID, DiscountID: id, ProductID: pid}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.UpdateDiscountResponse{
		Discount: toProto(updated, m.CategoryIds, m.ProductIds),
	}), nil
}

func (s *Service) SetDiscountActive(
	ctx context.Context,
	req *connect.Request[posv1.SetDiscountActiveRequest],
) (*connect.Response[posv1.SetDiscountActiveResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id diskon bukan UUID valid"))
	}
	row, err := s.q.SetDiscountActive(ctx, db.SetDiscountActiveParams{
		ID:       id,
		IsActive: req.Msg.IsActive,
		StoreID:  storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("diskon tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.SetDiscountActiveResponse{
		Discount: toProto(row, nil, nil),
	}), nil
}

func (s *Service) DeleteDiscount(
	ctx context.Context,
	req *connect.Request[posv1.DeleteDiscountRequest],
) (*connect.Response[posv1.DeleteDiscountResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	id, err := uuid.Parse(strings.TrimSpace(req.Msg.Id))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id diskon bukan UUID valid"))
	}
	_, err = s.q.SoftDeleteDiscount(ctx, db.SoftDeleteDiscountParams{ID: id, StoreID: storeID})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("diskon tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.DeleteDiscountResponse{}), nil
}

func (s *Service) buildCartLines(ctx context.Context, storeID int32, items []*posv1.SaleItemInput) ([]CartLine, error) {
	var cart []CartLine
	for _, it := range items {
		if it.Qty <= 0 {
			continue
		}
		pid, err := uuid.Parse(it.ProductId)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id tidak valid"))
		}
		p, err := s.q.GetProductAnyStatus(ctx, db.GetProductAnyStatusParams{ID: pid, StoreID: storeID})
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		if !p.IsActive || p.ArchivedAt.Valid {
			return nil, connect.NewError(connect.CodeFailedPrecondition, fmt.Errorf("Produk %s sudah diarsipkan", p.Name))
		}
		var catID uuid.UUID
		if p.CategoryID.Valid {
			catID = uuid.UUID(p.CategoryID.Bytes)
		}
		cart = append(cart, CartLine{
			ProductID:  p.ID,
			CategoryID: catID,
			UnitPrice:  p.Price,
			Qty:        it.Qty,
		})
	}
	return cart, nil
}

func (s *Service) PreviewCart(
	ctx context.Context,
	req *connect.Request[posv1.PreviewCartRequest],
) (*connect.Response[posv1.PreviewCartResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	if strings.TrimSpace(req.Msg.SelectedDiscountId) != "" && strings.TrimSpace(req.Msg.CouponCode) != "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("hanya boleh memilih salah satu: promo atau kode kupon"))
	}
	var selectedID uuid.UUID
	if raw := strings.TrimSpace(req.Msg.SelectedDiscountId); raw != "" {
		parsed, err := uuid.Parse(raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("selected_discount_id bukan UUID valid"))
		}
		selectedID = parsed
	}
	if len(req.Msg.Items) == 0 {
		return connect.NewResponse(&posv1.PreviewCartResponse{}), nil
	}

	cart, err := s.buildCartLines(ctx, storeID, req.Msg.Items)
	if err != nil {
		return nil, err
	}

	rules, err := LoadRules(ctx, s.q, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	res := CalculateDiscountWithSelection(s.now(), cart, rules, req.Msg.CouponCode, selectedID)
	var applied *posv1.AppliedDiscountInfo
	if res.Applied != nil {
		applied = &posv1.AppliedDiscountInfo{
			Id:         res.Applied.ID.String(),
			Name:       res.Applied.Name,
			Amount:     res.Applied.Amount,
			CouponCode: res.Applied.CouponCode,
		}
	}

	return connect.NewResponse(&posv1.PreviewCartResponse{
		Subtotal:        res.Subtotal,
		AppliedDiscount: applied,
		Total:           res.Total,
		CouponError:     res.CouponError,
		CouponNotice:    res.CouponNotice,
	}), nil
}

type categoryLister interface {
	ListProductCategories(ctx context.Context, storeID int32) ([]db.ProductCategory, error)
}

type auditLister interface {
	ListDiscountUsageAudit(ctx context.Context, storeID int32) ([]db.ListDiscountUsageAuditRow, error)
}

func (s *Service) ListAvailableDiscounts(
	ctx context.Context,
	req *connect.Request[posv1.ListAvailableDiscountsRequest],
) (*connect.Response[posv1.ListAvailableDiscountsResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	if len(req.Msg.Items) == 0 {
		return connect.NewResponse(&posv1.ListAvailableDiscountsResponse{}), nil
	}

	cart, err := s.buildCartLines(ctx, storeID, req.Msg.Items)
	if err != nil {
		return nil, err
	}
	rules, err := LoadRules(ctx, s.q, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	catNames := map[uuid.UUID]string{}
	if cl, ok := s.q.(categoryLister); ok {
		if cats, cErr := cl.ListProductCategories(ctx, storeID); cErr == nil {
			for _, c := range cats {
				catNames[c.ID] = c.Name
			}
		}
	}

	avail, bestAuto := EvaluateAvailableDiscounts(s.now(), cart, rules)
	out := make([]*posv1.AvailableDiscount, 0, len(avail))
	for _, a := range avail {
		dtype := posv1.DiscountType_PERCENT
		if a.Rule.Type == "fixed" {
			dtype = posv1.DiscountType_FIXED
		}
		scope := posv1.DiscountScope_ALL
		scopeSummary := "Semua produk"
		switch a.Rule.Scope {
		case "categories":
			scope = posv1.DiscountScope_CATEGORIES
			var names []string
			for cid := range a.Rule.CategoryIDs {
				if n, ok := catNames[cid]; ok && n != "" {
					names = append(names, n)
				}
			}
			if len(names) > 0 {
				scopeSummary = "kategori " + strings.Join(names, ", ")
			} else {
				scopeSummary = fmt.Sprintf("%d kategori", len(a.Rule.CategoryIDs))
			}
		case "products":
			scope = posv1.DiscountScope_PRODUCTS
			scopeSummary = fmt.Sprintf("%d produk", len(a.Rule.ProductIDs))
		}
		var maxAmt, minAmt int64
		if a.Rule.MaxDiscountAmount != nil {
			maxAmt = *a.Rule.MaxDiscountAmount
		}
		if a.Rule.MinPurchaseAmount != nil {
			minAmt = *a.Rule.MinPurchaseAmount
		}
		out = append(out, &posv1.AvailableDiscount{
			Id:                a.Rule.ID.String(),
			Name:              a.Rule.Name,
			Description:       a.Rule.Description,
			Type:              dtype,
			Value:             a.Rule.Value,
			MaxDiscountAmount: maxAmt,
			MinPurchaseAmount: minAmt,
			Scope:             scope,
			EstimatedAmount:   a.EstimatedAmount,
			Eligible:          a.Eligible,
			IneligibleReason:  a.IneligibleReason,
			RemainingQuota:    a.RemainingQuota,
			HasQuotaLimit:     a.HasQuotaLimit,
			ScopeSummary:      scopeSummary,
		})
	}

	var autoProto *posv1.AppliedDiscountInfo
	if bestAuto != nil {
		autoProto = &posv1.AppliedDiscountInfo{
			Id:     bestAuto.ID.String(),
			Name:   bestAuto.Name,
			Amount: bestAuto.Amount,
		}
	}

	return connect.NewResponse(&posv1.ListAvailableDiscountsResponse{
		Discounts:    out,
		AutoDiscount: autoProto,
	}), nil
}

func (s *Service) GetDiscountUsageAudit(
	ctx context.Context,
	_ *connect.Request[posv1.GetDiscountUsageAuditRequest],
) (*connect.Response[posv1.GetDiscountUsageAuditResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	al, ok := s.q.(auditLister)
	if !ok {
		return connect.NewResponse(&posv1.GetDiscountUsageAuditResponse{}), nil
	}
	rows, err := al.ListDiscountUsageAudit(ctx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	items := make([]*posv1.DiscountUsageAuditItem, 0, len(rows))
	for _, r := range rows {
		did := ""
		if r.DiscountID.Valid {
			did = uuid.UUID(r.DiscountID.Bytes).String()
		}
		items = append(items, &posv1.DiscountUsageAuditItem{
			DiscountId:          did,
			DiscountName:        r.DiscountName,
			CashierId:           r.CashierID.String(),
			CashierName:         r.CashierName,
			UsageCount:          r.UsageCount,
			TotalDiscountAmount: r.TotalDiscountAmount,
		})
	}
	return connect.NewResponse(&posv1.GetDiscountUsageAuditResponse{Items: items}), nil
}

// LoadRules memuat seluruh diskon non-deleted milik storeID beserta cakupan kategori/produk.
func LoadRules(ctx context.Context, q interface {
	ListDiscounts(ctx context.Context, storeID int32) ([]db.Discount, error)
	ListAllDiscountCategories(ctx context.Context, storeID int32) ([]db.DiscountCategory, error)
	ListAllDiscountProducts(ctx context.Context, storeID int32) ([]db.DiscountProduct, error)
}, storeID int32) ([]Rule, error) {
	rows, err := q.ListDiscounts(ctx, storeID)
	if err != nil {
		return nil, err
	}
	catRows, err := q.ListAllDiscountCategories(ctx, storeID)
	if err != nil {
		return nil, err
	}
	prodRows, err := q.ListAllDiscountProducts(ctx, storeID)
	if err != nil {
		return nil, err
	}

	catMap := map[uuid.UUID]map[uuid.UUID]bool{}
	for _, r := range catRows {
		if catMap[r.DiscountID] == nil {
			catMap[r.DiscountID] = map[uuid.UUID]bool{}
		}
		catMap[r.DiscountID][r.CategoryID] = true
	}
	prodMap := map[uuid.UUID]map[uuid.UUID]bool{}
	for _, r := range prodRows {
		if prodMap[r.DiscountID] == nil {
			prodMap[r.DiscountID] = map[uuid.UUID]bool{}
		}
		prodMap[r.DiscountID][r.ProductID] = true
	}

	out := make([]Rule, 0, len(rows))
	for _, d := range rows {
		var maxAmt *int64
		if d.MaxDiscountAmount.Valid {
			v := d.MaxDiscountAmount.Int64
			maxAmt = &v
		}
		var minAmt *int64
		if d.MinPurchaseAmount.Valid {
			v := d.MinPurchaseAmount.Int64
			minAmt = &v
		}
		var limit *int32
		if d.UsageLimit.Valid {
			v := d.UsageLimit.Int32
			limit = &v
		}
		var endsAt *time.Time
		if d.EndsAt.Valid {
			t := d.EndsAt.Time
			endsAt = &t
		}
		out = append(out, Rule{
			ID:                d.ID,
			Name:              d.Name,
			Description:       d.Description,
			IsActive:          d.IsActive,
			Type:              d.Type,
			Value:             d.Value,
			MaxDiscountAmount: maxAmt,
			MinPurchaseAmount: minAmt,
			Scope:             d.Scope,
			Trigger:           d.Trigger,
			CouponCode:        d.CouponCode.String,
			ShowInPOS:         d.ShowInPos,
			UsageLimit:        limit,
			UsedCount:         d.UsedCount,
			StartsAt:          d.StartsAt.Time,
			EndsAt:            endsAt,
			DaysOfWeek:        d.DaysOfWeek,
			TimeStart:         d.TimeStart,
			TimeEnd:           d.TimeEnd,
			CategoryIDs:       catMap[d.ID],
			ProductIDs:        prodMap[d.ID],
		})
	}
	return out, nil
}

func isUniqueViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505"
}

func toProto(d db.Discount, catIDs, prodIDs []string) *posv1.Discount {
	dtype := posv1.DiscountType_PERCENT
	if d.Type == "fixed" {
		dtype = posv1.DiscountType_FIXED
	}
	scope := posv1.DiscountScope_ALL
	if d.Scope == "categories" {
		scope = posv1.DiscountScope_CATEGORIES
	} else if d.Scope == "products" {
		scope = posv1.DiscountScope_PRODUCTS
	}
	trigger := posv1.DiscountTrigger_AUTO
	if d.Trigger == "coupon" {
		trigger = posv1.DiscountTrigger_COUPON
	}
	startsAt := ""
	if d.StartsAt.Valid {
		startsAt = d.StartsAt.Time.UTC().Format(time.RFC3339)
	}
	endsAt := ""
	if d.EndsAt.Valid {
		endsAt = d.EndsAt.Time.UTC().Format(time.RFC3339)
	}
	createdAt := ""
	if d.CreatedAt.Valid {
		createdAt = d.CreatedAt.Time.UTC().Format(time.RFC3339)
	}

	return &posv1.Discount{
		Id:                d.ID.String(),
		Name:              d.Name,
		Description:       d.Description,
		IsActive:          d.IsActive,
		Type:              dtype,
		Value:             d.Value,
		MaxDiscountAmount: d.MaxDiscountAmount.Int64,
		MinPurchaseAmount: d.MinPurchaseAmount.Int64,
		Scope:             scope,
		Trigger:           trigger,
		CouponCode:        d.CouponCode.String,
		UsageLimit:        d.UsageLimit.Int32,
		UsedCount:         d.UsedCount,
		StartsAt:          startsAt,
		EndsAt:            endsAt,
		DaysOfWeek:        int32(d.DaysOfWeek),
		TimeStart:         d.TimeStart,
		TimeEnd:           d.TimeEnd,
		CategoryIds:       catIDs,
		ProductIds:        prodIDs,
		CreatedAt:         createdAt,
		ShowInPos:         d.ShowInPos,
	}
}
