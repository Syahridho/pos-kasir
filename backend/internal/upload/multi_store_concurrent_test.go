package upload_test

import (
	"bytes"
	"context"
	"image"
	"image/png"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"sync"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/employee"
	"github.com/syahridho/pos/internal/paymentproof"
	"github.com/syahridho/pos/internal/report"
	"github.com/syahridho/pos/internal/salesmonitor"
	"github.com/syahridho/pos/internal/upload"
)

// TestTwoStoresConcurrentIsolationEndToEnd memverifikasi dua toko (Toko A dan Toko B)
// berjalan bersamaan melintasi karyawan, laporan, stream, bukti QRIS, dan file lampiran,
// termasuk percobaan menebak URL file milik toko lain.
func TestTwoStoresConcurrentIsolationEndToEnd(t *testing.T) {
	const storeA int32 = 101
	const storeB int32 = 202

	ownerA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Owner A", Email: "owner.a@example.com", Role: "owner", Status: "active", IsActive: true}
	kasirA := db.Employee{ID: uuid.New(), StoreID: storeA, Name: "Kasir A", Email: "kasir.a@example.com", Role: "cashier", Status: "active", IsActive: true}
	ownerB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Owner B", Email: "owner.b@example.com", Role: "owner", Status: "active", IsActive: true}
	kasirB := db.Employee{ID: uuid.New(), StoreID: storeB, Name: "Kasir B", Email: "kasir.b@example.com", Role: "cashier", Status: "active", IsActive: true}

	ctxOwnerA := auth.WithEmployee(context.Background(), ownerA)
	ctxOwnerB := auth.WithEmployee(context.Background(), ownerB)

	// 1. Setup file upload & lampiran cuti untuk kedua toko.
	dir := t.TempDir()
	var pngBuf bytes.Buffer
	_ = png.Encode(&pngBuf, image.NewRGBA(image.Rect(0, 0, 2, 2)))
	pngBytes := pngBuf.Bytes()

	attachURLB := "/uploads/attachments/202/" + uuid.NewString() + ".png"
	if err := os.MkdirAll(filepath.Join(dir, "attachments", "202"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, filepath.FromSlash(attachURLB[len("/uploads/"):])), pngBytes, 0o644); err != nil {
		t.Fatal(err)
	}

	attStore := &concurrentAttachmentStore{
		rows: []db.GetLeaveRequestByAttachmentURLRow{
			{ID: uuid.New(), StoreID: storeB, EmployeeID: kasirB.ID, AttachmentUrl: attachURLB},
		},
	}
	attachHandler := upload.NewAttachmentServeHandler(dir, attStore)
	pubHandler := upload.NewPublicProductImageHandler(dir)

	// 2. Setup bukti QRIS untuk Toko B.
	proofDir := t.TempDir()
	proofSt, err := paymentproof.NewLocalProofStorage(proofDir)
	if err != nil {
		t.Fatal(err)
	}
	proofIDB := uuid.New()
	proofPathB := "202/2026/12/" + proofIDB.String() + ".png"
	if err := proofSt.Put(context.Background(), proofPathB, pngBytes); err != nil {
		t.Fatal(err)
	}
	proofTokens := &concurrentTokenStore{m: map[string]struct {
		storeID int32
		proofID uuid.UUID
	}{
		"token-b":         {storeID: storeB, proofID: proofIDB},
		"token-a-guess-b": {storeID: storeA, proofID: proofIDB},
	}}
	proofHandler := paymentproof.NewHTTPHandler(&concurrentProofGetter{
		m: map[uuid.UUID]db.PaymentProof{
			proofIDB: {ID: proofIDB, StoreID: storeB, StoragePath: proofPathB, MimeType: "image/png"},
		},
	}, proofSt, proofTokens)

	// 3. Setup karyawan & laporan untuk Toko A dan Toko B.
	empSvc := employee.NewService(&concurrentEmpStore{
		emps: []db.Employee{ownerA, kasirA, ownerB, kasirB},
	}, nil, nil)

	now := time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)
	repSvc := report.NewService(&concurrentRepStore{
		totals: map[int32]int64{storeA: 120_000, storeB: 880_000},
		now:    now,
	})

	// 4. Setup broker stream per toko (simulasi Redis channel pos:sales:live:{store_id}).
	broker := &concurrentBroker{subs: map[int32][]chan *posv1.SaleEvent{}}
	monCtxA, cancelA := context.WithCancel(context.Background())
	defer cancelA()
	monCtxB, cancelB := context.WithCancel(context.Background())
	defer cancelB()
	chA, cleanA, _ := broker.SubscribeSales(monCtxA, storeA)
	defer cleanA()
	chB, cleanB, _ := broker.SubscribeSales(monCtxB, storeB)
	defer cleanB()

	// Jalankan aktivitas Toko A dan Toko B secara bersamaan (concurrent).
	var wg sync.WaitGroup
	errCh := make(chan error, 16)

	for i := 0; i < 4; i++ {
		wg.Add(2)
		go func() {
			defer wg.Done()
			// Toko A: cek daftar karyawan tidak bocor Toko B.
			res, err := empSvc.ListEmployees(ctxOwnerA, connect.NewRequest(&posv1.ListEmployeesRequest{}))
			if err != nil {
				errCh <- err
				return
			}
			for _, e := range res.Msg.Employees {
				if e.Id == ownerB.ID.String() || e.Id == kasirB.ID.String() {
					t.Errorf("karyawan Toko B bocor ke Toko A")
				}
			}
			// Toko A: cek laporan hanya Rp120.000.
			rep, err := repSvc.GetSalesReport(ctxOwnerA, connect.NewRequest(&posv1.GetSalesReportRequest{From: "2026-12-15", To: "2026-12-15"}))
			if err != nil || rep.Msg.Summary.NetRevenue != 120_000 {
				t.Errorf("laporan Toko A salah: res=%+v err=%v", rep, err)
			}
			// Toko A mencoba menebak URL lampiran cuti Toko B (baik via publik maupun route terproteksi) -> 404.
			recPub := httptest.NewRecorder()
			pubHandler.ServeHTTP(recPub, httptest.NewRequest(http.MethodGet, attachURLB, nil))
			if recPub.Code != http.StatusNotFound {
				t.Errorf("lampiran Toko B bocor lewat handler publik: %d", recPub.Code)
			}
			recProt := httptest.NewRecorder()
			reqProt := httptest.NewRequest(http.MethodGet, attachURLB, nil).WithContext(ctxOwnerA)
			attachHandler.ServeHTTP(recProt, reqProt)
			if recProt.Code != http.StatusNotFound {
				t.Errorf("Owner A bisa baca lampiran Toko B: %d", recProt.Code)
			}
			// Toko A mencoba menebak bukti QRIS Toko B -> 404.
			recProof := httptest.NewRecorder()
			proofHandler.ServeHTTP(recProof, httptest.NewRequest(http.MethodGet, "/proofs/token-a-guess-b", nil))
			if recProof.Code != http.StatusNotFound {
				t.Errorf("bukti QRIS Toko B bocor ke Toko A: %d", recProof.Code)
			}
			// Publish event transaksi Toko A.
			_ = broker.PublishSale(context.Background(), storeA, &posv1.SaleEvent{Id: uuid.NewString(), ReceiptNo: "A-SALE"})
		}()

		go func() {
			defer wg.Done()
			// Toko B: cek laporan hanya Rp880.000.
			rep, err := repSvc.GetSalesReport(ctxOwnerB, connect.NewRequest(&posv1.GetSalesReportRequest{From: "2026-12-15", To: "2026-12-15"}))
			if err != nil || rep.Msg.Summary.NetRevenue != 880_000 {
				t.Errorf("laporan Toko B salah: res=%+v err=%v", rep, err)
			}
			// Owner B bisa mengakses lampiran cuti & bukti QRIS miliknya sendiri -> 200.
			recProt := httptest.NewRecorder()
			reqProt := httptest.NewRequest(http.MethodGet, attachURLB, nil).WithContext(ctxOwnerB)
			attachHandler.ServeHTTP(recProt, reqProt)
			if recProt.Code != http.StatusOK {
				t.Errorf("Owner B gagal baca lampiran miliknya: %d", recProt.Code)
			}
			recProof := httptest.NewRecorder()
			proofHandler.ServeHTTP(recProof, httptest.NewRequest(http.MethodGet, "/proofs/token-b", nil))
			if recProof.Code != http.StatusOK {
				t.Errorf("Owner B gagal baca bukti QRIS miliknya: %d", recProof.Code)
			}
			// Publish event transaksi Toko B.
			_ = broker.PublishSale(context.Background(), storeB, &posv1.SaleEvent{Id: uuid.NewString(), ReceiptNo: "B-SALE"})
		}()
	}

	wg.Wait()
	close(errCh)
	for err := range errCh {
		t.Fatal(err)
	}

	// Pastikan stream A hanya menerima A-SALE dan stream B hanya menerima B-SALE.
	for i := 0; i < 4; i++ {
		if ev := <-chA; ev.ReceiptNo != "A-SALE" {
			t.Fatalf("stream Toko A menerima event asing: %+v", ev)
		}
		if ev := <-chB; ev.ReceiptNo != "B-SALE" {
			t.Fatalf("stream Toko B menerima event asing: %+v", ev)
		}
	}
}

