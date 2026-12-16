package sale

import (
	"context"
	"errors"
	"strings"
	"testing"

	"connectrpc.com/connect"
	"github.com/google/uuid"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func makeSampleQris(includeAmount bool) string {
	tlvs := []TLV{
		{Tag: "00", Value: "01"},
		{Tag: "01", Value: "11"},
		{Tag: "26", Value: EncodeEMVTLV([]TLV{
			{Tag: "00", Value: "ID.CO.QRIS.WWW"},
			{Tag: "02", Value: "ID1020030040050"},
		})},
		{Tag: "52", Value: "5499"},
		{Tag: "53", Value: "360"},
	}
	if includeAmount {
		tlvs = append(tlvs, TLV{Tag: "54", Value: "10000"})
	}
	tlvs = append(tlvs,
		TLV{Tag: "58", Value: "ID"},
		TLV{Tag: "59", Value: "KOPI NUSANTARA"},
		TLV{Tag: "60", Value: "JAKARTA"},
	)
	body := EncodeEMVTLV(tlvs) + "6304"
	return body + CRC16CCITT([]byte(body))
}

func TestBuildDynamicQris(t *testing.T) {
	t.Run("tanpa tag 54 menjadi dinamis dengan nominal dan CRC valid", func(t *testing.T) {
		staticPayload := makeSampleQris(false)
		dyn, err := BuildDynamicQris(staticPayload, 45000)
		if err != nil {
			t.Fatalf("err = %v", err)
		}

		merchant, nmid, err := ValidateStaticQris(dyn)
		if err != nil {
			t.Fatalf("CRC hasil dinamis tidak valid: %v", err)
		}
		if merchant != "KOPI NUSANTARA" || nmid != "ID1020030040050" {
			t.Fatalf("merchant=%q nmid=%q", merchant, nmid)
		}

		items, err := ParseEMVTLV(dyn)
		if err != nil {
			t.Fatalf("ParseEMVTLV err = %v", err)
		}

		var tag01, tag54 string
		for _, it := range items {
			if it.Tag == "01" {
				tag01 = it.Value
			}
			if it.Tag == "54" {
				tag54 = it.Value
			}
		}
		if tag01 != "12" {
			t.Fatalf("tag 01 = %q, mau 12", tag01)
		}
		if tag54 != "45000" {
			t.Fatalf("tag 54 = %q, mau 45000", tag54)
		}
		if !strings.Contains(dyn, "53033605405450005802ID") {
			t.Fatalf("urutan tag 54 tidak tepat: %s", dyn)
		}
	})

	t.Run("payload yang sudah punya tag 54 diganti nominalnya", func(t *testing.T) {
		staticWithAmt := makeSampleQris(true)
		dyn, err := BuildDynamicQris(staticWithAmt, 125000)
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		if _, _, err := ValidateStaticQris(dyn); err != nil {
			t.Fatalf("CRC tidak valid: %v", err)
		}
		items, _ := ParseEMVTLV(dyn)
		count54 := 0
		var tag54 string
		for _, it := range items {
			if it.Tag == "54" {
				count54++
				tag54 = it.Value
			}
		}
		if count54 != 1 || tag54 != "125000" {
			t.Fatalf("count54=%d tag54=%q", count54, tag54)
		}
	})

	t.Run("nominal <= 0 ditolak", func(t *testing.T) {
		if _, err := BuildDynamicQris(makeSampleQris(false), 0); err == nil {
			t.Fatal("seharusnya menolak nominal 0")
		}
	})
}

type fakeQrisStore struct {
	payload string
}

func (f *fakeQrisStore) GetStoreQrisPayload(_ context.Context, _ int32) (string, error) {
	return f.payload, nil
}

func (f *fakeQrisStore) UpdateStoreQrisPayload(_ context.Context, arg db.UpdateStoreQrisPayloadParams) (string, error) {
	f.payload = arg.QrisStaticPayload
	return arg.QrisStaticPayload, nil
}

func TestQrisSettingsRBAC(t *testing.T) {
	svc := &Service{qq: &fakeQrisStore{payload: makeSampleQris(false)}}
	cashierCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "cashier"})
	ownerCtx := auth.WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 1, Role: "owner"})

	_, err := svc.GetQrisSettings(cashierCtx, connect.NewRequest(&posv1.GetQrisSettingsRequest{}))
	var cerr *connect.Error
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("cashier GetQrisSettings: err = %v, mau PermissionDenied", err)
	}

	_, err = svc.UpdateQrisSettings(cashierCtx, connect.NewRequest(&posv1.UpdateQrisSettingsRequest{
		QrisStaticPayload: makeSampleQris(false),
	}))
	if !errors.As(err, &cerr) || cerr.Code() != connect.CodePermissionDenied {
		t.Fatalf("cashier UpdateQrisSettings: err = %v, mau PermissionDenied", err)
	}

	res, err := svc.GetQrisSettings(ownerCtx, connect.NewRequest(&posv1.GetQrisSettingsRequest{}))
	if err != nil || !res.Msg.Settings.Configured {
		t.Fatalf("owner GetQrisSettings: err=%v res=%+v", err, res)
	}
}
