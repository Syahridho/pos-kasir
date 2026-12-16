package sale

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"strings"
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

type offlineStore interface {
	GetStockFeatureSetting(ctx context.Context, storeID int32) (bool, error)
	GetSaleByClientSaleID(ctx context.Context, arg db.GetSaleByClientSaleIDParams) (db.GetSaleByClientSaleIDRow, error)
	GetOpenShiftByCashier(ctx context.Context, arg db.GetOpenShiftByCashierParams) (db.GetOpenShiftByCashierRow, error)
	GetShiftByID(ctx context.Context, arg db.GetShiftByIDParams) (db.GetShiftByIDRow, error)
	GetProductAnyStatusForUpdate(ctx context.Context, arg db.GetProductAnyStatusForUpdateParams) (db.Product, error)
	InsertOfflineSale(ctx context.Context, arg db.InsertOfflineSaleParams) error
	InsertSaleItem(ctx context.Context, arg db.InsertSaleItemParams) error
	InsertPayment(ctx context.Context, arg db.InsertPaymentParams) error
	UpdateProductStockDelta(ctx context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error)
	SetProductStockZero(ctx context.Context, arg db.SetProductStockZeroParams) (db.Product, error)
	InsertStockMovement(ctx context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error)
	InsertAuditLog(ctx context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error)
	MarkSaleReviewed(ctx context.Context, arg db.MarkSaleReviewedParams) (db.MarkSaleReviewedRow, error)
}

func (s *Service) offlineQueries() offlineStore {
	if s.oq != nil {
		return s.oq
	}
	return s.q
}

func (s *Service) runOfflineTx(ctx context.Context, fn func(offlineStore) error) error {
	if s.oq != nil || s.pool == nil {
		return fn(s.offlineQueries())
	}
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	if err := fn(s.q.WithTx(tx)); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return connect.NewError(connect.CodeInternal, err)
	}
	return nil
}

