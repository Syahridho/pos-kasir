package sale

import (
	"context"
	"errors"
	"fmt"
	"log"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/discount"
)

type qrisStore interface {
	GetStoreQrisPayload(ctx context.Context, storeID int32) (string, error)
	UpdateStoreQrisPayload(ctx context.Context, arg db.UpdateStoreQrisPayloadParams) (string, error)
}

func (s *Service) qrisQueries() qrisStore {
	if s.qq != nil {
		return s.qq
	}
	return s.q
}

func (s *Service) GetQrisSettings(
	ctx context.Context,
	_ *connect.Request[posv1.GetQrisSettingsRequest],
) (*connect.Response[posv1.GetQrisSettingsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	payload, err := s.qrisQueries().GetStoreQrisPayload(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) || strings.TrimSpace(payload) == "" {
		return connect.NewResponse(&posv1.GetQrisSettingsResponse{
			Settings: &posv1.QrisSettings{Configured: false},
		}), nil
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	merchantName, nmid, _ := ValidateStaticQris(payload)
	var qrisProofEnabled bool
	if s.q != nil {
		var pErr error
		qrisProofEnabled, pErr = s.q.GetQrisProofPolicy(ctx, storeID)
		if pErr != nil && !errors.Is(pErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeInternal, pErr)
		}
	}
	return connect.NewResponse(&posv1.GetQrisSettingsResponse{
		Settings: &posv1.QrisSettings{
			Configured:       true,
			MerchantName:     merchantName,
			Nmid:             nmid,
			QrisProofEnabled: qrisProofEnabled,
		},
	}), nil
}

func (s *Service) GetQrisProofPolicy(
	ctx context.Context,
	_ *connect.Request[posv1.GetQrisProofPolicyRequest],
) (*connect.Response[posv1.GetQrisProofPolicyResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	qrisProofEnabled, err := s.q.GetQrisProofPolicy(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewResponse(&posv1.GetQrisProofPolicyResponse{}), nil
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.GetQrisProofPolicyResponse{
		QrisProofEnabled: qrisProofEnabled,
	}), nil
}

func (s *Service) UpdateQrisProofPolicy(
	ctx context.Context,
	req *connect.Request[posv1.UpdateQrisProofPolicyRequest],
) (*connect.Response[posv1.UpdateQrisProofPolicyResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	updated, err := s.q.UpdateQrisProofPolicy(ctx, db.UpdateQrisProofPolicyParams{
		StoreID:          storeID,
		QrisProofEnabled: req.Msg.QrisProofEnabled,
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.UpdateQrisProofPolicyResponse{
		QrisProofEnabled: updated,
	}), nil
}

func (s *Service) UpdateQrisSettings(
	ctx context.Context,
	req *connect.Request[posv1.UpdateQrisSettingsRequest],
) (*connect.Response[posv1.UpdateQrisSettingsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	payload := strings.TrimSpace(req.Msg.QrisStaticPayload)
	merchantName, nmid, err := ValidateStaticQris(payload)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	if _, err := s.qrisQueries().UpdateStoreQrisPayload(ctx, db.UpdateStoreQrisPayloadParams{
		StoreID:           storeID,
		QrisStaticPayload: payload,
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.UpdateQrisSettingsResponse{
		Settings: &posv1.QrisSettings{
			Configured:   true,
			MerchantName: merchantName,
			Nmid:         nmid,
		},
	}), nil
}

func (s *Service) CreateQrisPayment(
	ctx context.Context,
	req *connect.Request[posv1.CreateQrisPaymentRequest],
) (*connect.Response[posv1.CreateQrisPaymentResponse], error) {
	cashier, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	m := req.Msg
	saleID, err := uuid.Parse(m.Id)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id transaksi bukan UUID valid"))
	}
	receiptNo := strings.TrimSpace(m.ReceiptNo)
	if strings.HasPrefix(strings.ToUpper(receiptNo), "OFF-") {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nomor struk sementara offline tidak boleh dipakai untuk transaksi online"))
	}
	if len(m.Items) == 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("keranjang kosong"))
	}
	if strings.TrimSpace(m.SelectedDiscountId) != "" && strings.TrimSpace(m.CouponCode) != "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("hanya boleh memilih salah satu: promo atau kode kupon"))
	}
	var selectedDiscountID uuid.UUID
	if raw := strings.TrimSpace(m.SelectedDiscountId); raw != "" {
		parsed, err := uuid.Parse(raw)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("selected_discount_id bukan UUID valid"))
		}
		selectedDiscountID = parsed
	}

	staticPayload, err := s.qrisQueries().GetStoreQrisPayload(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) || strings.TrimSpace(staticPayload) == "" {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("QRIS statis toko belum dikonfigurasi oleh pemilik"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	merchantName, _, err := ValidateStaticQris(staticPayload)
	if err != nil {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("QRIS statis toko tidak valid"))
	}

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx := s.q.WithTx(tx)

	openShift, err := qtx.GetOpenShiftByCashier(ctx, db.GetOpenShiftByCashierParams{
		StoreID:   storeID,
		CashierID: cashier.ID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("buka kasir terlebih dahulu sebelum melakukan transaksi"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	var lines []line
	var total int64
	for _, it := range m.Items {
		if it.Qty <= 0 {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("qty harus lebih dari 0"))
		}
		pid, err := uuid.Parse(it.ProductId)
		if err != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("product_id tidak valid"))
		}
		p, err := qtx.GetProductAnyStatusForUpdate(ctx, db.GetProductAnyStatusForUpdateParams{
			ID:      pid,
			StoreID: storeID,
		})
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		if !p.IsActive || p.ArchivedAt.Valid {
			return nil, connect.NewError(connect.CodeFailedPrecondition,
				fmt.Errorf("Produk %s sudah diarsipkan", p.Name))
		}
		lines = append(lines, line{product: p, qty: it.Qty})
		total += p.Price * it.Qty
	}

	rules, err := discount.LoadRules(ctx, qtx, cashier.StoreID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	cartLines := make([]discount.CartLine, 0, len(lines))
	for _, l := range lines {
		var catID uuid.UUID
		if l.product.CategoryID.Valid {
			catID = uuid.UUID(l.product.CategoryID.Bytes)
		}
		cartLines = append(cartLines, discount.CartLine{
			ProductID:  l.product.ID,
			CategoryID: catID,
			UnitPrice:  l.product.Price,
			Qty:        l.qty,
		})
	}
	discRes := discount.CalculateDiscountWithSelection(time.Now(), cartLines, rules, m.CouponCode, selectedDiscountID)
	if (strings.TrimSpace(m.CouponCode) != "" || selectedDiscountID != uuid.Nil) && discRes.CouponError != "" {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New(discRes.CouponError))
	}

	var discountID pgtype.UUID
	var discountAmount int64
	var discountName, couponCode string
	if discRes.Applied != nil {
		discountID = pgtype.UUID{Bytes: discRes.Applied.ID, Valid: true}
		discountAmount = discRes.Applied.Amount
		discountName = discRes.Applied.Name
		couponCode = discRes.Applied.CouponCode
	}

	dynamicPayload, err := BuildDynamicQris(staticPayload, discRes.Total)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	if receiptNo == "" {
		var rErr error
		receiptNo, rErr = generateServerReceiptNo(ctx, qtx, storeID, s.now())
		if rErr != nil {
			return nil, connect.NewError(connect.CodeInternal, rErr)
		}
	}

	if err := qtx.InsertSaleWithStatus(ctx, db.InsertSaleWithStatusParams{
		StoreID:        storeID,
		ID:             saleID,
		ReceiptNo:      receiptNo,
		Total:          discRes.Total,
		CashierID:      pgtype.UUID{Bytes: cashier.ID, Valid: true},
		PaymentMethod:  "qris",
		Status:         "pending",
		SubtotalAmount: discRes.Subtotal,
		DiscountAmount: discountAmount,
		DiscountID:     discountID,
		DiscountName:   discountName,
		CouponCode:     couponCode,
		ShiftID:        pgtype.UUID{Bytes: openShift.ID, Valid: true},
	}); err != nil {
		if isPgUniqueViolation(err) {
			return nil, connect.NewError(connect.CodeAlreadyExists, errors.New("Nomor struk sudah digunakan. Silakan coba ulangi pembayaran QRIS."))
		}
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	for _, l := range lines {
		if err := qtx.InsertSaleItem(ctx, db.InsertSaleItemParams{
			StoreID:       storeID,
			SaleID:        saleID,
			ProductID:     l.product.ID,
			NameSnapshot:  l.product.Name,
			PriceSnapshot: l.product.Price,
			Qty:           l.qty,
			Subtotal:      l.product.Price * l.qty,
		}); err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
	}

	if err := qtx.InsertPaymentWithStatus(ctx, db.InsertPaymentWithStatusParams{
		StoreID:      storeID,
		SaleID:       saleID,
		Method:       "qris",
		Amount:       discRes.Total,
		CashReceived: discRes.Total,
		ChangeAmount: 0,
		Status:       "pending",
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.CreateQrisPaymentResponse{
		TransactionId:  saleID.String(),
		ReceiptNo:      receiptNo,
		Total:          discRes.Total,
		DynamicPayload: dynamicPayload,
		MerchantName:   merchantName,
		Subtotal:       discRes.Subtotal,
		DiscountAmount: discountAmount,
		DiscountName:   discountName,
		CouponCode:     couponCode,
	}), nil
}

func (s *Service) ConfirmQrisPayment(
	ctx context.Context,
	req *connect.Request[posv1.ConfirmQrisPaymentRequest],
) (*connect.Response[posv1.CreateSaleResponse], error) {
	cashier, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	txID, err := uuid.Parse(strings.TrimSpace(req.Msg.TransactionId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("transaction_id bukan UUID valid"))
	}

	rawProofID := strings.TrimSpace(req.Msg.ProofId)
	var proofID uuid.UUID
	if rawProofID != "" {
		parsedProof, pErr := uuid.Parse(rawProofID)
		if pErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("proof_id bukan UUID valid"))
		}
		proofID = parsedProof
	}

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx := s.q.WithTx(tx)

	qrisProofEnabled, polErr := qtx.GetQrisProofPolicy(ctx, storeID)
	if polErr != nil && !errors.Is(polErr, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, polErr)
	}
	if qrisProofEnabled && rawProofID == "" {
		return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("Foto bukti transfer wajib diambil."))
	}

	saleRow, err := qtx.ConfirmQrisSale(ctx, db.ConfirmQrisSaleParams{
		ID:      txID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("transaksi QRIS tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if err := qtx.ConfirmQrisPaymentRow(ctx, db.ConfirmQrisPaymentRowParams{
		SaleID:  txID,
		StoreID: storeID,
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Validasi ulang & hitung kuota kupon saat QRIS dikonfirmasi lunas.
	if saleRow.DiscountID.Valid {
		d, dErr := qtx.GetDiscount(ctx, db.GetDiscountParams{
			ID:      uuid.UUID(saleRow.DiscountID.Bytes),
			StoreID: cashier.StoreID,
		})
		if errors.Is(dErr, pgx.ErrNoRows) || !d.IsActive || (d.EndsAt.Valid && time.Now().After(d.EndsAt.Time)) {
			return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("diskon sudah tidak berlaku, silakan hitung ulang"))
		}
		if dErr != nil {
			return nil, connect.NewError(connect.CodeInternal, dErr)
		}
		if d.Trigger == "coupon" {
			if _, uErr := qtx.IncrementDiscountUsage(ctx, db.IncrementDiscountUsageParams{
				ID:      d.ID,
				StoreID: cashier.StoreID,
			}); errors.Is(uErr, pgx.ErrNoRows) {
				return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("Kuota kupon sudah habis"))
			} else if uErr != nil {
				return nil, connect.NewError(connect.CodeInternal, uErr)
			}
		}
	}

	itemRows, err := qtx.ListSaleItemsBySaleIDs(ctx, db.ListSaleItemsBySaleIDsParams{
		StoreID: storeID,
		SaleIds: []uuid.UUID{txID},
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Potong stok saat QRIS dikonfirmasi lunas (atomic dalam transaksi yang sama).
	stockFeatureEnabled, err := s.isStockFeatureEnabled(ctx, qtx, storeID)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	if stockFeatureEnabled {
		for _, it := range itemRows {
			p, err := qtx.GetProductForUpdate(ctx, db.GetProductForUpdateParams{
				ID:      it.ProductID,
				StoreID: cashier.StoreID,
			})
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
			}
			if err != nil {
				return nil, connect.NewError(connect.CodeInternal, err)
			}
			if shouldDeductStock(stockFeatureEnabled, p.TrackStock) {
				if int64(p.StockQuantity) < it.Qty {
					return nil, connect.NewError(connect.CodeFailedPrecondition,
						fmt.Errorf("Stok %s tidak cukup (sisa %d)", p.Name, p.StockQuantity))
				}
				updated, err := qtx.UpdateProductStockDelta(ctx, db.UpdateProductStockDeltaParams{
					ID:      p.ID,
					StoreID: cashier.StoreID,
					Delta:   -int32(it.Qty),
				})
				if errors.Is(err, pgx.ErrNoRows) {
					return nil, connect.NewError(connect.CodeFailedPrecondition,
						fmt.Errorf("Stok %s tidak cukup (sisa %d)", p.Name, p.StockQuantity))
				}
				if err != nil {
					return nil, connect.NewError(connect.CodeInternal, err)
				}
				if _, err := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
					StoreID:       cashier.StoreID,
					ProductID:     p.ID,
					Type:          "sale",
					QuantityDelta: -int32(it.Qty),
					QuantityAfter: updated.StockQuantity,
					Note:          "Penjualan QRIS " + saleRow.ReceiptNo,
					ReferenceID:   pgtype.UUID{Bytes: txID, Valid: true},
					CreatedBy:     pgtype.UUID{Bytes: cashier.ID, Valid: true},
				}); err != nil {
					return nil, connect.NewError(connect.CodeInternal, err)
				}
			}
		}
	}

	var linkedProofID string
	if rawProofID != "" {
		linked, linkErr := qtx.LinkPendingProofToTransaction(ctx, db.LinkPendingProofToTransactionParams{
			ID:            proofID,
			TransactionID: pgtype.UUID{Bytes: txID, Valid: true},
			StoreID:       storeID,
			UploadedBy:    cashier.ID,
		})
		if errors.Is(linkErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("bukti transfer tidak ditemukan atau sudah dipakai"))
		}
		if linkErr != nil {
			return nil, connect.NewError(connect.CodeInternal, linkErr)
		}
		linkedProofID = linked.ID.String()
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if s.pub != nil {
		items := make([]*posv1.SaleEventItem, 0, len(itemRows))
		for _, it := range itemRows {
			items = append(items, &posv1.SaleEventItem{
				ProductId:   it.ProductID.String(),
				ProductName: it.NameSnapshot,
				Price:       it.PriceSnapshot,
				Qty:         it.Qty,
				Subtotal:    it.Subtotal,
			})
		}
		cashierName := cashier.Name
		if cashierName == "" {
			cashierName = cashier.Email
		}
		if pubErr := s.pub.PublishSale(ctx, storeID, &posv1.SaleEvent{
			Id:             saleRow.ID.String(),
			ReceiptNo:      saleRow.ReceiptNo,
			CreatedAt:      time.Now().UTC().Format(time.RFC3339Nano),
			CashierId:      cashier.ID.String(),
			CashierName:    cashierName,
			Items:          items,
			Total:          saleRow.Total,
			CashReceived:   saleRow.Total,
			Change:         0,
			PaymentMethod:  posv1.PaymentMethod_QRIS,
			Subtotal:       saleRow.SubtotalAmount,
			DiscountAmount: saleRow.DiscountAmount,
			DiscountName:   saleRow.DiscountName,
			CouponCode:     saleRow.CouponCode,
			HasProof:       linkedProofID != "",
			ProofId:        linkedProofID,
		}); pubErr != nil {
			log.Println("gagal publish event penjualan QRIS:", pubErr)
		}
	}

	return connect.NewResponse(&posv1.CreateSaleResponse{
		Id:             saleRow.ID.String(),
		ReceiptNo:      saleRow.ReceiptNo,
		Total:          saleRow.Total,
		CashReceived:   saleRow.Total,
		Change:         0,
		CashierId:      cashier.ID.String(),
		CashierName:    cashier.Name,
		PaymentMethod:  posv1.PaymentMethod_QRIS,
		Subtotal:       saleRow.SubtotalAmount,
		DiscountAmount: saleRow.DiscountAmount,
		DiscountName:   saleRow.DiscountName,
		CouponCode:     saleRow.CouponCode,
	}), nil
}
