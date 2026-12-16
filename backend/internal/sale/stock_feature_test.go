package sale

import (
	"context"
	"errors"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

type fakeStockFeatureStore struct {
	enabled bool
}

func (f *fakeStockFeatureStore) GetStockFeatureSetting(_ context.Context, _ int32) (bool, error) {
	return f.enabled, nil
}

func (f *fakeStockFeatureStore) UpdateStockFeatureSetting(_ context.Context, arg db.UpdateStockFeatureSettingParams) (bool, error) {
	f.enabled = arg.StockFeatureEnabled
	return arg.StockFeatureEnabled, nil
}

func TestShouldDeductStock(t *testing.T) {
	if shouldDeductStock(false, true) {
		t.Fatal("saklar toko OFF tidak boleh memotong stok meski track_stock=true")
	}
	if shouldDeductStock(true, false) {
		t.Fatal("track_stock=false tidak boleh memotong stok meski saklar toko ON")
	}
	if !shouldDeductStock(true, true) {
		t.Fatal("saklar toko ON dan track_stock=true harus memotong stok")
	}
}

func TestStockFeatureSettingRBAC(t *testing.T) {
	svc := &Service{sfq: &fakeStockFeatureStore{enabled: false}}
	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner"})

	_, err := svc.UpdateStockFeatureSetting(cashierCtx, connect.NewRequest(&posv1.UpdateStockFeatureSettingRequest{Enabled: true}))
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("cashier UpdateStockFeatureSetting: err=%v, mau PermissionDenied", err)
	}

	res, err := svc.UpdateStockFeatureSetting(ownerCtx, connect.NewRequest(&posv1.UpdateStockFeatureSettingRequest{Enabled: true}))
	if err != nil || !res.Msg.Enabled {
		t.Fatalf("owner UpdateStockFeatureSetting: err=%v res=%+v", err, res)
	}

	getRes, err := svc.GetStockFeatureSetting(cashierCtx, connect.NewRequest(&posv1.GetStockFeatureSettingRequest{}))
	if err != nil || !getRes.Msg.Enabled {
		t.Fatalf("cashier GetStockFeatureSetting: err=%v res=%+v", err, getRes)
	}
}