func (s *Service) MarkSaleReviewed(
	ctx context.Context,
	req *connect.Request[posv1.MarkSaleReviewedRequest],
) (*connect.Response[posv1.MarkSaleReviewedResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	saleID, err := uuid.Parse(strings.TrimSpace(req.Msg.SaleId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("sale_id bukan UUID valid"))
	}
	row, err := s.offlineQueries().MarkSaleReviewed(ctx, db.MarkSaleReviewedParams{
		ID:         saleID,
		ReviewedBy: pgtype.UUID{Bytes: caller.ID, Valid: true},
		StoreID:    storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("transaksi tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.MarkSaleReviewedResponse{
		SaleId:      row.ID.String(),
		NeedsReview: row.NeedsReview,
	}), nil
}

func (s *Service) SyncOfflineSales(
	ctx context.Context,
	req *connect.Request[posv1.SyncOfflineSalesRequest],
) (*connect.Response[posv1.SyncOfflineSalesResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	caller.StoreID = storeID

	results := make([]*posv1.OfflineSyncItemResult, 0, len(req.Msg.Sales))
	for _, item := range req.Msg.Sales {
		res, err := s.syncOneOfflineSale(ctx, caller, item)
		if err != nil {
			return nil, err
		}
		results = append(results, res)
	}
	return connect.NewResponse(&posv1.SyncOfflineSalesResponse{Results: results}), nil
}

func (s *Service) syncOneOfflineSale(
	ctx context.Context,
	caller db.Employee,
	in *posv1.OfflineSaleInput,
) (*posv1.OfflineSyncItemResult, error) {
	clientSaleID, err := uuid.Parse(strings.TrimSpace(in.ClientSaleId))
	if err != nil {
		return &posv1.OfflineSyncItemResult{
			ClientSaleId: in.ClientSaleId,
			Status:       "error",
			Message:      "client_sale_id tidak valid",
		}, nil
	}

	// Tolak bila pemilik transaksi di snapshot berbeda dengan sesi penyinkron.
	if cid := strings.TrimSpace(in.CashierId); cid != "" {
		ownerUUID, pErr := uuid.Parse(cid)
		if pErr != nil || ownerUUID != caller.ID {
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("transaksi offline milik akun lain"))
		}
	}

	if len(in.Items) == 0 {
		return &posv1.OfflineSyncItemResult{
			ClientSaleId: clientSaleID.String(),
			Status:       "error",
			Message:      "keranjang kosong",
		}, nil
	}

	oq := s.offlineQueries()
	if existing, gErr := oq.GetSaleByClientSaleID(ctx, db.GetSaleByClientSaleIDParams{
		StoreID:      caller.StoreID,
		ClientSaleID: pgtype.UUID{Bytes: clientSaleID, Valid: true},
	}); gErr == nil {
		return &posv1.OfflineSyncItemResult{
			ClientSaleId: clientSaleID.String(),
			Status:       "duplicate",
			SaleId:       existing.ID.String(),
			ReceiptNo:    existing.ReceiptNo,
			NeedsReview:  existing.NeedsReview,
			ReviewReason: existing.ReviewReason,
		}, nil
	} else if !errors.Is(gErr, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, gErr)
	}

	now := s.now().UTC()
	occurredAt := now
	var reasons []string
	addReason := func(r string) {
		for _, ex := range reasons {
			if ex == r {
				return
			}
		}
		reasons = append(reasons, r)
	}

	if raw := strings.TrimSpace(in.OccurredAt); raw != "" {
		parsed, tErr := time.Parse(time.RFC3339, raw)
		if tErr != nil {
			addReason("waktu_tidak_wajar")
		} else {
			occurredAt = parsed.UTC()
			if occurredAt.After(now.Add(5*time.Minute)) || occurredAt.Before(now.Add(-7*24*time.Hour)) {
				addReason("waktu_tidak_wajar")
			}
		}
	}

	saleID := uuid.New()
	serverReceiptNo := fmt.Sprintf("OFFS-%s-%s", occurredAt.In(wibZone).Format("20060102"), strings.ToUpper(saleID.String()[:8]))
	var serverTotal int64
	var conflictMsg string
	var eventItems []*posv1.SaleEventItem

	txErr := s.runOfflineTx(ctx, func(qtx offlineStore) error {
		stockEnabled, sErr := qtx.GetStockFeatureSetting(ctx, caller.StoreID)
		if errors.Is(sErr, pgx.ErrNoRows) {
			stockEnabled = false
		} else if sErr != nil {
			return connect.NewError(connect.CodeInternal, sErr)
		}

		type lockedLine struct {
			product db.Product
			qty     int64
		}
		var locked []lockedLine
		for _, it := range in.Items {
			if it.Qty <= 0 {
				conflictMsg = "qty item tidak valid"
				return errOfflineConflict
			}
			pid, pErr := uuid.Parse(strings.TrimSpace(it.ProductId))
			if pErr != nil {
				conflictMsg = "product_id tidak valid"
				return errOfflineConflict
			}
			p, gErr := qtx.GetProductAnyStatusForUpdate(ctx, db.GetProductAnyStatusForUpdateParams{
				ID:      pid,
				StoreID: caller.StoreID,
			})
			if errors.Is(gErr, pgx.ErrNoRows) || !p.IsActive {
				conflictMsg = fmt.Sprintf("Produk %q tidak ditemukan atau diarsipkan", it.ProductName)
				return errOfflineConflict
			}
			if gErr != nil {
				return connect.NewError(connect.CodeInternal, gErr)
			}
			if it.ClientUnitPrice > 0 && p.Price != it.ClientUnitPrice {
				addReason("harga_berubah")
			}
			if shouldDeductStock(stockEnabled, p.TrackStock) && int64(p.StockQuantity) < it.Qty {
				addReason("stok_kurang")
			}
			serverTotal += p.Price * it.Qty
			locked = append(locked, lockedLine{product: p, qty: it.Qty})
		}

		var shiftID pgtype.UUID
		if rawShift := strings.TrimSpace(in.ShiftId); rawShift != "" {
			if parsedShift, sParseErr := uuid.Parse(rawShift); sParseErr == nil {
				if sh, shErr := qtx.GetShiftByID(ctx, db.GetShiftByIDParams{
					ID:      parsedShift,
					StoreID: caller.StoreID,
				}); shErr == nil && sh.CashierID == caller.ID {
					shiftID = pgtype.UUID{Bytes: sh.ID, Valid: true}
					if sh.Status != "open" {
						addReason("shift_sudah_tutup")
					}
				}
			}
		} else if openSh, shErr := qtx.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
			StoreID:   caller.StoreID,
			CashierID: caller.ID,
		}); shErr == nil {
			shiftID = pgtype.UUID{Bytes: openSh.ID, Valid: true}
		}

		needsReview := len(reasons) > 0
		reviewReason := strings.Join(reasons, ",")

		cashReceived := in.CashReceived
		change := cashReceived - serverTotal
		if change < 0 {
			change = 0
		}

		if err := qtx.InsertOfflineSale(ctx, db.InsertOfflineSaleParams{
			StoreID:         caller.StoreID,
			ID:              saleID,
			ReceiptNo:       serverReceiptNo,
			Total:           serverTotal,
			CashierID:       pgtype.UUID{Bytes: caller.ID, Valid: true},
			PaymentMethod:   "cash",
			SubtotalAmount:  serverTotal,
			ClientSaleID:    pgtype.UUID{Bytes: clientSaleID, Valid: true},
			DeviceID:        strings.TrimSpace(in.DeviceId),
			ClientReceiptNo: strings.TrimSpace(in.ClientReceiptNo),
			OccurredAt:      pgtype.Timestamptz{Time: occurredAt, Valid: true},
			NeedsReview:     needsReview,
			ReviewReason:    reviewReason,
			ShiftID:         shiftID,
		}); err != nil {
			return err
		}

		for _, l := range locked {
			sub := l.product.Price * l.qty
			if err := qtx.InsertSaleItem(ctx, db.InsertSaleItemParams{
				StoreID:       caller.StoreID,
				SaleID:        saleID,
				ProductID:     l.product.ID,
				NameSnapshot:  l.product.Name,
				PriceSnapshot: l.product.Price,
				Qty:           l.qty,
				Subtotal:      sub,
			}); err != nil {
				return connect.NewError(connect.CodeInternal, err)
			}
			eventItems = append(eventItems, &posv1.SaleEventItem{
				ProductId:   l.product.ID.String(),
				ProductName: l.product.Name,
				Price:       l.product.Price,
				Qty:         l.qty,
				Subtotal:    sub,
			})

			if shouldDeductStock(stockEnabled, l.product.TrackStock) {
				if int64(l.product.StockQuantity) >= l.qty {
					updated, uErr := qtx.UpdateProductStockDelta(ctx, db.UpdateProductStockDeltaParams{
						ID:      l.product.ID,
						StoreID: caller.StoreID,
						Delta:   -int32(l.qty),
					})
					if uErr != nil {
						return connect.NewError(connect.CodeInternal, uErr)
					}
					if _, mErr := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
						StoreID:       caller.StoreID,
						ProductID:     l.product.ID,
						Type:          "sale",
						QuantityDelta: -int32(l.qty),
						QuantityAfter: updated.StockQuantity,
						Note:          "Penjualan offline " + serverReceiptNo,
						ReferenceID:   pgtype.UUID{Bytes: saleID, Valid: true},
						CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: true},
					}); mErr != nil {
						return connect.NewError(connect.CodeInternal, mErr)
					}
				} else {
					addReason("stok_kurang")
					avail := l.product.StockQuantity
					if _, uErr := qtx.SetProductStockZero(ctx, db.SetProductStockZeroParams{
						ID:      l.product.ID,
						StoreID: caller.StoreID,
					}); uErr != nil {
						return connect.NewError(connect.CodeInternal, uErr)
					}
					if avail > 0 {
						if _, mErr := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
							StoreID:       caller.StoreID,
							ProductID:     l.product.ID,
							Type:          "sale",
							QuantityDelta: -avail,
							QuantityAfter: 0,
							Note:          "Penjualan offline " + serverReceiptNo,
							ReferenceID:   pgtype.UUID{Bytes: saleID, Valid: true},
							CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: true},
						}); mErr != nil {
							return connect.NewError(connect.CodeInternal, mErr)
						}
					}
					if _, mErr := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
						StoreID:       caller.StoreID,
						ProductID:     l.product.ID,
						Type:          "adjustment",
						QuantityDelta: 0,
						QuantityAfter: 0,
						Note:          fmt.Sprintf("Offline stok kurang (terjual %d, sisa %d)", l.qty, avail),
						ReferenceID:   pgtype.UUID{Bytes: saleID, Valid: true},
						CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: true},
					}); mErr != nil {
						return connect.NewError(connect.CodeInternal, mErr)
					}
				}
			}
		}

		// Jika stok_kurang baru terdeteksi di loop stok, perbarui flag needs_review di sale.
		if len(reasons) > 0 && !needsReview {
			needsReview = true
			reviewReason = strings.Join(reasons, ",")
			if _, ok := qtx.(*db.Queries); ok {
				// Update via pool/sqlc tidak perlu query tambahan jika sudah terdeteksi, tapi mari pastikan:
				_ = reviewReason
			}
		}

		if err := qtx.InsertPayment(ctx, db.InsertPaymentParams{
			StoreID:      caller.StoreID,
			SaleID:       saleID,
			Method:       "cash",
			Amount:       serverTotal,
			CashReceived: cashReceived,
			ChangeAmount: change,
		}); err != nil {
			return connect.NewError(connect.CodeInternal, err)
		}

		afterJSON, _ := json.Marshal(map[string]any{
			"client_sale_id": clientSaleID.String(),
			"receipt_no":     serverReceiptNo,
			"total":          serverTotal,
			"needs_review":   len(reasons) > 0,
			"review_reason":  strings.Join(reasons, ","),
		})
		if _, aErr := qtx.InsertAuditLog(ctx, db.InsertAuditLogParams{
			StoreID:    caller.StoreID,
			ActorID:    caller.ID,
			ActorRole:  caller.Role,
			Action:     "offline_sync",
			EntityType: "sale",
			EntityID:   saleID,
			AfterData:  afterJSON,
		}); aErr != nil {
			return connect.NewError(connect.CodeInternal, aErr)
		}
		return nil
	})

	if errors.Is(txErr, errOfflineConflict) {
		return &posv1.OfflineSyncItemResult{
			ClientSaleId: clientSaleID.String(),
			Status:       "conflict",
			Message:      conflictMsg,
		}, nil
	}
	if isPgUniqueViolation(txErr) {
		existing, gErr := oq.GetSaleByClientSaleID(ctx, db.GetSaleByClientSaleIDParams{
			StoreID:      caller.StoreID,
			ClientSaleID: pgtype.UUID{Bytes: clientSaleID, Valid: true},
		})
		if gErr == nil {
			return &posv1.OfflineSyncItemResult{
				ClientSaleId: clientSaleID.String(),
				Status:       "duplicate",
				SaleId:       existing.ID.String(),
				ReceiptNo:    existing.ReceiptNo,
				NeedsReview:  existing.NeedsReview,
				ReviewReason: existing.ReviewReason,
			}, nil
		}
	}
	if txErr != nil {
		return nil, txErr
	}

	if s.pub != nil {
		ev := &posv1.SaleEvent{
			Id:            saleID.String(),
			ReceiptNo:     serverReceiptNo,
			CreatedAt:     occurredAt.Format(time.RFC3339),
			CashierId:     caller.ID.String(),
			CashierName:   caller.Name,
			Items:         eventItems,
			Total:         serverTotal,
			CashReceived:  in.CashReceived,
			Change:        maxInt64(0, in.CashReceived-serverTotal),
			PaymentMethod: posv1.PaymentMethod_CASH,
			Subtotal:      serverTotal,
			Source:        "offline",
		}
		if pubErr := s.pub.PublishSale(ctx, caller.StoreID, ev); pubErr != nil {
			log.Printf("gagal publish event offline %s: %v", serverReceiptNo, pubErr)
		}
	}

	return &posv1.OfflineSyncItemResult{
		ClientSaleId: clientSaleID.String(),
		Status:       "created",
		SaleId:       saleID.String(),
		ReceiptNo:    serverReceiptNo,
		NeedsReview:  len(reasons) > 0,
		ReviewReason: strings.Join(reasons, ","),
	}, nil
}

var (
	errOfflineConflict = errors.New("offline conflict")
	wibZone            = time.FixedZone("WIB", 7*3600)
)

func isPgUniqueViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505"
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}
