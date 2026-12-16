package sale

import (
	"context"
	"testing"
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

type multiStoreOfflineFake struct {
	stockEnabled map[int32]bool
	products     map[uuid.UUID]db.Product
	sales        map[uuid.UUID]db.InsertOfflineSaleParams
	audits       []db.InsertAuditLogParams
}

func (f *multiStoreOfflineFake) GetStockFeatureSetting(_ context.Context, storeID int32) (bool, error) {
	return f.stockEnabled[storeID], nil
}
func (f *multiStoreOfflineFake) GetOpenShiftByCashier(_ context.Context, _ db.GetOpenShiftByCashierParams) (db.GetOpenShiftByCashierRow, error) {
	return db.GetOpenShiftByCashierRow{}, pgx.ErrNoRows
}
func (f *multiStoreOfflineFake) GetShiftByID(_ context.Context, _ db.GetShiftByIDParams) (db.GetShiftByIDRow, error) {
	return db.GetShiftByIDRow{}, pgx.ErrNoRows
}
func (f *multiStoreOfflineFake) GetSaleByClientSaleID(_ context.Context, arg db.GetSaleByClientSaleIDParams) (db.GetSaleByClientSaleIDRow, error) {
	for _, s := range f.sales {
		if s.StoreID == arg.StoreID && s.ClientSaleID == arg.ClientSaleID {
			return db.GetSaleByClientSaleIDRow{
				ID:           s.ID,
				ReceiptNo:    s.ReceiptNo,
				Total:        s.Total,
				NeedsReview:  s.NeedsReview,
				ReviewReason: s.ReviewReason,
			}, nil
		}
	}
	return db.GetSaleByClientSaleIDRow{}, pgx.ErrNoRows
}
func (f *multiStoreOfflineFake) GetProductAnyStatusForUpdate(_ context.Context, arg db.GetProductAnyStatusForUpdateParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || p.StoreID != arg.StoreID {
		return db.Product{}, pgx.ErrNoRows
	}
	return p, nil
}
func (f *multiStoreOfflineFake) InsertOfflineSale(_ context.Context, arg db.InsertOfflineSaleParams) error {
	f.sales[arg.ID] = arg
	return nil
}
func (f *multiStoreOfflineFake) InsertSaleItem(_ context.Context, _ db.InsertSaleItemParams) error {
	return nil
}
func (f *multiStoreOfflineFake) InsertPayment(_ context.Context, _ db.InsertPaymentParams) error {
	return nil
}
func (f *multiStoreOfflineFake) UpdateProductStockDelta(_ context.Context, arg db.UpdateProductStockDeltaParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || p.StoreID != arg.StoreID {
		return db.Product{}, pgx.ErrNoRows
	}
	p.StockQuantity += arg.Delta
	f.products[arg.ID] = p
	return p, nil
}
func (f *multiStoreOfflineFake) SetProductStockZero(_ context.Context, arg db.SetProductStockZeroParams) (db.Product, error) {
	p, ok := f.products[arg.ID]
	if !ok || p.StoreID != arg.StoreID {
		return db.Product{}, pgx.ErrNoRows
	}
	p.StockQuantity = 0
	f.products[arg.ID] = p
	return p, nil
}
func (f *multiStoreOfflineFake) InsertStockMovement(_ context.Context, _ db.InsertStockMovementParams) (db.StockMovement, error) {
	return db.StockMovement{}, nil
}
func (f *multiStoreOfflineFake) InsertAuditLog(_ context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error) {
	f.audits = append(f.audits, arg)
	return uuid.New(), nil
}
func (f *multiStoreOfflineFake) MarkSaleReviewed(_ context.Context, arg db.MarkSaleReviewedParams) (db.MarkSaleReviewedRow, error) {
	s, ok := f.sales[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.MarkSaleReviewedRow{}, pgx.ErrNoRows
	}
	s.NeedsReview = false
	f.sales[arg.ID] = s
	return db.MarkSaleReviewedRow{ID: arg.ID, NeedsReview: false}, nil
}

type multiStoreVoidFake struct {
	settings map[int32]db.GetVoidSettingsRow
	sales    map[uuid.UUID]db.Sale
	owners   map[int32]uuid.UUID
	audits   []db.InsertAuditLogParams
}

func (f *multiStoreVoidFake) GetVoidSettings(_ context.Context, storeID int32) (db.GetVoidSettingsRow, error) {
	st, ok := f.settings[storeID]
	if !ok {
		return db.GetVoidSettingsRow{}, pgx.ErrNoRows
	}
	return st, nil
}
func (f *multiStoreVoidFake) UpdateVoidPinHash(_ context.Context, arg db.UpdateVoidPinHashParams) error {
	st := f.settings[arg.StoreID]
	st.VoidPinHash = arg.VoidPinHash.String
	f.settings[arg.StoreID] = st
	return nil
}
func (f *multiStoreVoidFake) UpdateVoidWindowMinutes(_ context.Context, arg db.UpdateVoidWindowMinutesParams) (int32, error) {
	st := f.settings[arg.StoreID]
	st.EmployeeVoidWindowMinutes = arg.EmployeeVoidWindowMinutes
	f.settings[arg.StoreID] = st
	return arg.EmployeeVoidWindowMinutes, nil
}
func (f *multiStoreVoidFake) GetSaleForUpdate(_ context.Context, arg db.GetSaleForUpdateParams) (db.Sale, error) {
	s, ok := f.sales[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.Sale{}, pgx.ErrNoRows
	}
	return s, nil
}
func (f *multiStoreVoidFake) MarkSaleVoided(_ context.Context, arg db.MarkSaleVoidedParams) (db.Sale, error) {
	s, ok := f.sales[arg.ID]
	if !ok || s.StoreID != arg.StoreID {
		return db.Sale{}, pgx.ErrNoRows
	}
	s.Status = "voided"
	s.VoidedAt = arg.VoidedAt
	s.VoidedBy = arg.VoidedBy
	s.AuthorizedBy = arg.AuthorizedBy
	f.sales[arg.ID] = s
	return s, nil
}
func (f *multiStoreVoidFake) ListSaleStockMovements(_ context.Context, _ db.ListSaleStockMovementsParams) ([]db.ListSaleStockMovementsRow, error) {
	return nil, nil
}
func (f *multiStoreVoidFake) UpdateProductStockDelta(_ context.Context, _ db.UpdateProductStockDeltaParams) (db.Product, error) {
	return db.Product{}, nil
}
func (f *multiStoreVoidFake) InsertStockMovement(_ context.Context, _ db.InsertStockMovementParams) (db.StockMovement, error) {
	return db.StockMovement{}, nil
}
func (f *multiStoreVoidFake) GetDiscount(_ context.Context, _ db.GetDiscountParams) (db.Discount, error) {
	return db.Discount{}, pgx.ErrNoRows
}
func (f *multiStoreVoidFake) DecrementDiscountUsage(_ context.Context, _ db.DecrementDiscountUsageParams) (db.Discount, error) {
	return db.Discount{}, pgx.ErrNoRows
}
func (f *multiStoreVoidFake) GetStoreOwnerID(_ context.Context, storeID int32) (uuid.UUID, error) {
	return f.owners[storeID], nil
}
func (f *multiStoreVoidFake) InsertAuditLog(_ context.Context, arg db.InsertAuditLogParams) (uuid.UUID, error) {
	f.audits = append(f.audits, arg)
	return uuid.New(), nil
}

type multiStoreReceiptFake struct {
	sales    map[uuid.UUID]struct {
		storeID int32
		row     db.GetReceiptSaleRow
	}
	settings map[int32]db.GetStoreReceiptSettingsRow
}

func (f *multiStoreReceiptFake) GetReceiptSale(_ context.Context, arg db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error) {
	s, ok := f.sales[arg.ID]
	if !ok || s.storeID != arg.StoreID {
		return db.GetReceiptSaleRow{}, pgx.ErrNoRows
	}
	return s.row, nil
}
func (f *multiStoreReceiptFake) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return nil, nil
}
func (f *multiStoreReceiptFake) GetStoreReceiptSettings(_ context.Context, storeID int32) (db.GetStoreReceiptSettingsRow, error) {
	st, ok := f.settings[storeID]
	if !ok {
		return db.GetStoreReceiptSettingsRow{}, pgx.ErrNoRows
	}
	return st, nil
}
func (f *multiStoreReceiptFake) UpdateStoreReceiptSettings(_ context.Context, arg db.UpdateStoreReceiptSettingsParams) (db.UpdateStoreReceiptSettingsRow, error) {
	row := db.GetStoreReceiptSettingsRow{
		StoreName:  arg.StoreName,
		Address:    arg.Address,
		Phone:      arg.Phone,
		FooterText: arg.FooterText,
	}
	f.settings[arg.StoreID] = row
	return db.UpdateStoreReceiptSettingsRow(row), nil
}

