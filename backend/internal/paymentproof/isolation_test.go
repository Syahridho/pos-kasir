package paymentproof

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/db"
)

type fakeProofGetter struct {
	proofs map[uuid.UUID]db.PaymentProof
}

func (f *fakeProofGetter) GetPaymentProofByID(_ context.Context, arg db.GetPaymentProofByIDParams) (db.PaymentProof, error) {
	p, ok := f.proofs[arg.ID]
	if !ok || p.StoreID != arg.StoreID {
		return db.PaymentProof{}, pgx.ErrNoRows
	}
	return p, nil
}

func TestPaymentProofHTTPHandlerStoreIsolation(t *testing.T) {
	const storeA int32 = 10
	const storeB int32 = 20

	dir := t.TempDir()
	st, err := NewLocalProofStorage(dir)
	if err != nil {
		t.Fatal(err)
	}

	proofA := uuid.New()
	proofB := uuid.New()
	pathA := "10/2026/12/" + proofA.String() + ".jpg"
	pathB := "20/2026/12/" + proofB.String() + ".jpg"
	if err := st.Put(context.Background(), pathA, []byte("bukti-toko-a")); err != nil {
		t.Fatal(err)
	}
	if err := st.Put(context.Background(), pathB, []byte("bukti-toko-b")); err != nil {
		t.Fatal(err)
	}

	getter := &fakeProofGetter{
		proofs: map[uuid.UUID]db.PaymentProof{
			proofA: {ID: proofA, StoreID: storeA, StoragePath: pathA, MimeType: "image/jpeg"},
			proofB: {ID: proofB, StoreID: storeB, StoragePath: pathB, MimeType: "image/jpeg"},
		},
	}

	tokens := &stubTokenStore{tokens: map[string]stubTokenEntry{}}
	_ = tokens.SaveToken(context.Background(), "tok-a-valid", storeA, proofA, time.Minute)
	_ = tokens.SaveToken(context.Background(), "tok-a-forged-b", storeA, proofB, time.Minute)

	h := NewHTTPHandler(getter, st, tokens)

	// Token valid milik Toko A -> 200 OK
	recOK := httptest.NewRecorder()
	h.ServeHTTP(recOK, httptest.NewRequest(http.MethodGet, "/proofs/tok-a-valid", nil))
	if recOK.Code != http.StatusOK || recOK.Body.String() != "bukti-toko-a" {
		t.Fatalf("token valid Toko A gagal: code=%d body=%q", recOK.Code, recOK.Body.String())
	}

	// Token Toko A yang menunjuk proofID milik Toko B -> 404 NotFound (tidak bocor)
	recCross := httptest.NewRecorder()
	h.ServeHTTP(recCross, httptest.NewRequest(http.MethodGet, "/proofs/tok-a-forged-b", nil))
	if recCross.Code != http.StatusNotFound {
		t.Fatalf("token lintas toko harus 404, dapat %d", recCross.Code)
	}
}
