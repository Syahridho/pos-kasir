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
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/discount"
)

// EventPublisher mempublikasikan event transaksi baru setelah commit ke database.
type EventPublisher interface {
	PublishSale(ctx context.Context, ev *posv1.SaleEvent) error
}

type Option func(*Service)

// WithPublisher memasang publisher event real-time (opsional).
func WithPublisher(pub EventPublisher) Option {
	return func(s *Service) { s.pub = pub }
}

// WithRateLimiter memasang rate limiter Redis untuk percobaan PIN void.
func WithRateLimiter(rl PinRateLimiter) Option {
	return func(s *Service) { s.rl = rl }
}

type Service struct {
	pool *pgxpool.Pool
	q    *db.Queries
	rq   receiptStore
	qq   qrisStore
	sfq  stockFeatureStore
	vq   voidStore
	oq   offlineStore
	pub  EventPublisher
	rl   PinRateLimiter
	now  func() time.Time
}

func NewService(pool *pgxpool.Pool, q *db.Queries, opts ...Option) *Service {
	s := &Service{pool: pool, q: q, now: time.Now}
	for _, opt := range opts {
		opt(s)
	}
	return s
}

type line struct {
	product db.Product
	qty     int64
}

func (s *Service) CreateSale(
	ctx context.Context,
	req *connect.Request[posv1.CreateSaleRequest],
) (*connect.Response[posv1.CreateSaleResponse], error) {

	m := req.Msg

	// cashier_id tidak ada di request: satu-satunya sumber adalah sesi.
	cashier, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}

	saleID, err := uuid.Parse(m.Id)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("id transaksi bukan UUID valid"))
	}
	if m.ReceiptNo == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nomor struk wajib diisi"))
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

	// Idempotensi: kalau transaksi ini sudah ada, kembalikan hasil lama.
	old, err := s.q.GetSaleResult(ctx, saleID)
	if err == nil {
		return connect.NewResponse(&posv1.CreateSaleResponse{
			Id:             old.ID.String(),
			ReceiptNo:      old.ReceiptNo,
			Total:          old.Total,
			CashReceived:   old.CashReceived,
			Change:         old.ChangeAmount,
			Duplicate:      true,
			CashierId:      nullableUUID(old.CashierID),
			CashierName:    old.CashierName,
			PaymentMethod:  toProtoPaymentMethod(old.PaymentMethod),
			Subtotal:       old.SubtotalAmount,
			DiscountAmount: old.DiscountAmount,
			DiscountName:   old.DiscountName,
			CouponCode:     old.CouponCode,
		}), nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	// Ambil harga dari database, jangan percaya harga dari klien.
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx) // aman dipanggil setelah Commit
	qtx := s.q.WithTx(tx)

	stockFeatureEnabled, err := s.isStockFeatureEnabled(ctx, qtx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	openShift, err := qtx.GetOpenShiftByCashier(ctx, cashier.ID)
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
		p, err := qtx.GetProductAnyStatusForUpdate(ctx, pid)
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
		if shouldDeductStock(stockFeatureEnabled, p.TrackStock) && int64(p.StockQuantity) < it.Qty {
			return nil, connect.NewError(connect.CodeFailedPrecondition,
				fmt.Errorf("Stok %s tidak cukup (sisa %d)", p.Name, p.StockQuantity))
		}
		lines = append(lines, line{product: p, qty: it.Qty})
		total += p.Price * it.Qty
	}

	rules, err := discount.LoadRules(ctx, qtx)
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
		if discRes.Applied.IsCoupon {
			if _, err := qtx.IncrementDiscountUsage(ctx, discRes.Applied.ID); errors.Is(err, pgx.ErrNoRows) {
				return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("Kuota kupon sudah habis"))
			} else if err != nil {
				return nil, connect.NewError(connect.CodeInternal, err)
			}
		}
	}

	processor, err := processorFor(m.PaymentMethod)
	if err != nil {
		return nil, err
	}
	payRes, err := processor.Process(ctx, discRes.Total, m.CashReceived)
	if err != nil {
		return nil, err
	}

	if err := qtx.InsertSale(ctx, db.InsertSaleParams{
		ID: saleID, ReceiptNo: m.ReceiptNo, Total: discRes.Total,
		CashierID:      pgtype.UUID{Bytes: cashier.ID, Valid: true},
		PaymentMethod:  payRes.Method,
		SubtotalAmount: discRes.Subtotal,
		DiscountAmount: discountAmount,
		DiscountID:     discountID,
		DiscountName:   discountName,
		CouponCode:     couponCode,
		ShiftID:        pgtype.UUID{Bytes: openShift.ID, Valid: true},
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	for _, l := range lines {
		if err := qtx.InsertSaleItem(ctx, db.InsertSaleItemParams{
			SaleID:        saleID,
			ProductID:     l.product.ID,
			NameSnapshot:  l.product.Name,
			PriceSnapshot: l.product.Price,
			Qty:           l.qty,
			Subtotal:      l.product.Price * l.qty,
		}); err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		if shouldDeductStock(stockFeatureEnabled, l.product.TrackStock) {
			updated, err := qtx.UpdateProductStockDelta(ctx, db.UpdateProductStockDeltaParams{
				ID:    l.product.ID,
				Delta: -int32(l.qty),
			})
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, connect.NewError(connect.CodeFailedPrecondition,
					fmt.Errorf("Stok %s tidak cukup (sisa %d)", l.product.Name, l.product.StockQuantity))
			}
			if err != nil {
				return nil, connect.NewError(connect.CodeInternal, err)
			}
			if _, err := qtx.InsertStockMovement(ctx, db.InsertStockMovementParams{
				ProductID:     l.product.ID,
				Type:          "sale",
				QuantityDelta: -int32(l.qty),
				QuantityAfter: updated.StockQuantity,
				Note:          "Penjualan " + m.ReceiptNo,
				ReferenceID:   pgtype.UUID{Bytes: saleID, Valid: true},
				CreatedBy:     pgtype.UUID{Bytes: cashier.ID, Valid: true},
			}); err != nil {
				return nil, connect.NewError(connect.CodeInternal, err)
			}
		}
	}

	if err := qtx.InsertPayment(ctx, db.InsertPaymentParams{
		SaleID:           saleID,
		Method:           payRes.Method,
		Amount:           discRes.Total,
		CashReceived:     payRes.CashReceived,
		ChangeAmount:     payRes.Change,
		PaymentReference: payRes.PaymentReference,
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if s.pub != nil {
		items := make([]*posv1.SaleEventItem, 0, len(lines))
		for _, l := range lines {
			items = append(items, &posv1.SaleEventItem{
				ProductId:   l.product.ID.String(),
				ProductName: l.product.Name,
				Price:       l.product.Price,
				Qty:         l.qty,
				Subtotal:    l.product.Price * l.qty,
			})
		}
		cashierName := cashier.Name
		if cashierName == "" {
			cashierName = cashier.Email
		}
		if pubErr := s.pub.PublishSale(ctx, &posv1.SaleEvent{
			Id:             saleID.String(),
			ReceiptNo:      m.ReceiptNo,
			CreatedAt:      time.Now().UTC().Format(time.RFC3339Nano),
			CashierId:      cashier.ID.String(),
			CashierName:    cashierName,
			Items:          items,
			Total:          discRes.Total,
			CashReceived:   payRes.CashReceived,
			Change:         payRes.Change,
			PaymentMethod:  payRes.ProtoMethod,
			Subtotal:       discRes.Subtotal,
			DiscountAmount: discountAmount,
			DiscountName:   discountName,
			CouponCode:     couponCode,
		}); pubErr != nil {
			// Kegagalan publish tidak boleh menggagalkan transaksi kasir.
			log.Println("gagal publish event penjualan:", pubErr)
		}
	}

	return connect.NewResponse(&posv1.CreateSaleResponse{
		Id:             saleID.String(),
		ReceiptNo:      m.ReceiptNo,
		Total:          discRes.Total,
		CashReceived:   payRes.CashReceived,
		Change:         payRes.Change,
		CashierId:      cashier.ID.String(),
		CashierName:    cashier.Name,
		PaymentMethod:  payRes.ProtoMethod,
		Subtotal:       discRes.Subtotal,
		DiscountAmount: discountAmount,
		DiscountName:   discountName,
		CouponCode:     couponCode,
	}), nil
}

func nullableUUID(v pgtype.UUID) string {
	if !v.Valid {
		return ""
	}
	return uuid.UUID(v.Bytes).String()
}
