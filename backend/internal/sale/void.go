package sale

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"regexp"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"golang.org/x/crypto/bcrypt"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	pinMaxAttempts = 5
	pinLockWindow  = 15 * time.Minute
	maxVoidWindow  = 525600 // 1 tahun dalam menit
)

var (
	pinRegex        = regexp.MustCompile(`^\d{6}$`)
	validVoidReason = map[string]bool{
		"salah_input":     true,
		"pelanggan_batal": true,
		"salah_harga":     true,
		"produk_habis":    true,
		"lainnya":         true,
	}
)

type PinRateLimiter interface {
	IsLocked(ctx context.Context, key string, limit int) (bool, error)
	IncrementAttempt(ctx context.Context, key string, limit int, window time.Duration) (remaining int, locked bool, err error)
	ResetAttempts(ctx context.Context, key string) error
}

type voidStore interface {
	GetVoidSettings(ctx context.Context, storeID int32) (db.GetVoidSettingsRow, error)
	UpdateVoidPinHash(ctx context.Context, arg db.UpdateVoidPinHashParams) error
	UpdateVoidWindowMinutes(ctx context.Context, arg db.UpdateVoidWindowMinutesParams) (int32, error)
	GetSaleForUpdate(ctx context.Context, arg db.GetSaleForUpdateParams) (db.Sale, error)
	MarkSaleVoided(ctx context.Context, arg db.MarkSaleVoidedParams) (db.Sale, error)
	ListSaleStockMovements(ctx context.Context, arg db.ListSaleStockMovementsParams) ([]db.ListSaleStockMovementsRow, error)
	UpdateProductStockDelta(ctx context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error)
	InsertStockMovement(ctx context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error)
	GetDiscount(ctx context.Context, arg db.GetDiscountParams) (db.Discount, error)
	DecrementDiscountUsage(ctx context.Context, arg db.DecrementDiscountUsageParams) (db.Discount, error)
	GetStoreOwnerID(ctx context.Context, storeID int32) (uuid.UUID, error)
	InsertAuditLog(ctx context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error)
}

func (s *Service) voidQueries() voidStore {
	if s.vq != nil {
		return s.vq
	}
	return s.q
}

