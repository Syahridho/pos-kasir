package sale

import (
	"strings"
	"testing"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
)

// cashier_id tidak boleh bisa dikirim klien: tidak ada field-nya di request.
func TestCreateSaleRequestHasNoCashierField(t *testing.T) {
	fields := (&posv1.CreateSaleRequest{}).ProtoReflect().Descriptor().Fields()
	for i := 0; i < fields.Len(); i++ {
		name := string(fields.Get(i).Name())
		if strings.Contains(name, "cashier") {
			t.Fatalf("request tidak boleh punya field %q", name)
		}
	}
}

// Response boleh membawa cashier karena diisi server dari sesi.
func TestCreateSaleResponseHasCashierFields(t *testing.T) {
	resp := &posv1.CreateSaleResponse{CashierId: "id", CashierName: "Sari"}
	if resp.GetCashierId() != "id" || resp.GetCashierName() != "Sari" {
		t.Fatal("field cashier tidak terbaca")
	}
}
