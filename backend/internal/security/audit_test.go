package security_test

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/gen/pos/v1/posv1connect"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/discount"
	"github.com/syahridho/pos/internal/employee"
	"github.com/syahridho/pos/internal/paymentproof"
	"github.com/syahridho/pos/internal/product"
	"github.com/syahridho/pos/internal/report"
	"github.com/syahridho/pos/internal/sale"
	"github.com/syahridho/pos/internal/salesmonitor"
	"github.com/syahridho/pos/internal/shift"
	"github.com/syahridho/pos/internal/upload"
	"github.com/syahridho/pos/internal/workschedule"
)

type memSessionManager struct {
	mu   sync.RWMutex
	data map[string]uuid.UUID
}

func newMemSessionManager() *memSessionManager {
	return &memSessionManager{data: map[string]uuid.UUID{}}
}

func (m *memSessionManager) SaveSession(_ context.Context, tokenHash string, empID uuid.UUID, _ time.Duration) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.data[tokenHash] = empID
	return nil
}

func (m *memSessionManager) GetSessionEmployeeID(_ context.Context, tokenHash string) (uuid.UUID, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	id, ok := m.data[tokenHash]
	if !ok {
		return uuid.Nil, errors.New("not found")
	}
	return id, nil
}

func (m *memSessionManager) DeleteSession(_ context.Context, tokenHash string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	delete(m.data, tokenHash)
	return nil
}

func (m *memSessionManager) DeleteSessionsByEmployee(_ context.Context, empID uuid.UUID) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	for k, v := range m.data {
		if v == empID {
			delete(m.data, k)
		}
	}
	return nil
}

type memProofTokens struct {
	mu   sync.Mutex
	data map[string]struct {
		storeID int32
		proofID uuid.UUID
	}
}

func (m *memProofTokens) SaveToken(_ context.Context, token string, storeID int32, proofID uuid.UUID, _ time.Duration) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.data == nil {
		m.data = map[string]struct {
			storeID int32
			proofID uuid.UUID
		}{}
	}
	m.data[token] = struct {
		storeID int32
		proofID uuid.UUID
	}{storeID: storeID, proofID: proofID}
	return nil
}

func (m *memProofTokens) ResolveToken(_ context.Context, token string) (int32, uuid.UUID, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	p, ok := m.data[token]
	if !ok {
		return 0, uuid.Nil, errors.New("not found")
	}
	return p.storeID, p.proofID, nil
}

func openAuditDB(t *testing.T) *pgxpool.Pool {
	t.Helper()
	dsn := db.RequireTestDSN(t)
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Skipf("skip audit DB test: %v", err)
	}
	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		t.Skipf("skip audit DB test (ping): %v", err)
	}
	t.Cleanup(pool.Close)
	return pool
}

func cleanupStores(t *testing.T, pool *pgxpool.Pool, storeIDs *[]int32, mu *sync.Mutex) {
	t.Cleanup(func() {
		mu.Lock()
		ids := append([]int32(nil), (*storeIDs)...)
		mu.Unlock()
		if len(ids) == 0 {
			return
		}
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		tables := []string{
			"work_audit_logs", "shift_swap_requests", "leave_requests",
			"work_schedules", "work_holidays", "work_shift_templates", "work_schedule_settings",
			"payment_proofs", "payments", "sale_items", "stock_movements", "cash_movements",
			"sales", "shifts", "receipt_counters", "discount_categories", "discount_products",
			"discounts", "products", "product_categories", "audit_logs", "store_settings",
		}
		for _, id := range ids {
			_, _ = pool.Exec(ctx, "UPDATE stores SET owner_employee_id = NULL WHERE id = $1", id)
			for _, tbl := range tables {
				_, _ = pool.Exec(ctx, "DELETE FROM "+tbl+" WHERE store_id = $1", id)
			}
			_, _ = pool.Exec(ctx, "DELETE FROM employees WHERE store_id = $1", id)
			_, _ = pool.Exec(ctx, "DELETE FROM stores WHERE id = $1", id)
		}
	})
}

func makeAuthHeaderClient(baseURL, sessionCookie string) *http.Client {
	return &http.Client{
		Transport: &cookieTransport{base: http.DefaultTransport, cookie: sessionCookie},
	}
}

type cookieTransport struct {
	base         http.RoundTripper
	cookie       string
	extraHeaders map[string]string
}

func (c *cookieTransport) RoundTrip(req *http.Request) (*http.Response, error) {
	clone := req.Clone(req.Context())
	if c.cookie != "" {
		clone.AddCookie(&http.Cookie{Name: auth.CookieName, Value: c.cookie})
	}
	for k, v := range c.extraHeaders {
		clone.Header.Set(k, v)
	}
	return c.base.RoundTrip(clone)
}

