package product

import (
	"context"
	"errors"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	maxStockQuantity     = 1_000_000
	defaultMovementLimit = 20
	maxMovementLimit     = 100
)

func (s *Service) withTxStore(ctx context.Context, fn func(Store) error) error {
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

func (s *Service) AddStock(
	ctx context.Context,
	req *connect.Request[posv1.AddStockRequest],
) (*connect.Response[posv1.AddStockResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)

	pid, err := uuid.Parse(strings.TrimSpace(req.Msg.ProductId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id bukan UUID valid"))
	}
	if req.Msg.Quantity <= 0 || req.Msg.Quantity > maxStockQuantity {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("jumlah stok masuk harus antara 1 dan 1.000.000"))
	}

	var updated db.Product
	var mov db.StockMovement
	err = s.withTxStore(ctx, func(q Store) error {
		cur, getErr := q.GetProductForUpdate(ctx, db.GetProductForUpdateParams{ID: pid, StoreID: storeID})
		if errors.Is(getErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if getErr != nil {
			return connect.NewError(connect.CodeInternal, getErr)
		}
		if !cur.TrackStock {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pelacakan stok belum diaktifkan untuk produk ini"))
		}
		if int64(cur.StockQuantity)+int64(req.Msg.Quantity) > maxStockQuantity {
			return connect.NewError(connect.CodeInvalidArgument, errors.New("total stok melebihi batas maksimum"))
		}

		var upErr error
		updated, upErr = q.UpdateProductStockDelta(ctx, db.UpdateProductStockDeltaParams{
			ID:      pid,
			StoreID: storeID,
			Delta:   req.Msg.Quantity,
		})
		if upErr != nil {
			return connect.NewError(connect.CodeInternal, upErr)
		}

		var movErr error
		mov, movErr = q.InsertStockMovement(ctx, db.InsertStockMovementParams{
			StoreID:       storeID,
			ProductID:     pid,
			Type:          "restock",
			QuantityDelta: req.Msg.Quantity,
			QuantityAfter: updated.StockQuantity,
			Note:          strings.TrimSpace(req.Msg.Note),
			CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		})
		if movErr != nil {
			return connect.NewError(connect.CodeInternal, movErr)
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.AddStockResponse{
		Product:  toProto(updated),
		Movement: movementToProto(mov, caller.Name),
	}), nil
}

func (s *Service) AdjustStock(
	ctx context.Context,
	req *connect.Request[posv1.AdjustStockRequest],
) (*connect.Response[posv1.AdjustStockResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)

	pid, err := uuid.Parse(strings.TrimSpace(req.Msg.ProductId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id bukan UUID valid"))
	}
	if req.Msg.NewQuantity < 0 || req.Msg.NewQuantity > maxStockQuantity {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("jumlah stok harus antara 0 dan 1.000.000"))
	}
	note := strings.TrimSpace(req.Msg.Note)
	if note == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("catatan wajib diisi untuk koreksi stok"))
	}

	var updated db.Product
	var mov db.StockMovement
	err = s.withTxStore(ctx, func(q Store) error {
		cur, getErr := q.GetProductForUpdate(ctx, db.GetProductForUpdateParams{ID: pid, StoreID: storeID})
		if errors.Is(getErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if getErr != nil {
			return connect.NewError(connect.CodeInternal, getErr)
		}
		if !cur.TrackStock {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("pelacakan stok belum diaktifkan untuk produk ini"))
		}

		delta := req.Msg.NewQuantity - cur.StockQuantity
		var upErr error
		updated, upErr = q.SetProductStockAbsolute(ctx, db.SetProductStockAbsoluteParams{
			ID:            pid,
			StoreID:       storeID,
			StockQuantity: req.Msg.NewQuantity,
		})
		if upErr != nil {
			return connect.NewError(connect.CodeInternal, upErr)
		}

		var movErr error
		mov, movErr = q.InsertStockMovement(ctx, db.InsertStockMovementParams{
			StoreID:       storeID,
			ProductID:     pid,
			Type:          "adjustment",
			QuantityDelta: delta,
			QuantityAfter: updated.StockQuantity,
			Note:          note,
			CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
		})
		if movErr != nil {
			return connect.NewError(connect.CodeInternal, movErr)
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.AdjustStockResponse{
		Product:  toProto(updated),
		Movement: movementToProto(mov, caller.Name),
	}), nil
}

func (s *Service) UpdateStockSettings(
	ctx context.Context,
	req *connect.Request[posv1.UpdateStockSettingsRequest],
) (*connect.Response[posv1.UpdateStockSettingsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller, _ := auth.FromContext(ctx)

	pid, err := uuid.Parse(strings.TrimSpace(req.Msg.ProductId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id bukan UUID valid"))
	}
	if req.Msg.LowStockThreshold < 0 || req.Msg.LowStockThreshold > maxStockQuantity {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("ambang stok menipis tidak valid"))
	}
	if req.Msg.InitialStock < 0 || req.Msg.InitialStock > maxStockQuantity {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("stok awal tidak valid"))
	}

	var updated db.Product
	err = s.withTxStore(ctx, func(q Store) error {
		cur, getErr := q.GetProductForUpdate(ctx, db.GetProductForUpdateParams{ID: pid, StoreID: storeID})
		if errors.Is(getErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if getErr != nil {
			return connect.NewError(connect.CodeInternal, getErr)
		}

		var upErr error
		updated, upErr = q.UpdateProductStockSettings(ctx, db.UpdateProductStockSettingsParams{
			ID:                pid,
			StoreID:           storeID,
			TrackStock:        req.Msg.TrackStock,
			LowStockThreshold: req.Msg.LowStockThreshold,
		})
		if upErr != nil {
			return connect.NewError(connect.CodeInternal, upErr)
		}

		// Saat track_stock pertama kali diaktifkan, boleh set stok awal (movement initial).
		if !cur.TrackStock && req.Msg.TrackStock && req.Msg.InitialStock > 0 {
			updated, upErr = q.SetProductStockAbsolute(ctx, db.SetProductStockAbsoluteParams{
				ID:            pid,
				StoreID:       storeID,
				StockQuantity: req.Msg.InitialStock,
			})
			if upErr != nil {
				return connect.NewError(connect.CodeInternal, upErr)
			}
			if _, movErr := q.InsertStockMovement(ctx, db.InsertStockMovementParams{
				StoreID:       storeID,
				ProductID:     pid,
				Type:          "initial",
				QuantityDelta: req.Msg.InitialStock,
				QuantityAfter: updated.StockQuantity,
				Note:          "Stok awal",
				CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
			}); movErr != nil {
				return connect.NewError(connect.CodeInternal, movErr)
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return connect.NewResponse(&posv1.UpdateStockSettingsResponse{
		Product: toProto(updated),
	}), nil
}

func (s *Service) ListStockMovements(
	ctx context.Context,
	req *connect.Request[posv1.ListStockMovementsRequest],
) (*connect.Response[posv1.ListStockMovementsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	pid, err := uuid.Parse(strings.TrimSpace(req.Msg.ProductId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id bukan UUID valid"))
	}

	limit := req.Msg.Limit
	if limit <= 0 {
		limit = defaultMovementLimit
	}
	if limit > maxMovementLimit {
		limit = maxMovementLimit
	}

	var beforeTime pgtype.Timestamptz
	if raw := strings.TrimSpace(req.Msg.Cursor); raw != "" {
		t, err := time.Parse(time.RFC3339Nano, raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("cursor tidak valid"))
		}
		beforeTime = pgtype.Timestamptz{Time: t, Valid: true}
	}

	rows, err := s.q.ListStockMovements(ctx, db.ListStockMovementsParams{
		ProductID:  pid,
		StoreID:    storeID,
		BeforeTime: beforeTime,
		MaxRows:    limit + 1,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	nextCursor := ""
	if int32(len(rows)) > limit {
		rows = rows[:limit]
		last := rows[len(rows)-1]
		if last.CreatedAt.Valid {
			nextCursor = last.CreatedAt.Time.UTC().Format(time.RFC3339Nano)
		}
	}

	out := make([]*posv1.StockMovement, 0, len(rows))
	for _, r := range rows {
		refID := ""
		if r.ReferenceID.Valid {
			refID = uuid.UUID(r.ReferenceID.Bytes).String()
		}
		createdAt := ""
		if r.CreatedAt.Valid {
			createdAt = r.CreatedAt.Time.UTC().Format(time.RFC3339)
		}
		out = append(out, &posv1.StockMovement{
			Id:            r.ID.String(),
			ProductId:     r.ProductID.String(),
			Type:          r.Type,
			QuantityDelta: r.QuantityDelta,
			QuantityAfter: r.QuantityAfter,
			Note:          r.Note,
			ReferenceId:   refID,
			CreatedByName: r.CreatedByName,
			CreatedAt:     createdAt,
		})
	}

	return connect.NewResponse(&posv1.ListStockMovementsResponse{
		Movements:  out,
		NextCursor: nextCursor,
	}), nil
}

func movementToProto(m db.StockMovement, createdByName string) *posv1.StockMovement {
	refID := ""
	if m.ReferenceID.Valid {
		refID = uuid.UUID(m.ReferenceID.Bytes).String()
	}
	createdAt := ""
	if m.CreatedAt.Valid {
		createdAt = m.CreatedAt.Time.UTC().Format(time.RFC3339)
	}
	return &posv1.StockMovement{
		Id:            m.ID.String(),
		ProductId:     m.ProductID.String(),
		Type:          m.Type,
		QuantityDelta: m.QuantityDelta,
		QuantityAfter: m.QuantityAfter,
		Note:          m.Note,
		ReferenceId:   refID,
		CreatedByName: createdByName,
		CreatedAt:     createdAt,
	}
}
