package sale

import (
	"context"
	"errors"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type receiptStore interface {
	GetReceiptSale(ctx context.Context, arg db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error)
	ListSaleItemsBySaleIDs(ctx context.Context, arg db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error)
	GetStoreReceiptSettings(ctx context.Context, storeID int32) (db.GetStoreReceiptSettingsRow, error)
	UpdateStoreReceiptSettings(ctx context.Context, arg db.UpdateStoreReceiptSettingsParams) (db.UpdateStoreReceiptSettingsRow, error)
}

func (s *Service) receiptQueries() receiptStore {
	if s.rq != nil {
		return s.rq
	}
	return s.q
}

func (s *Service) GetReceipt(
	ctx context.Context,
	req *connect.Request[posv1.GetReceiptRequest],
) (*connect.Response[posv1.GetReceiptResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	txID, err := uuid.Parse(strings.TrimSpace(req.Msg.TransactionId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("transaction_id bukan UUID valid"))
	}

	rq := s.receiptQueries()
	row, err := rq.GetReceiptSale(ctx, db.GetReceiptSaleParams{
		ID:      txID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("transaksi tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	itemRows, err := rq.ListSaleItemsBySaleIDs(ctx, db.ListSaleItemsBySaleIDsParams{
		StoreID: storeID,
		SaleIds: []uuid.UUID{txID},
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	settings, err := rq.GetStoreReceiptSettings(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		settings = db.GetStoreReceiptSettingsRow{
			StoreName:  "Toko POS",
			FooterText: "Terima kasih atas kunjungan Anda",
		}
	} else if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	items := make([]*posv1.ReceiptItem, 0, len(itemRows))
	for _, it := range itemRows {
		items = append(items, &posv1.ReceiptItem{
			Name:     it.NameSnapshot,
			Price:    it.PriceSnapshot,
			Qty:      it.Qty,
			Subtotal: it.Subtotal,
		})
	}

	created := ""
	if row.CreatedAt.Valid {
		created = row.CreatedAt.Time.UTC().Format(time.RFC3339)
	}
	voidedAt := ""
	if row.VoidedAt.Valid {
		voidedAt = row.VoidedAt.Time.UTC().Format(time.RFC3339)
	}

	return connect.NewResponse(&posv1.GetReceiptResponse{
		Receipt: &posv1.Receipt{
			TransactionId:  row.ID.String(),
			ReceiptNo:      row.ReceiptNo,
			CreatedAt:      created,
			CashierName:    row.CashierName,
			PaymentMethod:  toProtoPaymentMethod(row.PaymentMethod),
			Items:          items,
			Total:          row.Total,
			CashReceived:   row.CashReceived,
			Change:         row.ChangeAmount,
			Subtotal:       row.SubtotalAmount,
			DiscountAmount: row.DiscountAmount,
			DiscountName:   row.DiscountName,
			CouponCode:     row.CouponCode,
			Status:         row.Status,
			VoidedAt:       voidedAt,
			VoidedByName:   row.VoidedByName,
			VoidReasonCode: row.VoidReasonCode,
			VoidNote:       row.VoidNote,
			RefundAmount:   row.RefundAmount,
			RefundMethod:   row.RefundMethod,
			Source:         row.Source,
			NeedsReview:    row.NeedsReview,
			ReviewReason:   row.ReviewReason,
			ClientReceiptNo: row.ClientReceiptNo,
			HasProof:       row.HasProof,
			ProofId:        row.ProofID,
			Store: &posv1.StoreReceiptSettings{
				StoreName:  settings.StoreName,
				Address:    settings.Address,
				Phone:      settings.Phone,
				FooterText: settings.FooterText,
			},
		},
	}), nil
}

func (s *Service) GetStoreReceiptSettings(
	ctx context.Context,
	_ *connect.Request[posv1.GetStoreReceiptSettingsRequest],
) (*connect.Response[posv1.GetStoreReceiptSettingsResponse], error) {
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	row, err := s.receiptQueries().GetStoreReceiptSettings(ctx, storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		return connect.NewResponse(&posv1.GetStoreReceiptSettingsResponse{
			Settings: &posv1.StoreReceiptSettings{
				StoreName:  "Toko POS",
				FooterText: "Terima kasih atas kunjungan Anda",
			},
		}), nil
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.GetStoreReceiptSettingsResponse{
		Settings: &posv1.StoreReceiptSettings{
			StoreName:  row.StoreName,
			Address:    row.Address,
			Phone:      row.Phone,
			FooterText: row.FooterText,
		},
	}), nil
}

func (s *Service) UpdateStoreReceiptSettings(
	ctx context.Context,
	req *connect.Request[posv1.UpdateStoreReceiptSettingsRequest],
) (*connect.Response[posv1.UpdateStoreReceiptSettingsResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}
	in := req.Msg.GetSettings()
	if in == nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("pengaturan wajib diisi"))
	}
	storeName := strings.TrimSpace(in.StoreName)
	if storeName == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama toko wajib diisi"))
	}

	row, err := s.receiptQueries().UpdateStoreReceiptSettings(ctx, db.UpdateStoreReceiptSettingsParams{
		StoreID:    storeID,
		StoreName:  storeName,
		Address:    strings.TrimSpace(in.Address),
		Phone:      strings.TrimSpace(in.Phone),
		FooterText: strings.TrimSpace(in.FooterText),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.UpdateStoreReceiptSettingsResponse{
		Settings: &posv1.StoreReceiptSettings{
			StoreName:  row.StoreName,
			Address:    row.Address,
			Phone:      row.Phone,
			FooterText: row.FooterText,
		},
	}), nil
}