func TestSaleOfflineVoidReceiptIsolationBetweenStores(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	now := time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)
	ownerA := db.Employee{ID: uuid.New(), StoreID: storeA, Role: "owner", Name: "Owner A", IsActive: true, Status: "active"}
	ownerB := db.Employee{ID: uuid.New(), StoreID: storeB, Role: "owner", Name: "Owner B", IsActive: true, Status: "active"}
	cashierA := db.Employee{ID: uuid.New(), StoreID: storeA, Role: "cashier", Name: "Kasir A", IsActive: true, Status: "active"}
	ctxOwnerA := auth.WithEmployee(context.Background(), ownerA)
	ctxOwnerB := auth.WithEmployee(context.Background(), ownerB)
	ctxCashierA := auth.WithEmployee(context.Background(), cashierA)

	prodA := uuid.New()
	prodB := uuid.New()
	sharedClientSaleID := uuid.New()

	// 1. Offline sync isolation:
	// - Toko A tidak bisa sync produk milik Toko B -> conflict.
	// - Toko A dan Toko B boleh memakai client_sale_id sama tanpa tabrakan.
	// - Audit log dan sale tercatat dengan StoreID masing-masing.
	// - Toko A tidak bisa MarkSaleReviewed pada transaksi Toko B -> NotFound.
	offStore := &multiStoreOfflineFake{
		stockEnabled: map[int32]bool{storeA: true, storeB: true},
		products: map[uuid.UUID]db.Product{
			prodA: {ID: prodA, StoreID: storeA, Name: "Kopi A", Price: 15000, IsActive: true, TrackStock: true, StockQuantity: 10},
			prodB: {ID: prodB, StoreID: storeB, Name: "Kopi B", Price: 25000, IsActive: true, TrackStock: true, StockQuantity: 10},
		},
		sales: map[uuid.UUID]db.InsertOfflineSaleParams{},
	}
	offSvc := &Service{oq: offStore, now: func() time.Time { return now }}

	resCross, err := offSvc.SyncOfflineSales(ctxOwnerA, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
		Sales: []*posv1.OfflineSaleInput{{
			ClientSaleId: uuid.NewString(),
			OccurredAt:   now.Add(-time.Minute).Format(time.RFC3339),
			Items:        []*posv1.OfflineSaleItemInput{{ProductId: prodB.String(), Qty: 1, ProductName: "Kopi B"}},
			CashReceived: 25000,
		}},
	}))
	if err != nil || resCross.Msg.Results[0].Status != "conflict" {
		t.Fatalf("Toko A sync produk Toko B harus conflict: res=%+v err=%v", resCross, err)
	}

	resA, err := offSvc.SyncOfflineSales(ctxOwnerA, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
		Sales: []*posv1.OfflineSaleInput{{
			ClientSaleId: sharedClientSaleID.String(),
			OccurredAt:   now.Add(-time.Minute).Format(time.RFC3339),
			Items:        []*posv1.OfflineSaleItemInput{{ProductId: prodA.String(), Qty: 1, ProductName: "Kopi A"}},
			CashReceived: 20000,
		}},
	}))
	if err != nil || resA.Msg.Results[0].Status != "created" {
		t.Fatalf("sync Toko A gagal: res=%+v err=%v", resA, err)
	}

	resB, err := offSvc.SyncOfflineSales(ctxOwnerB, connect.NewRequest(&posv1.SyncOfflineSalesRequest{
		Sales: []*posv1.OfflineSaleInput{{
			ClientSaleId: sharedClientSaleID.String(),
			OccurredAt:   now.Add(-time.Minute).Format(time.RFC3339),
			Items:        []*posv1.OfflineSaleItemInput{{ProductId: prodB.String(), Qty: 1, ProductName: "Kopi B"}},
			CashReceived: 30000,
		}},
	}))
	if err != nil || resB.Msg.Results[0].Status != "created" {
		t.Fatalf("sync Toko B dengan client_sale_id sama harus tetap created (unik per toko): res=%+v err=%v", resB, err)
	}
	if len(offStore.audits) != 2 || offStore.audits[0].StoreID != storeA || offStore.audits[1].StoreID != storeB {
		t.Fatalf("audit log store_id salah: %+v", offStore.audits)
	}

	_, err = offSvc.MarkSaleReviewed(ctxOwnerA, connect.NewRequest(&posv1.MarkSaleReviewedRequest{
		SaleId: resB.Msg.Results[0].SaleId,
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("Toko A MarkSaleReviewed transaksi Toko B harus NotFound, dapat %v", err)
	}

	// 2. Void isolation:
	// - Toko A tidak bisa void transaksi Toko B -> NotFound.
	// - Kasir Toko A memakai PIN Toko B ditolak (PIN dibaca dari store_settings toko sendiri).
	pinA, _ := bcrypt.GenerateFromPassword([]byte("111111"), bcrypt.MinCost)
	pinB, _ := bcrypt.GenerateFromPassword([]byte("222222"), bcrypt.MinCost)
	saleA := uuid.New()
	saleB := uuid.New()
	voidSt := &multiStoreVoidFake{
		settings: map[int32]db.GetVoidSettingsRow{
			storeA: {VoidPinHash: string(pinA), EmployeeVoidWindowMinutes: 60},
			storeB: {VoidPinHash: string(pinB), EmployeeVoidWindowMinutes: 60},
		},
		owners: map[int32]uuid.UUID{storeA: ownerA.ID, storeB: ownerB.ID},
		sales: map[uuid.UUID]db.Sale{
			saleA: {ID: saleA, StoreID: storeA, ReceiptNo: "KSR-A-1", Total: 15000, Status: "paid", PaymentMethod: "cash", CashierID: pgtype.UUID{Bytes: cashierA.ID, Valid: true}, CreatedAt: pgtype.Timestamptz{Time: now.Add(-5 * time.Minute), Valid: true}},
			saleB: {ID: saleB, StoreID: storeB, ReceiptNo: "KSR-B-1", Total: 25000, Status: "paid", PaymentMethod: "cash", CashierID: pgtype.UUID{Bytes: ownerB.ID, Valid: true}, CreatedAt: pgtype.Timestamptz{Time: now.Add(-5 * time.Minute), Valid: true}},
		},
	}
	voidSvc := &Service{vq: voidSt, now: func() time.Time { return now }}

	_, err = voidSvc.VoidSale(ctxOwnerA, connect.NewRequest(&posv1.VoidSaleRequest{
		SaleId:     saleB.String(),
		ReasonCode: "salah_input",
	}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("Owner A void transaksi Toko B harus NotFound, dapat %v", err)
	}

	_, err = voidSvc.VoidSale(ctxCashierA, connect.NewRequest(&posv1.VoidSaleRequest{
		SaleId:     saleA.String(),
		ReasonCode: "salah_input",
		OwnerPin:   "222222", // PIN milik Toko B!
	}))
	if connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("Kasir A memakai PIN Toko B harus PermissionDenied, dapat %v", err)
	}

	_, err = voidSvc.VoidSale(ctxCashierA, connect.NewRequest(&posv1.VoidSaleRequest{
		SaleId:     saleA.String(),
		ReasonCode: "salah_input",
		OwnerPin:   "111111", // PIN milik Toko A
	}))
	if err != nil {
		t.Fatalf("Kasir A void dengan PIN Toko A seharusnya sukses: %v", err)
	}
	if len(voidSt.audits) != 1 || voidSt.audits[0].StoreID != storeA {
		t.Fatalf("audit void harus tercatat ke storeA (%d), dapat %+v", storeA, voidSt.audits)
	}

	// 3. Receipt & store_settings isolation:
	recSt := &multiStoreReceiptFake{
		sales: map[uuid.UUID]struct {
			storeID int32
			row     db.GetReceiptSaleRow
		}{
			saleB: {storeID: storeB, row: db.GetReceiptSaleRow{ID: saleB, ReceiptNo: "KSR-B-1", Total: 25000, PaymentMethod: "cash"}},
		},
		settings: map[int32]db.GetStoreReceiptSettingsRow{
			storeA: {StoreName: "Warung A"},
			storeB: {StoreName: "Warung B"},
		},
	}
	recSvc := &Service{rq: recSt}
	_, err = recSvc.GetReceipt(ctxOwnerA, connect.NewRequest(&posv1.GetReceiptRequest{TransactionId: saleB.String()}))
	if connect.CodeOf(err) != connect.CodeNotFound {
		t.Fatalf("Toko A GetReceipt transaksi Toko B harus NotFound, dapat %v", err)
	}
	setA, err := recSvc.GetStoreReceiptSettings(ctxOwnerA, connect.NewRequest(&posv1.GetStoreReceiptSettingsRequest{}))
	if err != nil || setA.Msg.Settings.StoreName != "Warung A" {
		t.Fatalf("pengaturan struk Toko A salah: res=%+v err=%v", setA, err)
	}
	setB, err := recSvc.GetStoreReceiptSettings(ctxOwnerB, connect.NewRequest(&posv1.GetStoreReceiptSettingsRequest{}))
	if err != nil || setB.Msg.Settings.StoreName != "Warung B" {
		t.Fatalf("pengaturan struk Toko B salah: res=%+v err=%v", setB, err)
	}
}

func TestRejectOfflinePrefixReceiptNoOnOnlineRPC(t *testing.T) {
	ctx := auth.WithEmployee(context.Background(), db.Employee{
		ID:       uuid.New(),
		StoreID:  1,
		Name:     "Kasir A",
		Role:     "cashier",
		IsActive: true,
		Status:   "active",
	})
	svc := &Service{}

	_, err := svc.CreateSale(ctx, connect.NewRequest(&posv1.CreateSaleRequest{
		Id:        uuid.New().String(),
		ReceiptNo: "OFF-1-20261215-0001",
		Items:     []*posv1.SaleItemInput{{ProductId: uuid.New().String(), Qty: 1}},
	}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("CreateSale dengan receipt_no OFF- seharusnya InvalidArgument, dapat %v", err)
	}

	_, err = svc.CreateQrisPayment(ctx, connect.NewRequest(&posv1.CreateQrisPaymentRequest{
		Id:        uuid.New().String(),
		ReceiptNo: "off-1-20261215-0002",
		Items:     []*posv1.SaleItemInput{{ProductId: uuid.New().String(), Qty: 1}},
	}))
	if connect.CodeOf(err) != connect.CodeInvalidArgument {
		t.Fatalf("CreateQrisPayment dengan receipt_no OFF- seharusnya InvalidArgument, dapat %v", err)
	}
}