type concurrentAttachmentStore struct {
	rows []db.GetLeaveRequestByAttachmentURLRow
}

func (s *concurrentAttachmentStore) GetLeaveRequestByAttachmentURL(_ context.Context, arg db.GetLeaveRequestByAttachmentURLParams) (db.GetLeaveRequestByAttachmentURLRow, error) {
	for _, r := range s.rows {
		if r.StoreID == arg.StoreID && r.AttachmentUrl == arg.AttachmentUrl {
			return r, nil
		}
	}
	return db.GetLeaveRequestByAttachmentURLRow{}, pgx.ErrNoRows
}

type concurrentTokenStore struct {
	m map[string]struct {
		storeID int32
		proofID uuid.UUID
	}
}

func (s *concurrentTokenStore) SaveToken(_ context.Context, _ string, _ int32, _ uuid.UUID, _ time.Duration) error {
	return nil
}
func (s *concurrentTokenStore) ResolveToken(_ context.Context, token string) (int32, uuid.UUID, error) {
	v, ok := s.m[token]
	if !ok {
		return 0, uuid.Nil, pgx.ErrNoRows
	}
	return v.storeID, v.proofID, nil
}

type concurrentProofGetter struct {
	m map[uuid.UUID]db.PaymentProof
}

func (g *concurrentProofGetter) GetPaymentProofByID(_ context.Context, arg db.GetPaymentProofByIDParams) (db.PaymentProof, error) {
	p, ok := g.m[arg.ID]
	if !ok || p.StoreID != arg.StoreID {
		return db.PaymentProof{}, pgx.ErrNoRows
	}
	return p, nil
}

