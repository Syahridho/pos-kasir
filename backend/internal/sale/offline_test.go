package sale

import (
	"context"
	"errors"
	"strings"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeOfflineStore struct {
	stockEnabled bool
	products     map[uuid.UUID]db.Product
	salesByCid   map[uuid.UUID]db.InsertOfflineSaleParams
	items        []db.InsertSaleItemParams
	moves        []db.InsertStockMovementParams
}

func (f *fakeOfflineStore) GetStockFeatureSetting(_ context.Context, _ int32) (bool, error) {
	return f.stockEnabled, nil
}
func (f *fakeOfflineStore) GetOpenShiftByCashier(_ context.Context, _ db.GetOpenShiftByCashierParams) (db.GetOpenShiftByCashierRow, error) {
	return db.GetOpenShiftByCashierRow{}, pgx.ErrNoRows
}
func (f *fakeOfflineStore) GetShiftByID(_ context.Context, _ db.GetShiftByIDParams) (db.GetShiftByIDRow, error) {
	return db.GetShiftByIDRow{}, pgx.ErrNoRows
}
func (f *fakeOfflineStore) GetSaleByClientSaleID(_ context.Context, arg db.GetSaleByClientSaleIDParams) (db.GetSaleByClientSaleIDRow, error) {
	s, ok := f.salesByCid[uuid.UUID(arg.ClientSaleID.Bytes)]
	if !ok || s.StoreID != arg.StoreID {
		return db.GetSaleByClientSaleIDRow{}, pgx.ErrNoRows
	}
	return db.GetSaleByClientSaleIDRow{
		ID:           s.ID,
		ReceiptNo:    s.ReceiptNo,
		Total:        s.Total,
		NeedsReview:  s.NeedsReview,
		ReviewReason: s.ReviewReason,
	}, nil
}
func (f *fakeOfflineStore) GetProductAnyStatusForUpdate(_ context.Context, arg db.GetProductAnyStatusForUpdateParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || (p.StoreID != 0 && p.StoreID != arg.StoreID) {
		return db.Product{}, pgx.ErrNoRows
	}
	return p, nil
}
func (f *fakeOfflineStore) InsertOfflineSale(_ context.Context, arg db.InsertOfflineSaleParams) error {
	if f.salesByCid == nil {
		f.salesByCid = map[uuid.UUID]db.InsertOfflineSaleParams{}
	}
	f.salesByCid[uuid.UUID(arg.ClientSaleID.Bytes)] = arg
	return nil
}
func (f *fakeOfflineStore) InsertSaleItem(_ context.Context, arg db.InsertSaleItemParams) error {
	f.items = append(f.items, arg)
	return nil
}
func (f *fakeOfflineStore) InsertPayment(_ context.Context, _ db.InsertPaymentParams) error {
	return nil
}
func (f *fakeOfflineStore) UpdateProductStockDelta(_ context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error) {
	p := f.products[arg.ID]
	p.StockQuantity += arg.Delta
	f.products[arg.ID] = p
	return p, nil
}
func (f *fakeOfflineStore) SetProductStockZero(_ context.Context, arg db.SetProductStockZeroParams) (db.Product, error) {
	p := f.products[arg.ID]
	p.StockQuantity = 0
	f.products[arg.ID] = p
	return p, nil
}
func (f *fakeOfflineStore) InsertStockMovement(_ context.Context, arg db.InsertStockMovementParams) (db.StockMovement, error) {
	f.moves = append(f.moves, arg)
	return db.StockMovement{}, nil
}
func (f *fakeOfflineStore) InsertAuditLog(_ context.Context, _ db.InsertAuditLogParams) (uuid.UUID, error) {
	return uuid.New(), nil
}
func (f *fakeOfflineStore) MarkSaleReviewed(_ context.Context, arg db.MarkSaleReviewedParams) (db.MarkSaleReviewedRow, error) {
	return db.MarkSaleReviewedRow{ID: arg.ID, NeedsReview: false}, nil
}

func TestSyncOfflineSalesRules(t *testing.T) {
	cashierID := uuid.New()
	otherID := uuid.New()
	ownerID := uuid.New()
	now := time.Date(2026, 12, 9, 12, 0, 0, 0, time.UTC)

	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: cashierID, StoreID: 1, Role: "cashier", Name: "Kasir 1"})
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: ownerID, StoreID: 1, Role: "owner", Name: "Owner"})

	t.Run("idempotent duplicate dan stok hanya berkurang sekali", func(t *testing.T) {
		pid := uuid.New()
		cid := uuid.New()
		st := &fakeOfflineStore{
			stockEnabled: true,
			products: map[uuid.UUID]db.Product{
				pid: {ID: pid, Name: "Kopi", Price: 15000, IsActive: true, TrackStock: true, StockQuantity: 5},
			},
		}
		svc := &Service{oq: st, now: func() time.Time { return now }}
		req := &posv1.SyncOfflineSalesRequest{
			Sales: []*posv1.OfflineSaleInput{{
				ClientSaleId:    cid.String(),
				ClientReceiptNo: "OFF-1-20261209-0001",
				OccurredAt:      now.Add(-5 * time.Minute).Format(time.RFC3339),
				CashierId:       cashierID.String(),
				Items:           []*posv1.OfflineSaleItemInput{{ProductId: pid.String(), Qty: 2, ClientUnitPrice: 15000, ProductName: "Kopi"}},
				CashReceived:    50000,
			}},
		}

		res1, err := svc.SyncOfflineSales(cashierCtx, connect.NewRequest(req))
		if err != nil || res1.Msg.Results[0].Status != "created" || st.products[pid].StockQuantity != 3 {
			t.Fatalf("sync pertama gagal: res=%+v err=%v stock=%d", res1, err, st.products[pid].StockQuantity)
		}

		res2, err := svc.SyncOfflineSales(cashierCtx, connect.NewRequest(req))
		if err != nil || res2.Msg.Results[0].Status != "duplicate" || res2.Msg.Results[0].ReceiptNo != res1.Msg.Results[0].ReceiptNo {
			t.Fatalf("sync kedua harus duplicate dengan nomor sama: res=%+v err=%v", res2, err)
		}
		if st.products[pid].StockQuantity != 3 {
			t.Fatalf("stok tidak boleh berkurang dua kali: %d", st.products[pid].StockQuantity)
		}
	})

	t.Run("stok kurang, harga berubah, waktu tidak wajar, produk arsip, dan beda kasir", func(t *testing.T) {
		pStok := uuid.New()
		pArsip := uuid.New()
		st := &fakeOfflineStore{
			stockEnabled: true,
			products: map[uuid.UUID]db.Product{
				pStok:  {ID: pStok, Name: "Susu", Price: 20000, IsActive: true, TrackStock: true, StockQuantity: 1},
				pArsip: {ID: pArsip, Name: "Lama", Price: 10000, IsActive: false},
			},
		}
		svc := &Service{oq: st, now: func() time.Time { return now }}

		// Stok kurang (1 < 2) + harga berubah (15000 != 20000) + waktu masa depan
		cid1 := uuid.New()
		res, err := svc.SyncOfflineSales(cashierCtx, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
			Sales: []*posv1.OfflineSaleInput{{
				ClientSaleId: cid1.String(),
				OccurredAt:   now.Add(2 * time.Hour).Format(time.RFC3339),
				CashierId:    cashierID.String(),
				Items:        []*posv1.OfflineSaleItemInput{{ProductId: pStok.String(), Qty: 2, ClientUnitPrice: 15000, ProductName: "Susu"}},
				CashReceived: 40000,
			}},
		}))
		if err != nil {
			t.Fatalf("err=%v", err)
		}
		r := res.Msg.Results[0]
		if !r.NeedsReview || !strings.Contains(r.ReviewReason, "stok_kurang") || !strings.Contains(r.ReviewReason, "harga_berubah") || !strings.Contains(r.ReviewReason, "waktu_tidak_wajar") {
			t.Fatalf("review reason kurang: %+v", r)
		}
		if st.products[pStok].StockQuantity != 0 {
			t.Fatalf("stok harus berhenti di 0, dapat %d", st.products[pStok].StockQuantity)
		}

		// Produk arsip -> conflict tanpa transaksi parsial
		cid2 := uuid.New()
		resArsip, err := svc.SyncOfflineSales(cashierCtx, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
			Sales: []*posv1.OfflineSaleInput{{
				ClientSaleId: cid2.String(),
				CashierId:    cashierID.String(),
				Items:        []*posv1.OfflineSaleItemInput{{ProductId: pArsip.String(), Qty: 1, ClientUnitPrice: 10000, ProductName: "Lama"}},
				CashReceived: 10000,
			}},
		}))
		if err != nil || resArsip.Msg.Results[0].Status != "conflict" {
			t.Fatalf("produk arsip harus conflict: res=%+v err=%v", resArsip, err)
		}

		// Beda pemilik transaksi -> PermissionDenied
		_, err = svc.SyncOfflineSales(cashierCtx, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
			Sales: []*posv1.OfflineSaleInput{{
				ClientSaleId: uuid.NewString(),
				CashierId:    otherID.String(),
				Items:        []*posv1.OfflineSaleItemInput{{ProductId: pStok.String(), Qty: 1, ClientUnitPrice: 20000, ProductName: "Susu"}},
				CashReceived: 20000,
			}},
		}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("beda kasir harus PermissionDenied, dapat %v", err)
		}

		// MarkSaleReviewed: karyawan ditolak, owner sukses
		_, err = svc.MarkSaleReviewed(cashierCtx, connect.NewRequest(&posv1.MarkSaleReviewedRequest{SaleId: uuid.NewString()}))
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
			t.Fatalf("MarkSaleReviewed cashier harus PermissionDenied, dapat %v", err)
		}
		revRes, err := svc.MarkSaleReviewed(ownerCtx, connect.NewRequest(&posv1.MarkSaleReviewedRequest{SaleId: r.SaleId}))
		if err != nil || revRes.Msg.NeedsReview {
			t.Fatalf("MarkSaleReviewed owner gagal: res=%+v err=%v", revRes, err)
		}
	})
}