func TestPhase5BSecurityCrossTenantRBACAndLifecycle(t *testing.T) {
	pool := openAuditDB(t)
	q := db.New(pool)
	ctx := context.Background()
	runTag := uuid.NewString()[:8]

	var createdStores []int32
	var storeMu sync.Mutex
	cleanupStores(t, pool, &createdStores, &storeMu)

	registrar := auth.NewPGStoreRegistrar(pool, q)
	ownerA, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
		StoreName: "Rahasia Toko Alpha " + runTag,
		OwnerName: "Owner Alpha",
		Email:     fmt.Sprintf("owner-a-%s@audit.test", runTag),
	})
	if err != nil {
		t.Fatalf("seed store A: %v", err)
	}
	ownerB, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
		StoreName: "Rahasia Toko Beta " + runTag,
		OwnerName: "Owner Beta",
		Email:     fmt.Sprintf("owner-b-%s@audit.test", runTag),
	})
	if err != nil {
		t.Fatalf("seed store B: %v", err)
	}
	storeMu.Lock()
	createdStores = append(createdStores, ownerA.StoreID, ownerB.StoreID)
	storeMu.Unlock()

	cashierA, err := q.CreateEmployee(ctx, db.CreateEmployeeParams{
		StoreID:  ownerA.StoreID,
		Name:     "Kasir Alpha",
		Email:    fmt.Sprintf("kasir-a-%s@audit.test", runTag),
		Role:     "cashier",
		Status:   "active",
		IsActive: true,
	})
	if err != nil {
		t.Fatalf("seed cashier A: %v", err)
	}
	cashierB, err := q.CreateEmployee(ctx, db.CreateEmployeeParams{
		StoreID:  ownerB.StoreID,
		Name:     "Kasir Beta",
		Email:    fmt.Sprintf("kasir-b-%s@audit.test", runTag),
		Role:     "cashier",
		Status:   "active",
		IsActive: true,
	})
	if err != nil {
		t.Fatalf("seed cashier B: %v", err)
	}

	// Siapkan server HTTP + ConnectRPC nyata dengan RequireSession + RBACInterceptor.
	sessions := newMemSessionManager()
	uploadDir := t.TempDir()
	proofDir := filepath.Join(uploadDir, "proofs")
	proofStorage, err := paymentproof.NewLocalProofStorage(proofDir)
	if err != nil {
		t.Fatalf("proof storage: %v", err)
	}
	proofTokens := &memProofTokens{}
	proofSvc := paymentproof.NewService(pool, q, proofStorage, proofTokens, nil, nil, paymentproof.Config{
		MaxBytes: 1 << 20,
		URLTTL:   5 * time.Minute,
	})

	authHandlers := auth.NewHandlers(auth.Config{SessionTTL: time.Hour}, q, sessions, nil)
	interceptors := connect.WithInterceptors(auth.NewRBACInterceptor())
	mux := http.NewServeMux()
	mux.Handle("GET /auth/me", auth.RequireSession(q, sessions, http.HandlerFunc(authHandlers.Me)))
	mux.Handle("/uploads/attachments/", auth.RequireSession(q, sessions, upload.NewAttachmentServeHandler(uploadDir, q)))
	mux.Handle("/proofs/", paymentproof.NewHTTPHandler(q, proofStorage, proofTokens))

	protected := http.NewServeMux()
	protected.Handle(posv1connect.NewProductServiceHandler(product.NewService(q), interceptors))
	protected.Handle(posv1connect.NewEmployeeServiceHandler(employee.NewService(q, sessions, nil), interceptors))
	protected.Handle(posv1connect.NewDiscountServiceHandler(discount.NewService(q, pool), interceptors))
	protected.Handle(posv1connect.NewSaleServiceHandler(sale.NewService(pool, q), interceptors))
	protected.Handle(posv1connect.NewReportServiceHandler(report.NewService(q), interceptors))
	protected.Handle(posv1connect.NewSalesMonitorServiceHandler(salesmonitor.NewService(q, nil), interceptors))
	protected.Handle(posv1connect.NewShiftServiceHandler(shift.NewService(pool, q), interceptors))
	protected.Handle(posv1connect.NewWorkScheduleServiceHandler(workschedule.NewService(pool, q), interceptors))
	protected.Handle(posv1connect.NewPaymentProofServiceHandler(proofSvc, interceptors))
	mux.Handle("/", auth.RequireSession(q, sessions, protected))

	srv := httptest.NewServer(mux)
	defer srv.Close()

	// Buat sesi resmi lewat Handlers.Google agar cookie + hash identik dengan produksi.
	verifier := &staticVerifier{profiles: map[string]auth.GoogleProfile{
		"cred-oa": {Email: ownerA.Email, Name: ownerA.Name},
		"cred-ca": {Email: cashierA.Email, Name: cashierA.Name},
		"cred-ob": {Email: ownerB.Email, Name: ownerB.Name},
		"cred-cb": {Email: cashierB.Email, Name: cashierB.Name},
	}}
	loginH := auth.NewHandlers(auth.Config{SessionTTL: time.Hour}, q, sessions, verifier)
	loginAs := func(cred string) string {
		req := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"`+cred+`"}`))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		loginH.Google(rec, req)
		if rec.Code != http.StatusOK {
			t.Fatalf("login %s gagal: %d %s", cred, rec.Code, rec.Body.String())
		}
		for _, c := range rec.Result().Cookies() {
			if c.Name == auth.CookieName {
				return c.Value
			}
		}
		t.Fatalf("cookie sesi tidak ditemukan untuk %s", cred)
		return ""
	}

	tokOA := loginAs("cred-oa")
	tokCA := loginAs("cred-ca")
	tokOB := loginAs("cred-ob")
	tokCB := loginAs("cred-cb")

	// Client RPC untuk masing-masing akun.
	prodOA := posv1connect.NewProductServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	prodCA := posv1connect.NewProductServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)
	prodOB := posv1connect.NewProductServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	discOA := posv1connect.NewDiscountServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	discCA := posv1connect.NewDiscountServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)
	discOB := posv1connect.NewDiscountServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	empOA := posv1connect.NewEmployeeServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	empCA := posv1connect.NewEmployeeServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)

	saleOA := posv1connect.NewSaleServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	saleCA := posv1connect.NewSaleServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)
	saleOB := posv1connect.NewSaleServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	repOA := posv1connect.NewReportServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	repCA := posv1connect.NewReportServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)

	monCA := posv1connect.NewSalesMonitorServiceClient(makeAuthHeaderClient(srv.URL, tokCA), srv.URL)

	shiftOA := posv1connect.NewShiftServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	shiftOB := posv1connect.NewShiftServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	workOA := posv1connect.NewWorkScheduleServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	workOB := posv1connect.NewWorkScheduleServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	proofOA := posv1connect.NewPaymentProofServiceClient(makeAuthHeaderClient(srv.URL, tokOA), srv.URL)
	proofOB := posv1connect.NewPaymentProofServiceClient(makeAuthHeaderClient(srv.URL, tokOB), srv.URL)

	// Seed data lengkap di Toko B.
	pB, err := prodOB.CreateProduct(ctx, connect.NewRequest(&posv1.CreateProductRequest{
		Name: "Produk Rahasia B", Price: 25000,
	}))
	if err != nil {
		t.Fatalf("create product B: %v", err)
	}
	dB, err := discOB.CreateDiscount(ctx, connect.NewRequest(&posv1.CreateDiscountRequest{
		Name: "Promo B", Type: posv1.DiscountType_PERCENT, Value: 10, Scope: posv1.DiscountScope_ALL, Trigger: posv1.DiscountTrigger_AUTO, IsActive: true,
	}))
	if err != nil {
		t.Fatalf("create discount B: %v", err)
	}
	shB, err := shiftOB.OpenShift(ctx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 100000}))
	if err != nil {
		t.Fatalf("open shift B: %v", err)
	}
	sB, err := saleOB.CreateSale(ctx, connect.NewRequest(&posv1.CreateSaleRequest{
		Id:            uuid.NewString(),
		Items:         []*posv1.SaleItemInput{{ProductId: pB.Msg.Product.Id, Qty: 1}},
		CashReceived:  30000,
		PaymentMethod: posv1.PaymentMethod_CASH,
	}))
	if err != nil {
		t.Fatalf("create sale B: %v", err)
	}
	// Aktifkan fitur jadwal kerja di Toko A & B agar uji lintas toko menyentuh query DB.
	if _, err := pool.Exec(ctx, "UPDATE work_schedule_settings SET schedule_enabled = true WHERE store_id IN ($1, $2)", ownerA.StoreID, ownerB.StoreID); err != nil {
		t.Fatalf("enable work schedule A/B: %v", err)
	}
	tplB, err := workOB.CreateWorkShiftTemplate(ctx, connect.NewRequest(&posv1.CreateWorkShiftTemplateRequest{
		Name: "Pagi B", StartTime: "08:00", EndTime: "16:00", Color: "green",
	}))
	if err != nil {
		t.Fatalf("create shift template B: %v", err)
	}
	// Seed bukti QRIS untuk Toko B.
	minPNG := []byte{
		0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d,
		0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
		0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xde, 0x00, 0x00, 0x00,
		0x0c, 0x49, 0x44, 0x41, 0x54, 0x08, 0xd7, 0x63, 0xf8, 0xcf, 0xc0, 0x00,
		0x00, 0x03, 0x01, 0x01, 0x00, 0x18, 0xdd, 0x8d, 0xb0, 0x00, 0x00, 0x00,
		0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82,
	}
	upProofB, err := proofOB.UploadPaymentProof(ctx, connect.NewRequest(&posv1.UploadPaymentProofRequest{
		ClientRef: uuid.NewString(),
		MimeType:  "image/png",
		Data:      minPNG,
	}))
	if err != nil {
		t.Fatalf("upload proof B: %v", err)
	}
	// Seed lampiran cuti milik Toko B.
	attFile := fmt.Sprintf("att-b-%s.jpg", runTag)
	attDir := filepath.Join(uploadDir, "attachments")
	if err := os.MkdirAll(attDir, 0o755); err != nil {
		t.Fatalf("mkdir attachments: %v", err)
	}
	if err := os.WriteFile(filepath.Join(attDir, attFile), []byte("rahasia-b"), 0o600); err != nil {
		t.Fatalf("write attachment: %v", err)
	}
	_, err = pool.Exec(ctx, `
		INSERT INTO leave_requests (store_id, employee_id, type, start_date, end_date, reason, attachment_url, status, created_by)
		VALUES ($1, $2, 'sakit', CURRENT_DATE, CURRENT_DATE, 'Sakit', $3, 'menunggu', $2)
	`, ownerB.StoreID, cashierB.ID, "/uploads/attachments/"+attFile)
	if err != nil {
		t.Fatalf("seed leave request B: %v", err)
	}

	// === 5B.5: Audit lintas toko (Owner A mencoba baca/ubah/hapus data Toko B) ===
	assertCrossTenantDenied := func(name string, err error) {
		t.Helper()
		if err == nil {
			t.Errorf("[LINTAS TOKO BOCOR] %s seharusnya gagal, tapi sukses", name)
			return
		}
		code := connect.CodeOf(err)
		if code != connect.CodeNotFound && code != connect.CodePermissionDenied && code != connect.CodeFailedPrecondition {
			t.Errorf("[LINTAS TOKO] %s mengembalikan kode tak terduga %v: %v", name, code, err)
		}
		if strings.Contains(err.Error(), "Toko Beta") {
			t.Errorf("[BOCOR NAMA TOKO] %s membocorkan nama toko B: %v", name, err)
		}
	}

	_, err = prodOA.UpdateProduct(ctx, connect.NewRequest(&posv1.UpdateProductRequest{Id: pB.Msg.Product.Id, Name: "Hacked", Price: 1}))
	assertCrossTenantDenied("UpdateProduct(B)", err)

	_, err = prodOA.ArchiveProduct(ctx, connect.NewRequest(&posv1.ArchiveProductRequest{Id: pB.Msg.Product.Id}))
	assertCrossTenantDenied("ArchiveProduct(B)", err)

	_, err = prodOA.AdjustStock(ctx, connect.NewRequest(&posv1.AdjustStockRequest{ProductId: pB.Msg.Product.Id, NewQuantity: 0, Note: "hack"}))
	assertCrossTenantDenied("AdjustStock(B)", err)

	_, err = discOA.UpdateDiscount(ctx, connect.NewRequest(&posv1.UpdateDiscountRequest{Id: dB.Msg.Discount.Id, Name: "Hack", Type: posv1.DiscountType_PERCENT, Value: 99, Scope: posv1.DiscountScope_ALL, Trigger: posv1.DiscountTrigger_AUTO}))
	assertCrossTenantDenied("UpdateDiscount(B)", err)

	_, err = discOA.DeleteDiscount(ctx, connect.NewRequest(&posv1.DeleteDiscountRequest{Id: dB.Msg.Discount.Id}))
	assertCrossTenantDenied("DeleteDiscount(B)", err)

	_, err = saleOA.GetReceipt(ctx, connect.NewRequest(&posv1.GetReceiptRequest{TransactionId: sB.Msg.Id}))
	assertCrossTenantDenied("GetReceipt(B)", err)

	_, err = saleOA.VoidSale(ctx, connect.NewRequest(&posv1.VoidSaleRequest{SaleId: sB.Msg.Id, ReasonCode: "salah_input"}))
	assertCrossTenantDenied("VoidSale(B)", err)

	_, err = empOA.RemoveEmployee(ctx, connect.NewRequest(&posv1.RemoveEmployeeRequest{Id: cashierB.ID.String()}))
	assertCrossTenantDenied("RemoveEmployee(B)", err)

	_, err = shiftOA.CloseShift(ctx, connect.NewRequest(&posv1.CloseShiftRequest{ShiftId: shB.Msg.Shift.Id, ClosingCash: 0}))
	assertCrossTenantDenied("CloseShift(B)", err)

	_, err = workOA.UpdateWorkShiftTemplate(ctx, connect.NewRequest(&posv1.UpdateWorkShiftTemplateRequest{Id: tplB.Msg.Template.Id, Name: "Hack", StartTime: "00:00", EndTime: "01:00", Color: "red"}))
	assertCrossTenantDenied("UpdateWorkShiftTemplate(B)", err)

	_, err = proofOA.DeletePaymentProof(ctx, connect.NewRequest(&posv1.DeletePaymentProofRequest{ProofId: upProofB.Msg.ProofId}))
	assertCrossTenantDenied("DeletePaymentProof(B)", err)

	// Laporan & seluruh RPC List Toko A tidak boleh memuat data Toko B.
	catsARes, err := prodOA.ListProductCategories(ctx, connect.NewRequest(&posv1.ListProductCategoriesRequest{}))
	if err != nil {
		t.Fatalf("ListProductCategories A: %v", err)
	}
	catsBRes, err := prodOB.ListProductCategories(ctx, connect.NewRequest(&posv1.ListProductCategoriesRequest{}))
	if err != nil {
		t.Fatalf("ListProductCategories B: %v", err)
	}
	bCatIDs := map[string]bool{}
	for _, c := range catsBRes.Msg.Categories {
		bCatIDs[c.Id] = true
	}
	for _, c := range catsARes.Msg.Categories {
		if bCatIDs[c.Id] {
			t.Fatalf("[LINTAS TOKO BOCOR] kategori Toko B (%s) muncul di ListProductCategories Toko A", c.Id)
		}
	}

	prodsARes, err := prodOA.ListProducts(ctx, connect.NewRequest(&posv1.ListProductsRequest{}))
	if err != nil {
		t.Fatalf("ListProducts A: %v", err)
	}
	for _, it := range prodsARes.Msg.Products {
		if it.Id == pB.Msg.Product.Id {
			t.Fatalf("[LINTAS TOKO BOCOR] produk Toko B muncul di ListProducts Toko A")
		}
	}

	discsARes, err := discOA.ListDiscounts(ctx, connect.NewRequest(&posv1.ListDiscountsRequest{}))
	if err != nil {
		t.Fatalf("ListDiscounts A: %v", err)
	}
	for _, it := range discsARes.Msg.Discounts {
		if it.Id == dB.Msg.Discount.Id {
			t.Fatalf("[LINTAS TOKO BOCOR] diskon Toko B muncul di ListDiscounts Toko A")
		}
	}

	empsARes, err := empOA.ListEmployees(ctx, connect.NewRequest(&posv1.ListEmployeesRequest{}))
	if err != nil {
		t.Fatalf("ListEmployees A: %v", err)
	}
	for _, it := range empsARes.Msg.Employees {
		if it.Id == ownerB.ID.String() || it.Id == cashierB.ID.String() {
			t.Fatalf("[LINTAS TOKO BOCOR] karyawan Toko B muncul di ListEmployees Toko A")
		}
	}

	repARes, err := repOA.ListSales(ctx, connect.NewRequest(&posv1.ListSalesRequest{}))
	if err != nil {
		t.Fatalf("ListSales A: %v", err)
	}
	for _, it := range repARes.Msg.Sales {
		if it.Id == sB.Msg.Id {
			t.Fatalf("[LINTAS TOKO BOCOR] transaksi Toko B muncul di ListSales Toko A")
		}
	}

	// === 5B.6: Kirim store_id palsu di header & query -> diabaikan ===
	spoofClient := &http.Client{
		Transport: &cookieTransport{
			base:         http.DefaultTransport,
			cookie:       tokOA,
			extraHeaders: map[string]string{"X-Store-Id": fmt.Sprintf("%d", ownerB.StoreID)},
		},
	}
	reqSpoof, _ := http.NewRequest(http.MethodGet, fmt.Sprintf("%s/auth/me?store_id=%d", srv.URL, ownerB.StoreID), nil)
	respSpoof, err := spoofClient.Do(reqSpoof)
	if err != nil {
		t.Fatalf("spoof /auth/me: %v", err)
	}
	defer respSpoof.Body.Close()
	var meBody struct {
		StoreID int32 `json:"storeId"`
	}
	_ = json.NewDecoder(respSpoof.Body).Decode(&meBody)
	if meBody.StoreID != ownerA.StoreID {
		t.Fatalf("store_id palsu di header/query mempengaruhi respons: dapat %d, harus %d", meBody.StoreID, ownerA.StoreID)
	}

	// === 5B.7: URL lampiran cuti & bukti QRIS Toko B ditolak untuk akun A dan tanpa login ===
	unauthAtt, _ := http.Get(srv.URL + "/uploads/attachments/" + attFile)
	if unauthAtt.StatusCode != http.StatusUnauthorized {
		t.Fatalf("lampiran tanpa login harus 401, dapat %d", unauthAtt.StatusCode)
	}
	_ = unauthAtt.Body.Close()

	reqAttA, _ := http.NewRequest(http.MethodGet, srv.URL+"/uploads/attachments/"+attFile, nil)
	respAttA, err := makeAuthHeaderClient(srv.URL, tokOA).Do(reqAttA)
	if err != nil {
		t.Fatalf("req attachment A: %v", err)
	}
	if respAttA.StatusCode != http.StatusNotFound && respAttA.StatusCode != http.StatusForbidden {
		t.Fatalf("lampiran Toko B diakses Toko A harus 404/403, dapat %d", respAttA.StatusCode)
	}
	_ = respAttA.Body.Close()

	unauthProof, _ := http.Get(srv.URL + "/proofs/token-palsu")
	if unauthProof.StatusCode != http.StatusUnauthorized && unauthProof.StatusCode != http.StatusNotFound && unauthProof.StatusCode != http.StatusForbidden {
		t.Fatalf("bukti QRIS token palsu harus ditolak, dapat %d", unauthProof.StatusCode)
	}
	_ = unauthProof.Body.Close()

	// === 5B.9: RBAC — Kasir memanggil RPC khusus Owner langsung -> PermissionDenied ===
	assertPermDenied := func(name string, err error) {
		t.Helper()
		if connect.CodeOf(err) != connect.CodePermissionDenied {
			t.Errorf("[RBAC GAGAL] kasir memanggil %s harus PermissionDenied, dapat %v", name, err)
		}
	}
	_, err = empCA.ListEmployees(ctx, connect.NewRequest(&posv1.ListEmployeesRequest{}))
	assertPermDenied("ListEmployees", err)
	_, err = empCA.CreateEmployee(ctx, connect.NewRequest(&posv1.CreateEmployeeRequest{Email: "x@y.com", Role: "cashier"}))
	assertPermDenied("CreateEmployee", err)
	_, err = prodCA.CreateProduct(ctx, connect.NewRequest(&posv1.CreateProductRequest{Name: "X", Price: 1000}))
	assertPermDenied("CreateProduct", err)
	_, err = discCA.ListDiscounts(ctx, connect.NewRequest(&posv1.ListDiscountsRequest{}))
	assertPermDenied("ListDiscounts", err)
	_, err = saleCA.UpdateStoreReceiptSettings(ctx, connect.NewRequest(&posv1.UpdateStoreReceiptSettingsRequest{}))
	assertPermDenied("UpdateStoreReceiptSettings", err)
	_, err = repCA.GetSalesReport(ctx, connect.NewRequest(&posv1.GetSalesReportRequest{}))
	assertPermDenied("GetSalesReport", err)
	_, err = monCA.GetTodaySummary(ctx, connect.NewRequest(&posv1.GetTodaySummaryRequest{}))
	assertPermDenied("GetTodaySummary", err)

	// === 5B.11: Pesan error undangan konflik lintas toko tidak membocorkan nama toko B ===
	_, err = empOA.CreateEmployee(ctx, connect.NewRequest(&posv1.CreateEmployeeRequest{
		Email: ownerB.Email,
		Name:  "Coba Undang",
		Role:  "cashier",
	}))
	if err == nil {
		t.Fatalf("undang email pemilik Toko B seharusnya gagal")
	}
	if strings.Contains(err.Error(), "Toko Beta") {
		t.Fatalf("pesan error konflik undangan membocorkan nama toko B: %v", err)
	}

	// === 5B.10: Karyawan dinonaktifkan & Toko ditangguhkan langsung membatalkan sesi aktif ===
	_, err = pool.Exec(ctx, "UPDATE employees SET is_active = false, status = 'inactive' WHERE id = $1", cashierB.ID)
	if err != nil {
		t.Fatalf("nonaktifkan cashierB: %v", err)
	}
	reqCB, _ := http.NewRequest(http.MethodGet, srv.URL+"/auth/me", nil)
	respCB, _ := makeAuthHeaderClient(srv.URL, tokCB).Do(reqCB)
	if respCB.StatusCode != http.StatusUnauthorized {
		t.Fatalf("sesi aktif kasir nonaktif harus langsung 401, dapat %d", respCB.StatusCode)
	}
	_ = respCB.Body.Close()

	_, err = pool.Exec(ctx, "UPDATE stores SET status = 'suspended' WHERE id = $1", ownerA.StoreID)
	if err != nil {
		t.Fatalf("suspend storeA: %v", err)
	}
	reqOA, _ := http.NewRequest(http.MethodGet, srv.URL+"/auth/me", nil)
	respOA, _ := makeAuthHeaderClient(srv.URL, tokOA).Do(reqOA)
	if respOA.StatusCode != http.StatusUnauthorized {
		t.Fatalf("sesi aktif toko suspended harus langsung 401, dapat %d", respOA.StatusCode)
	}
	_ = respOA.Body.Close()
}

type staticVerifier struct {
	profiles map[string]auth.GoogleProfile
}

func (v *staticVerifier) Verify(_ context.Context, cred string) (auth.GoogleProfile, error) {
	p, ok := v.profiles[cred]
	if !ok {
		return auth.GoogleProfile{}, errors.New("token tidak valid")
	}
	return p, nil
}

func TestPhase5CRaceAndLightweightLoad(t *testing.T) {
	pool := openAuditDB(t)
	q := db.New(pool)
	ctx := context.Background()
	runTag := uuid.NewString()[:8]

	var createdStores []int32
	var storeMu sync.Mutex
	cleanupStores(t, pool, &createdStores, &storeMu)

	registrar := auth.NewPGStoreRegistrar(pool, q)

	// === 5C.13a: 20 pendaftaran bersamaan (10 email berbeda + 10 email sama) ===
	var wg sync.WaitGroup
	var okCount, conflictCount, otherErr int64
	sharedEmail := fmt.Sprintf("race-same-%s@audit.test", runTag)

	for i := 0; i < 20; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			email := sharedEmail
			if idx < 10 {
				email = fmt.Sprintf("race-uniq-%s-%d@audit.test", runTag, idx)
			}
			emp, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
				StoreName: fmt.Sprintf("Toko Race %s-%d", runTag, idx),
				OwnerName: fmt.Sprintf("Pemilik %d", idx),
				Email:     email,
			})
			if err == nil {
				atomic.AddInt64(&okCount, 1)
				storeMu.Lock()
				createdStores = append(createdStores, emp.StoreID)
				storeMu.Unlock()
			} else if errors.Is(err, auth.ErrEmailAlreadyRegistered) {
				atomic.AddInt64(&conflictCount, 1)
			} else {
				atomic.AddInt64(&otherErr, 1)
				t.Errorf("race register unexpected err: %v", err)
			}
		}(i)
	}
	wg.Wait()

	if okCount != 11 || conflictCount != 9 || otherErr != 0 {
		t.Fatalf("race 20 pendaftaran salah: ok=%d (harap 11), conflict=%d (harap 9), otherErr=%d", okCount, conflictCount, otherErr)
	}

	// === 5C.13b: 2 kasir di 1 toko transaksi bersamaan + retry UUID sama ===
	owner, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
		StoreName: "Toko Kasir Race " + runTag,
		OwnerName: "Owner Race",
		Email:     fmt.Sprintf("race-owner-%s@audit.test", runTag),
	})
	if err != nil {
		t.Fatalf("seed race store: %v", err)
	}
	storeMu.Lock()
	createdStores = append(createdStores, owner.StoreID)
	storeMu.Unlock()

	c1, _ := q.CreateEmployee(ctx, db.CreateEmployeeParams{
		StoreID: owner.StoreID, Name: "Kasir 1", Email: fmt.Sprintf("c1-%s@audit.test", runTag),
		Role: "cashier", Status: "active", IsActive: true,
	})
	c2, _ := q.CreateEmployee(ctx, db.CreateEmployeeParams{
		StoreID: owner.StoreID, Name: "Kasir 2", Email: fmt.Sprintf("c2-%s@audit.test", runTag),
		Role: "cashier", Status: "active", IsActive: true,
	})

	prodSvc := product.NewService(q)
	shiftSvc := shift.NewService(pool, q)
	saleSvc := sale.NewService(pool, q)

	ctxOwner := auth.WithEmployee(ctx, owner)
	ctxC1 := auth.WithEmployee(ctx, c1)
	ctxC2 := auth.WithEmployee(ctx, c2)

	pRes, err := prodSvc.CreateProduct(ctxOwner, connect.NewRequest(&posv1.CreateProductRequest{Name: "Kopi", Price: 10000}))
	if err != nil {
		t.Fatalf("create product: %v", err)
	}
	if _, err := shiftSvc.OpenShift(ctxC1, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 50000})); err != nil {
		t.Fatalf("open shift c1: %v", err)
	}
	if _, err := shiftSvc.OpenShift(ctxC2, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 50000})); err != nil {
		t.Fatalf("open shift c2: %v", err)
	}

	var saleWg sync.WaitGroup
	receipts := make([]string, 20)
	for i := 0; i < 20; i++ {
		saleWg.Add(1)
		go func(idx int) {
			defer saleWg.Done()
			cctx := ctxC1
			if idx%2 == 1 {
				cctx = ctxC2
			}
			res, err := saleSvc.CreateSale(cctx, connect.NewRequest(&posv1.CreateSaleRequest{
				Id:            uuid.NewString(),
				Items:         []*posv1.SaleItemInput{{ProductId: pRes.Msg.Product.Id, Qty: 1}},
				CashReceived:  10000,
				PaymentMethod: posv1.PaymentMethod_CASH,
			}))
			if err != nil {
				t.Errorf("concurrent sale %d failed: %v", idx, err)
				return
			}
			receipts[idx] = res.Msg.ReceiptNo
		}(i)
	}
	saleWg.Wait()

	seenRec := map[string]bool{}
	for _, r := range receipts {
		if r == "" || seenRec[r] {
			t.Fatalf("nomor struk kosong atau kembar: %q (%v)", r, receipts)
		}
		seenRec[r] = true
	}

	// Retry UUID yang sama (idempotensi).
	retryID := uuid.NewString()
	r1, err := saleSvc.CreateSale(ctxC1, connect.NewRequest(&posv1.CreateSaleRequest{
		Id: retryID, Items: []*posv1.SaleItemInput{{ProductId: pRes.Msg.Product.Id, Qty: 1}},
		CashReceived: 10000, PaymentMethod: posv1.PaymentMethod_CASH,
	}))
	if err != nil {
		t.Fatalf("first sale: %v", err)
	}
	r2, err := saleSvc.CreateSale(ctxC1, connect.NewRequest(&posv1.CreateSaleRequest{
		Id: retryID, Items: []*posv1.SaleItemInput{{ProductId: pRes.Msg.Product.Id, Qty: 1}},
		CashReceived: 10000, PaymentMethod: posv1.PaymentMethod_CASH,
	}))
	if err != nil || !r2.Msg.Duplicate || r2.Msg.ReceiptNo != r1.Msg.ReceiptNo {
		t.Fatalf("retry idempotensi gagal: r1=%+v r2=%+v err=%v", r1, r2, err)
	}

	// === 5C.14: Uji beban ringan (50 worker bersamaan, 5 toko) ===
	type storeActor struct {
		ctx       context.Context
		productID string
	}
	actors := make([]storeActor, 5)
	for s := 0; s < 5; s++ {
		o, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
			StoreName: fmt.Sprintf("Toko Beban %s-%d", runTag, s),
			OwnerName: fmt.Sprintf("Owner Beban %d", s),
			Email:     fmt.Sprintf("load-%s-%d@audit.test", runTag, s),
		})
		if err != nil {
			t.Fatalf("seed load store %d: %v", s, err)
		}
		storeMu.Lock()
		createdStores = append(createdStores, o.StoreID)
		storeMu.Unlock()
		octx := auth.WithEmployee(ctx, o)
		pr, err := prodSvc.CreateProduct(octx, connect.NewRequest(&posv1.CreateProductRequest{Name: "Item Beban", Price: 12000}))
		if err != nil {
			t.Fatalf("load product %d: %v", s, err)
		}
		if _, err := shiftSvc.OpenShift(octx, connect.NewRequest(&posv1.OpenShiftRequest{OpeningCash: 100000})); err != nil {
			t.Fatalf("load shift %d: %v", s, err)
		}
		actors[s] = storeActor{ctx: octx, productID: pr.Msg.Product.Id}
	}

	var loadWg sync.WaitGroup
	latencies := make([]time.Duration, 100) // 50 ListProducts + 50 CreateSale
	var loadErrs int64
	for w := 0; w < 50; w++ {
		loadWg.Add(1)
		go func(worker int) {
			defer loadWg.Done()
			act := actors[worker%5]
			t0 := time.Now()
			if _, err := prodSvc.ListProducts(act.ctx, connect.NewRequest(&posv1.ListProductsRequest{})); err != nil {
				atomic.AddInt64(&loadErrs, 1)
			}
			latencies[worker*2] = time.Since(t0)

			t1 := time.Now()
			if _, err := saleSvc.CreateSale(act.ctx, connect.NewRequest(&posv1.CreateSaleRequest{
				Id:            uuid.NewString(),
				Items:         []*posv1.SaleItemInput{{ProductId: act.productID, Qty: 1}},
				CashReceived:  15000,
				PaymentMethod: posv1.PaymentMethod_CASH,
			})); err != nil {
				atomic.AddInt64(&loadErrs, 1)
			}
			latencies[worker*2+1] = time.Since(t1)
		}(w)
	}
	loadWg.Wait()

	sort.Slice(latencies, func(i, j int) bool { return latencies[i] < latencies[j] })
	p50 := latencies[len(latencies)*50/100]
	p95 := latencies[len(latencies)*95/100]
	p99 := latencies[len(latencies)*99/100]
	t.Logf("LOAD_RESULT workers=50 stores=5 ops=100 errors=%d p50=%s p95=%s p99=%s", loadErrs, p50, p95, p99)
	if loadErrs > 0 {
		t.Fatalf("uji beban menghasilkan %d error", loadErrs)
	}

	// Cek EXPLAIN pada query paling sering dipanggil.
	queries := []struct {
		name string
		sql  string
		args []any
	}{
		{"ListActiveProducts", "EXPLAIN (FORMAT TEXT) SELECT * FROM products WHERE store_id = $1 AND is_active = true AND archived_at IS NULL ORDER BY name", []any{owner.StoreID}},
		{"ListSalesHistory", "EXPLAIN (FORMAT TEXT) SELECT id, receipt_no, total FROM sales WHERE store_id = $1 ORDER BY created_at DESC LIMIT 50", []any{owner.StoreID}},
		{"GetOpenShift", "EXPLAIN (FORMAT TEXT) SELECT * FROM shifts WHERE store_id = $1 AND cashier_id = $2 AND status = 'open' LIMIT 1", []any{owner.StoreID, c1.ID}},
	}
	for _, qc := range queries {
		rows, err := pool.Query(ctx, qc.sql, qc.args...)
		if err != nil {
			t.Fatalf("EXPLAIN %s: %v", qc.name, err)
		}
		var plan bytes.Buffer
		for rows.Next() {
			var line string
			_ = rows.Scan(&line)
			plan.WriteString(line)
			plan.WriteByte('\n')
		}
		rows.Close()
		t.Logf("EXPLAIN %s:\n%s", qc.name, plan.String())
	}
}
