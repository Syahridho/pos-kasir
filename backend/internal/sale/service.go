package sale

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/db"
)

type Service struct {
	pool *pgxpool.Pool
	q    *db.Queries
}

func NewService(pool *pgxpool.Pool, q *db.Queries) *Service {
	return &Service{pool: pool, q: q}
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

	// Idempotensi: kalau transaksi ini sudah ada, kembalikan hasil lama.
	old, err := s.q.GetSaleResult(ctx, saleID)
	if err == nil {
		return connect.NewResponse(&posv1.CreateSaleResponse{
			Id:           old.ID.String(),
			ReceiptNo:    old.ReceiptNo,
			Total:        old.Total,
			CashReceived: old.CashReceived,
			Change:       old.ChangeAmount,
			Duplicate:    true,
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
		p, err := qtx.GetProduct(ctx, pid)
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("produk tidak ditemukan"))
		}
		if err != nil {
			return nil, connect.NewError(connect.CodeInternal, err)
		}
		lines = append(lines, line{product: p, qty: it.Qty})
		total += p.Price * it.Qty
	}

	if m.CashReceived < total {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("uang yang diterima kurang"))
	}
	change := m.CashReceived - total

	if err := qtx.InsertSale(ctx, db.InsertSaleParams{
		ID: saleID, ReceiptNo: m.ReceiptNo, Total: total,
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
	}

	if err := qtx.InsertPayment(ctx, db.InsertPaymentParams{
		SaleID: saleID, Amount: total, CashReceived: m.CashReceived, ChangeAmount: change,
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.CreateSaleResponse{
		Id:           saleID.String(),
		ReceiptNo:    m.ReceiptNo,
		Total:        total,
		CashReceived: m.CashReceived,
		Change:       change,
	}), nil
}