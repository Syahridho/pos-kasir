package sale

import (
	"context"
	"errors"
	"testing"

	"connectrpc.com/connect"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
)

func TestCashProcessor(t *testing.T) {
	ctx := context.Background()
	p := CashProcessor{}

	t.Run("uang kurang ditolak", func(t *testing.T) {
		_, err := p.Process(ctx, 50000, 40000)
		var cerr *connect.Error
		if !errors.As(err, &cerr) || cerr.Code() != connect.CodeInvalidArgument {
			t.Fatalf("err = %v, mau InvalidArgument", err)
		}
	})

	t.Run("uang pas sukses", func(t *testing.T) {
		res, err := p.Process(ctx, 50000, 50000)
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		if res.Method != "cash" || res.CashReceived != 50000 || res.Change != 0 {
			t.Fatalf("hasil tidak sesuai: %+v", res)
		}
	})

	t.Run("uang lebih kembalian benar", func(t *testing.T) {
		res, err := p.Process(ctx, 18000, 100000)
		if err != nil {
			t.Fatalf("err = %v", err)
		}
		if res.Method != "cash" || res.CashReceived != 100000 || res.Change != 82000 {
			t.Fatalf("hasil tidak sesuai: %+v", res)
		}
	})
}

func TestQrisManualProcessor(t *testing.T) {
	ctx := context.Background()
	p := QrisManualProcessor{}

	res, err := p.Process(ctx, 75000, 0)
	if err != nil {
		t.Fatalf("err = %v", err)
	}
	if res.Method != "qris" || res.ProtoMethod != posv1.PaymentMethod_QRIS {
		t.Fatalf("method salah: %+v", res)
	}
	if res.CashReceived != 75000 || res.Change != 0 {
		t.Fatalf("cashReceived/change salah: %+v", res)
	}
}

func TestProcessorFor(t *testing.T) {
	if _, err := processorFor(posv1.PaymentMethod_CASH); err != nil {
		t.Fatalf("CASH gagal: %v", err)
	}
	if _, err := processorFor(posv1.PaymentMethod_QRIS); err != nil {
		t.Fatalf("QRIS gagal: %v", err)
	}
	if _, err := processorFor(posv1.PaymentMethod(99)); err == nil {
		t.Fatal("metode tidak dikenal seharusnya ditolak")
	}
}
