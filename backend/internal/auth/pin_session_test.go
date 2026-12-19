package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

type fakePinSessionManager struct {
	*fakeSessionManager
	pending map[string]bool
}

func newFakePinSessionManager() *fakePinSessionManager {
	return &fakePinSessionManager{
		fakeSessionManager: newFakeSessionManager(),
		pending:            make(map[string]bool),
	}
}

func (m *fakePinSessionManager) MarkSessionPinPending(_ context.Context, h string, _ time.Duration) error {
	m.pending[h] = true
	return nil
}

func (m *fakePinSessionManager) IsSessionPinPending(_ context.Context, h string) (bool, error) {
	return m.pending[h], nil
}

func (m *fakePinSessionManager) MarkSessionPinVerified(_ context.Context, h string) error {
	delete(m.pending, h)
	return nil
}

func TestPinSessionFlowEmailAndGoogleAndInterceptorBypassBlocked(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakePinSessionManager()
	hasher := fastTestHasher()

	pwHash, _ := hasher.Hash(context.Background(), "rahasia-kasir-2026")
	pinHash, _ := hasher.Hash(context.Background(), "135790")

	withPinID := uuid.New()
	noPinID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: withPinID, StoreID: 1, Name: "Punya PIN", Email: "pin@toko.id",
		Role: "cashier", IsActive: true, Status: "active", StoreStatus: "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
		PinHash:      pgtype.Text{String: pinHash, Valid: true},
	})
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID: noPinID, StoreID: 1, Name: "Belum PIN", Email: "nopin@toko.id",
		Role: "owner", IsActive: true, Status: "active", StoreStatus: "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
	})

	h := NewHandlers(Config{SessionTTL: time.Hour}, store, sessions, &fakeVerifier{
		profiles: map[string]GoogleProfile{
			"g-pin":   {Email: "pin@toko.id", Name: "Punya PIN"},
			"g-nopin": {Email: "nopin@toko.id", Name: "Belum PIN"},
		},
	}, WithPasswordStore(store), WithPasswordHasher(hasher))

	// 1. Login Email (punya PIN) -> hasPin=true, pinVerified=false, sesi ditandai pin_pending.
	raw, _ := json.Marshal(map[string]string{"email": "pin@toko.id", "password": "rahasia-kasir-2026"})
	rec := httptest.NewRecorder()
	h.Login(rec, httptest.NewRequest(http.MethodPost, "/auth/login", bytes.NewReader(raw)))
	if rec.Code != http.StatusOK {
		t.Fatalf("login email gagal: %d %s", rec.Code, rec.Body.String())
	}
	var resp employeeResponse
	_ = json.Unmarshal(rec.Body.Bytes(), &resp)
	if !resp.HasPin || resp.PinVerified {
		t.Fatalf("user ber-PIN harus hasPin=true pinVerified=false, dapat: %+v", resp)
	}
	sessCookie := rec.Result().Cookies()[0]

	// 2. Reload (/auth/me) dengan cookie sesi yang sama -> tetap pinVerified=false (tidak bisa bypass!).
	meHandler := RequireSession(store, sessions, http.HandlerFunc(h.Me))
	meReq := httptest.NewRequest(http.MethodGet, "/auth/me", nil)
	meReq.AddCookie(sessCookie)
	meRec := httptest.NewRecorder()
	meHandler.ServeHTTP(meRec, meReq)
	if meRec.Code != http.StatusOK {
		t.Fatalf("/auth/me gagal: %d", meRec.Code)
	}
	var meResp employeeResponse
	_ = json.Unmarshal(meRec.Body.Bytes(), &meResp)
	if !meResp.HasPin || meResp.PinVerified {
		t.Fatalf("reload /auth/me harus tetap pinVerified=false, dapat: %+v", meResp)
	}

	// 3. Login Google (punya PIN) -> juga hasPin=true, pinVerified=false.
	recG := httptest.NewRecorder()
	h.Google(recG, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewBufferString(`{"credential":"g-pin"}`)))
	var gResp employeeResponse
	_ = json.Unmarshal(recG.Body.Bytes(), &gResp)
	if !gResp.HasPin || gResp.PinVerified {
		t.Fatalf("login Google user ber-PIN harus pinVerified=false, dapat: %+v", gResp)
	}

	// 4. Login Google (belum punya PIN) -> langsung pinVerified=true, hasPin=false.
	recNoPin := httptest.NewRecorder()
	h.Google(recNoPin, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewBufferString(`{"credential":"g-nopin"}`)))
	var noPinResp employeeResponse
	_ = json.Unmarshal(recNoPin.Body.Bytes(), &noPinResp)
	if noPinResp.HasPin || !noPinResp.PinVerified {
		t.Fatalf("user tanpa PIN harus hasPin=false pinVerified=true, dapat: %+v", noPinResp)
	}

	// 5. Interceptor menolak RPC lain saat IsPinPending(ctx)=true, tapi mengizinkan VerifyPin!
	interceptor := NewRBACInterceptor()
	ctxPending := WithSessionMeta(WithEmployee(context.Background(), db.Employee{
		ID: withPinID, StoreID: 1, Role: "cashier",
	}), "tok-hash", true)

	// Bypass ke SaleService/CreateSale -> PermissionDenied.
	wrappedSale := interceptor.WrapUnary(func(_ context.Context, _ connect.AnyRequest) (connect.AnyResponse, error) {
		return connect.NewResponse(&struct{}{}), nil
	})
	saleReq := &fakeAnyReq{proc: "/pos.v1.SaleService/CreateSale"}
	if _, err := wrappedSale(ctxPending, saleReq); connect.CodeOf(err) != connect.CodePermissionDenied {
		t.Fatalf("bypass RPC CreateSale saat pin_pending harus PermissionDenied, dapat: %v", err)
	}

	// VerifyPin diizinkan saat pin_pending.
	verifyReq := &fakeAnyReq{proc: "/pos.v1.EmployeeService/VerifyPin"}
	if _, err := wrappedSale(ctxPending, verifyReq); err != nil {
		t.Fatalf("VerifyPin harus diizinkan saat pin_pending, dapat: %v", err)
	}

	// HTTP upload diblokir 403 saat pin_pending.
	uploadGuard := RequirePinVerifiedHTTP(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))
	uRec := httptest.NewRecorder()
	uploadGuard.ServeHTTP(uRec, httptest.NewRequest(http.MethodPost, "/upload", nil).WithContext(ctxPending))
	if uRec.Code != http.StatusForbidden {
		t.Fatalf("upload saat pin_pending harus 403, dapat %d", uRec.Code)
	}
}

type fakeAnyReq struct {
	connect.AnyRequest
	proc string
}

func (f *fakeAnyReq) Spec() connect.Spec {
	return connect.Spec{Procedure: f.proc}
}