type concurrentEmpStore struct {
	emps []db.Employee
}

func (s *concurrentEmpStore) GetEmployeeByIDInStore(_ context.Context, _ db.GetEmployeeByIDInStoreParams) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}
func (s *concurrentEmpStore) GetEmployeeByEmail(_ context.Context, _ string) (db.Employee, error) {
	return db.Employee{}, pgx.ErrNoRows
}
func (s *concurrentEmpStore) ListEmployees(_ context.Context, storeID int32) ([]db.Employee, error) {
	var out []db.Employee
	for _, e := range s.emps {
		if e.StoreID == storeID {
			out = append(out, e)
		}
	}
	return out, nil
}
func (s *concurrentEmpStore) CreateEmployee(_ context.Context, _ db.CreateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}
func (s *concurrentEmpStore) UpdateEmployee(_ context.Context, _ db.UpdateEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}
func (s *concurrentEmpStore) RemoveEmployee(_ context.Context, _ db.RemoveEmployeeParams) (db.Employee, error) {
	return db.Employee{}, nil
}

type concurrentRepStore struct {
	totals map[int32]int64
	now    time.Time
}

func (s *concurrentRepStore) ListSalesCursor(_ context.Context, _ db.ListSalesCursorParams) ([]db.ListSalesCursorRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReceiptSale(_ context.Context, _ db.GetReceiptSaleParams) (db.GetReceiptSaleRow, error) {
	return db.GetReceiptSaleRow{}, pgx.ErrNoRows
}
func (s *concurrentRepStore) ListSaleItemsBySaleIDs(_ context.Context, _ db.ListSaleItemsBySaleIDsParams) ([]db.ListSaleItemsBySaleIDsRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetStoreReceiptSettings(_ context.Context, _ int32) (db.GetStoreReceiptSettingsRow, error) {
	return db.GetStoreReceiptSettingsRow{StoreName: "Toko"}, nil
}
func (s *concurrentRepStore) GetReportSummary(_ context.Context, arg db.GetReportSummaryParams) (db.GetReportSummaryRow, error) {
	rev := s.totals[arg.StoreID]
	return db.GetReportSummaryRow{GrossSubtotal: rev, NetRevenue: rev, PaidCount: 1}, nil
}
func (s *concurrentRepStore) GetReportTrendByDay(_ context.Context, _ db.GetReportTrendByDayParams) ([]db.GetReportTrendByDayRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReportTrendByHour(_ context.Context, _ db.GetReportTrendByHourParams) ([]db.GetReportTrendByHourRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReportByPaymentMethod(_ context.Context, _ db.GetReportByPaymentMethodParams) ([]db.GetReportByPaymentMethodRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReportByCashier(_ context.Context, _ db.GetReportByCashierParams) ([]db.GetReportByCashierRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReportTopProducts(_ context.Context, _ db.GetReportTopProductsParams) ([]db.GetReportTopProductsRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) GetReportByCategory(_ context.Context, _ db.GetReportByCategoryParams) ([]db.GetReportByCategoryRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) ExportSalesRows(_ context.Context, _ db.ExportSalesRowsParams) ([]db.ExportSalesRowsRow, error) {
	return nil, nil
}
func (s *concurrentRepStore) ExportSaleItemRows(_ context.Context, _ db.ExportSaleItemRowsParams) ([]db.ExportSaleItemRowsRow, error) {
	return nil, nil
}

type concurrentBroker struct {
	mu   sync.Mutex
	subs map[int32][]chan *posv1.SaleEvent
}

var _ salesmonitor.Broker = (*concurrentBroker)(nil)

func (b *concurrentBroker) PublishSale(_ context.Context, storeID int32, ev *posv1.SaleEvent) error {
	b.mu.Lock()
	defer b.mu.Unlock()
	for _, ch := range b.subs[storeID] {
		ch <- ev
	}
	return nil
}
func (b *concurrentBroker) SubscribeSales(_ context.Context, storeID int32) (<-chan *posv1.SaleEvent, func(), error) {
	ch := make(chan *posv1.SaleEvent, 16)
	b.mu.Lock()
	b.subs[storeID] = append(b.subs[storeID], ch)
	b.mu.Unlock()
	return ch, func() {}, nil
}
func (b *concurrentBroker) GetSummaryCache(_ context.Context, _ int32, _ string) (*posv1.GetTodaySummaryResponse, bool) {
	return nil, false
}
func (b *concurrentBroker) SetSummaryCache(_ context.Context, _ int32, _ string, _ *posv1.GetTodaySummaryResponse) {
}

var _ = pgtype.UUID{}
