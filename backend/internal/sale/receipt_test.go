package sale

import (
	"context"
	"errors"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeReceiptStore struct {
	sale     db.GetReceiptSaleRow
	saleErr  error
	items    []db.ListSaleItemsBySaleIDsRow
	settings db.GetStoreReceiptSettingsRow
}

func (f *fakeReceiptStore) GetReceiptSale(_ context.Context, _ db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error) {
	return f.sale, f.saleErr
}

func (f *fakeReceiptStore) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return f.items, nil
}

func (f *fakeReceiptStore) GetStoreReceiptSettings(_ context.Context, _ int32) (db.GetStoreReceiptSettingsRow, error) {
	return f.settings, nil
}

func (f *fakeReceiptStore) UpdateStoreReceiptSettings(_ context.Context, arg db.UpdateStoreReceiptSettingsParams) (db.UpdateStoreReceiptSettingsRow, error) {
	f.settings = db.GetStoreReceiptSettingsRow{
		StoreName:  arg.StoreName,
		Address:    arg.Address,
		Phone:      arg.Phone,
		FooterText: arg.FooterText,
	}
	return db.UpdateStoreReceiptSettingsRow(f.settings), nil
}

func TestGetReceipt(t *testing.T) {
	txID := uuid.New()
	svc := &Service{
		rq: &fakeReceiptStore{
			sale: db.GetReceiptSaleRow{
				ID:            txID,
				ReceiptNo:     "KSR1-20261209-0101",
				Total:         36000,
				PaymentMethod: "cash",
				CreatedAt:     pgtype.Timestamptz{Time: time.Now(), Valid: true},
				CashReceived:  50000,
				ChangeAmount:  14000,
				CashierName:   "Sari",
			},
			items: []db.ListSaleItemsBySaleIDsRow{
				{SaleID: txID, NameSnapshot: "Kopi Susu", PriceSnapshot: 18000, Qty: 2, Subtotal: 36000},
			},
			settings: db.GetStoreReceiptSettingsRow{
				StoreName:  "Kopi Nusantara",
				Address:    "Jl. Merdeka 10",
				Phone:      "08123456789",
				FooterText: "Terima kasih!",
			},
		},
	}

	t.Run("berhasil mengembalikan item dan total", func(t *testing.T) {
		ctx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
		res, err := svc.GetReceipt(ctx, connect.NewRequest(&posv1.GetReceiptRequest{TransactionId: txID.String()}))
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		r := res.Msg.Receipt
		if r.Total != 36000 || r.CashReceived != 50000 || r.Change != 14000 {
			t.Fatalf("nominal salah: %+v", r)
		}
		if len(r.Items) != 1 || r.Items[0].Name != "Kopi Susu" {
			t.Fatalf("items salah: %+v", r.Items)
		}
		if r.Store.StoreName != "Kopi Nusantara" {
			t.Fatalf("store salah: %+v", r.Store)
		}
	})

	t.Run("tanpa sesi ditolak", func(t *testing.T) {
		_, err := svc.GetReceipt(context.Background(), connect.NewRequest(&posv1.GetReceiptRequest{TransactionId: txID.String()}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeUnauthenticated {
			t.Fatalf("err = %v, mau Unauthenticated", err)
		}
	})

	t.Run("transaksi tidak ada", func(t *testing.T) {
		notFoundSvc := &Service{rq: &fakeReceiptStore{saleErr: pgx.ErrNoRows}}
		ctx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
		_, err := notFoundSvc.GetReceipt(ctx, connect.NewRequest(&posv1.GetReceiptRequest{TransactionId: uuid.NewString()}))
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeNotFound {
			t.Fatalf("err = %v, mau NotFound", err)
		}
	})
}

func TestUpdateStoreReceiptSettingsRBAC(t *testing.T) {
	svc := &Service{rq: &fakeReceiptStore{}}

	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
	_, err := svc.UpdateStoreReceiptSettings(cashierCtx, connect.NewRequest(&posv1.UpdateStoreReceiptSettingsRequest{
		Settings: &posv1.StoreReceiptSettings{StoreName: "Toko Baru"},
	}))
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("cashier update: err = %v, mau PermissionDenied", err)
	}

	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner"})
	res, err := svc.UpdateStoreReceiptSettings(ownerCtx, connect.NewRequest(&posv1.UpdateStoreReceiptSettingsRequest{
		Settings: &posv1.StoreReceiptSettings{StoreName: "Toko Baru", FooterText: "Sampai jumpa"},
	}))
	if err != nil {
		t.Fatalf("owner update err = %v", err)
	}
	if res.Msg.Settings.StoreName != "Toko Baru" {
		t.Fatalf("store_name = %q", res.Msg.Settings.StoreName)
	}
}
