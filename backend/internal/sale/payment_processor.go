package sale

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
)

// PaymentResult adalah hasil validasi dan perhitungan pembayaran di server.
type PaymentResult struct {
	Method           string
	ProtoMethod      posv1.PaymentMethod
	CashReceived     int64
	Change           int64
	PaymentReference pgtype.Text
}

// PaymentProcessor memproses pembayaran sesuai metode (Cash, QRIS, dll).
type PaymentProcessor interface {
	Process(ctx context.Context, total int64, cashReceived int64) (PaymentResult, error)
}

type CashProcessor struct{}

func (CashProcessor) Process(_ context.Context, total int64, cashReceived int64) (PaymentResult, error) {
	if cashReceived < total {
		return PaymentResult{}, connect.NewError(connect.CodeInvalidArgument, errors.New("uang yang diterima kurang"))
	}
	return PaymentResult{
		Method:       "cash",
		ProtoMethod:  posv1.PaymentMethod_CASH,
		CashReceived: cashReceived,
		Change:       cashReceived - total,
	}, nil
}

type QrisManualProcessor struct{}

func (QrisManualProcessor) Process(_ context.Context, total int64, _ int64) (PaymentResult, error) {
	// TODO: integrasi payment gateway (verifikasi status transaksi & simpan payment_reference)
	return PaymentResult{
		Method:       "qris",
		ProtoMethod:  posv1.PaymentMethod_QRIS,
		CashReceived: total,
		Change:       0,
	}, nil
}

func processorFor(method posv1.PaymentMethod) (PaymentProcessor, error) {
	switch method {
	case posv1.PaymentMethod_CASH:
		return CashProcessor{}, nil
	case posv1.PaymentMethod_QRIS:
		return QrisManualProcessor{}, nil
	default:
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("metode pembayaran tidak dikenali"))
	}
}

func toProtoPaymentMethod(method string) posv1.PaymentMethod {
	if method == "qris" {
		return posv1.PaymentMethod_QRIS
	}
	return posv1.PaymentMethod_CASH
}