func (s *Service) runVoidTx(ctx context.Context, fn func(voidStore) error) error {
	if s.vq != nil || s.pool == nil {
		return fn(s.voidQueries())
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

func (s *Service) GetVoidSettings(
	ctx context.Context,
	_ *connect.Request[posv1.GetVoidSettingsRequest],
) (*connect.Response[posv1.GetVoidSettingsResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	row, err := s.voidQueries().GetVoidSettings(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewResponse(&posv1.GetVoidSettingsResponse{
			Settings: &posv1.VoidSettings{
				HasPin:                    false,
				EmployeeVoidWindowMinutes: 1440,
			},
		}), nil
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.GetVoidSettingsResponse{
		Settings: &posv1.VoidSettings{
			HasPin:                    strings.TrimSpace(row.VoidPinHash) != "",
			EmployeeVoidWindowMinutes: row.EmployeeVoidWindowMinutes,
		},
	}), nil
}

func (s *Service) SetVoidPin(
	ctx context.Context,
	req *connect.Request[posv1.SetVoidPinRequest],
) (*connect.Response[posv1.SetVoidPinResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	newPin := strings.TrimSpace(req.Msg.NewPin)
	if !pinRegex.MatchString(newPin) {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("PIN harus berupa 6 digit angka"))
	}

	vq := s.voidQueries()
	settings, err := vq.GetVoidSettings(ctx, storeID)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if strings.TrimSpace(settings.VoidPinHash) != "" {
		curPin := strings.TrimSpace(req.Msg.CurrentPin)
		if curPin == "" {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("PIN lama wajib diisi"))
		}
		if err := bcrypt.CompareHashAndPassword([]byte(settings.VoidPinHash), []byte(curPin)); err != nil {
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("PIN lama salah"))
		}
	}

	hash, err := bcrypt.GenerateFromPassword([]byte(newPin), bcrypt.DefaultCost)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if err := vq.UpdateVoidPinHash(ctx, db.UpdateVoidPinHashParams{
		StoreID:     storeID,
		VoidPinHash: pgtype.Text{String: string(hash), Valid: true},
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.SetVoidPinResponse{HasPin: true}), nil
}

func (s *Service) UpdateVoidSettings(
	ctx context.Context,
	req *connect.Request[posv1.UpdateVoidSettingsRequest],
) (*connect.Response[posv1.UpdateVoidSettingsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	mins := req.Msg.EmployeeVoidWindowMinutes
	if mins <= 0 || mins > maxVoidWindow {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("batas waktu void harus antara 1 menit dan 1 tahun"))
	}

	vq := s.voidQueries()
	savedMins, err := vq.UpdateVoidWindowMinutes(ctx, db.UpdateVoidWindowMinutesParams{
		StoreID:                   storeID,
		EmployeeVoidWindowMinutes: mins,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	settings, _ := vq.GetVoidSettings(ctx, storeID)
	return connect.NewResponse(&posv1.UpdateVoidSettingsResponse{
		Settings: &posv1.VoidSettings{
			HasPin:                    strings.TrimSpace(settings.VoidPinHash) != "",
			EmployeeVoidWindowMinutes: savedMins,
		},
	}), nil
}

func (s *Service) VoidSale(
	ctx context.Context,
	req *connect.Request[posv1.VoidSaleRequest],
) (*connect.Response[posv1.VoidSaleResponse], error) {
	caller, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	m := req.Msg
	saleID, err := uuid.Parse(strings.TrimSpace(m.SaleId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("sale_id bukan UUID valid"))
	}
	reasonCode := strings.TrimSpace(m.ReasonCode)
	if !validVoidReason[reasonCode] {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("alasan pembatalan tidak valid"))
	}
	note := strings.TrimSpace(m.Note)
	if reasonCode == "lainnya" && note == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("catatan wajib diisi untuk alasan lainnya"))
	}

	vq := s.voidQueries()
	settings, err := vq.GetVoidSettings(ctx, storeID)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if settings.EmployeeVoidWindowMinutes <= 0 {
		settings.EmployeeVoidWindowMinutes = 1440
	}

	if caller.Role != "owner" {
		if strings.TrimSpace(settings.VoidPinHash) == "" {
			return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("Hubungi pemilik toko untuk mengatur PIN"))
		}
		rlKey := fmt.Sprintf("void_pin:store:%d:%s", storeID, caller.ID.String())
		if s.rl != nil {
			locked, rlErr := s.rl.IsLocked(ctx, rlKey, pinMaxAttempts)
			if rlErr == nil && locked {
				return nil, connect.NewError(connect.CodeResourceExhausted, errors.New("Terlalu banyak percobaan PIN salah. Coba lagi dalam 15 menit."))
			}
		}
		pin := strings.TrimSpace(m.OwnerPin)
		if pin == "" || bcrypt.CompareHashAndPassword([]byte(settings.VoidPinHash), []byte(pin)) != nil {
			if s.rl != nil {
				rem, locked, rlErr := s.rl.IncrementAttempt(ctx, rlKey, pinMaxAttempts, pinLockWindow)
				if rlErr == nil {
					if locked {
						return nil, connect.NewError(connect.CodeResourceExhausted, errors.New("PIN owner salah. Percobaan terkunci sementara selama 15 menit."))
					}
					return nil, connect.NewError(connect.CodePermissionDenied, fmt.Errorf("PIN owner salah (sisa %d percobaan)", rem))
				}
			}
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("PIN owner salah"))
		}
		if s.rl != nil {
			_ = s.rl.ResetAttempts(ctx, rlKey)
		}
	}

	now := s.now().UTC()
	var (
		voidedSale     db.Sale
		restoredItems  []*posv1.VoidedStockItem
		couponRestored bool
	)

	err = s.runVoidTx(ctx, func(qtx voidStore) error {
		saleRow, gErr := qtx.GetSaleForUpdate(ctx, db.GetSaleForUpdateParams{
			ID:      saleID,
			StoreID: storeID,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			return connect.NewError(connect.CodeNotFound, errors.New("transaksi tidak ditemukan"))
		}
		if gErr != nil {
			return connect.NewError(connect.CodeInternal, gErr)
		}
		if saleRow.Status == "voided" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("Transaksi sudah dibatalkan"))
		}
		if saleRow.Status != "paid" {
			return connect.NewError(connect.CodeFailedPrecondition, errors.New("Hanya transaksi lunas yang dapat dibatalkan"))
		}

		authorizedBy := caller.ID
		if caller.Role != "owner" {
			if !saleRow.CashierID.Valid || uuid.UUID(saleRow.CashierID.Bytes) != caller.ID {
				return connect.NewError(connect.CodePermissionDenied, errors.New("Anda hanya dapat membatalkan transaksi milik sendiri"))
			}
			if saleRow.CreatedAt.Valid && now.Sub(saleRow.CreatedAt.Time) > time.Duration(settings.EmployeeVoidWindowMinutes)*time.Minute {
				return connect.NewError(connect.CodePermissionDenied, errors.New("Batas waktu pembatalan transaksi sudah lewat"))
			}
			if ownerID, oErr := qtx.GetStoreOwnerID(ctx, storeID); oErr == nil && ownerID != uuid.Nil {
				authorizedBy = ownerID
			}
		}

		var mErr error
		voidedSale, mErr = qtx.MarkSaleVoided(ctx, db.MarkSaleVoidedParams{
			ID:             saleID,
			VoidedAt:       pgtype.Timestamptz{Time: now, Valid: true},
			VoidedBy:       pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
			AuthorizedBy:   pgtype.UUID{Bytes: authorizedBy, Valid: authorizedBy != uuid.Nil},
			VoidReasonCode: reasonCode,
			VoidNote:       note,
			RefundAmount:   saleRow.Total,
			RefundMethod:   saleRow.PaymentMethod,
			StoreID:        storeID,
		})
		if mErr != nil {
			return connect.NewError(connect.CodeInternal, mErr)
		}

		// Kembalikan stok HANYA untuk item yang benar-benar dikurangi saat penjualan.
		saleUUID := pgtype.UUID{Bytes: saleID, Valid: true}
		moves, mvErr := qtx.ListSaleStockMovements(ctx, db.ListSaleStockMovementsParams{
			ReferenceID: saleUUID,
			StoreID:     storeID,
		})
		if mvErr != nil {
			return connect.NewError(connect.CodeInternal, mvErr)
		}
		for _, mv := range moves {
			restoreQty := -mv.QuantityDelta
			if restoreQty <= 0 {
				continue
			}
			updated, uErr := qtx.UpdateProductStockDelta(ctx, db.UpdateProductStockDeltaParams{
				ID:      mv.ProductID,
				StoreID: caller.StoreID,
				Delta:   restoreQty,
			})
			if uErr != nil {
				return connect.NewError(connect.CodeInternal, uErr)
			}
			if _, iErr := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
				StoreID:       caller.StoreID,
				ProductID:     mv.ProductID,
				Type:          "adjustment",
				QuantityDelta: restoreQty,
				QuantityAfter: updated.StockQuantity,
				Note:          "Void " + saleRow.ReceiptNo,
				ReferenceID:   saleUUID,
				CreatedBy:     pgtype.UUID{Bytes: caller.ID, Valid: caller.ID != uuid.Nil},
			}); iErr != nil {
				return connect.NewError(connect.CodeInternal, iErr)
			}
			restoredItems = append(restoredItems, &posv1.VoidedStockItem{
				ProductId:   mv.ProductID.String(),
				ProductName: updated.Name,
				RestoredQty: restoreQty,
			})
		}

		// Kembalikan kuota kupon hanya jika diskon bertipe coupon.
		if saleRow.DiscountID.Valid {
			dID := uuid.UUID(saleRow.DiscountID.Bytes)
			d, dErr := qtx.GetDiscount(ctx, db.GetDiscountParams{ID: dID, StoreID: caller.StoreID})
			if dErr == nil && d.Trigger == "coupon" {
				if _, decErr := qtx.DecrementDiscountUsage(ctx, db.DecrementDiscountUsageParams{ID: dID, StoreID: caller.StoreID}); decErr != nil {
					return connect.NewError(connect.CodeInternal, decErr)
				}
				couponRestored = true
			}
		}

		beforeJSON, _ := json.Marshal(map[string]any{
			"status":     saleRow.Status,
			"total":      saleRow.Total,
			"receipt_no": saleRow.ReceiptNo,
		})
		afterJSON, _ := json.Marshal(map[string]any{
			"status":           "voided",
			"void_reason_code": reasonCode,
			"void_note":        note,
			"refund_amount":    saleRow.Total,
			"refund_method":    saleRow.PaymentMethod,
			"authorized_by":    authorizedBy.String(),
			"coupon_restored":  couponRestored,
		})
		ip := strings.TrimSpace(req.Header().Get("X-Forwarded-For"))
		if ip == "" {
			ip = strings.TrimSpace(req.Header().Get("X-Real-Ip"))
		}
		ua := strings.TrimSpace(req.Header().Get("User-Agent"))
		if _, aErr := qtx.InsertAuditLog(ctx, db.InsertAuditLogParams{
			StoreID:    storeID,
			ActorID:    caller.ID,
			ActorRole:  caller.Role,
			Action:     "void_sale",
			EntityType: "sale",
			EntityID:   saleID,
			BeforeData: beforeJSON,
			AfterData:  afterJSON,
			Ip:         ip,
			UserAgent:  ua,
		}); aErr != nil {
			return connect.NewError(connect.CodeInternal, aErr)
		}

		return nil
	})
	if err != nil {
		return nil, err
	}

	if s.pub != nil {
		ev := &posv1.SaleEvent{
			Id:             voidedSale.ID.String(),
			ReceiptNo:      voidedSale.ReceiptNo,
			CreatedAt:      now.Format(time.RFC3339),
			CashierId:      nullableUUID(voidedSale.CashierID),
			CashierName:    caller.Name,
			Total:          voidedSale.Total,
			PaymentMethod:  toProtoPaymentMethod(voidedSale.PaymentMethod),
			Subtotal:       voidedSale.SubtotalAmount,
			DiscountAmount: voidedSale.DiscountAmount,
			DiscountName:   voidedSale.DiscountName,
			CouponCode:     voidedSale.CouponCode,
			EventType:      "void",
		}
		if pubErr := s.pub.PublishSale(ctx, storeID, ev); pubErr != nil {
			log.Printf("gagal publish event void %s: %v", voidedSale.ReceiptNo, pubErr)
		}
	}

	return connect.NewResponse(&posv1.VoidSaleResponse{
		SaleId:         voidedSale.ID.String(),
		ReceiptNo:      voidedSale.ReceiptNo,
		Status:         voidedSale.Status,
		VoidedAt:       now.Format(time.RFC3339),
		RestoredItems:  restoredItems,
		CouponRestored: couponRestored,
		RefundAmount:   voidedSale.RefundAmount,
		RefundMethod:   voidedSale.RefundMethod,
	}), nil
}
