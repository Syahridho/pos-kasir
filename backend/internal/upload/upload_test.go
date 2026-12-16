package upload

import (
	"bytes"
	"context"
	"encoding/json"
	"image"
	"image/png"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

func makeValidPNG(t *testing.T) []byte {
	t.Helper()
	var buf bytes.Buffer
	img := image.NewRGBA(image.Rect(0, 0, 2, 2))
	if err := png.Encode(&buf, img); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

func makeMultipartImageRequest(t *testing.T, url, filename string, data []byte) *http.Request {
	t.Helper()
	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	part, err := mw.CreateFormFile("image", filename)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := part.Write(data); err != nil {
		t.Fatal(err)
	}
	_ = mw.Close()
	req := httptest.NewRequest(http.MethodPost, url, &body)
	req.Header.Set("Content-Type", mw.FormDataContentType())
	return req
}

type fakeAttachmentStore struct {
	rows map[string]db.GetLeaveRequestByAttachmentURLRow // key: "storeID|url"
}

func (f *fakeAttachmentStore) GetLeaveRequestByAttachmentURL(_ context.Context, arg db.GetLeaveRequestByAttachmentURLParams) (db.GetLeaveRequestByAttachmentURLRow, error) {
	for _, r := range f.rows {
		if r.StoreID == arg.StoreID && r.AttachmentUrl == arg.AttachmentUrl {
			return r, nil
		}
	}
	return db.GetLeaveRequestByAttachmentURLRow{}, pgx.ErrNoRows
}

func TestProductImageUploadAndPublicHandler(t *testing.T) {
	dir := t.TempDir()
	ownerA := db.Employee{ID: uuid.New(), StoreID: 10, Role: "owner", IsActive: true}
	pngBytes := makeValidPNG(t)

	// 1. Upload gambar produk masuk ke /uploads/10/<uuid>.png (nama file UUID server, bukan nama klien).
	hUpload := NewHandler(dir)
	req := makeMultipartImageRequest(t, "/upload", "../../evil.png", pngBytes)
	req = req.WithContext(auth.WithEmployee(req.Context(), ownerA))
	rec := httptest.NewRecorder()
	hUpload.ServeHTTP(rec, req)
	if rec.Code != http.StatusCreated {
		t.Fatalf("upload gagal: code=%d body=%s", rec.Code, rec.Body.String())
	}
	var resp response
	if err := json.Unmarshal(rec.Body.Bytes(), &resp); err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(resp.ImageURL, "/uploads/10/") || !strings.HasSuffix(resp.ImageURL, ".png") {
		t.Fatalf("URL gambar produk baru salah: %q", resp.ImageURL)
	}

	// 2. File baru dan file lama (/uploads/<uuid>.png) dapat dilayani handler publik.
	legacyFile := uuid.NewString() + ".png"
	if err := os.WriteFile(filepath.Join(dir, legacyFile), pngBytes, 0o644); err != nil {
		t.Fatal(err)
	}
	// Buat file sensitif di attachments & proofs untuk memastikan handler publik MEMBLOKIR keduanya.
	if err := os.MkdirAll(filepath.Join(dir, "attachments", "10"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "attachments", "10", "secret.png"), pngBytes, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.MkdirAll(filepath.Join(dir, "proofs", "10"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "proofs", "10", "qris.png"), pngBytes, 0o644); err != nil {
		t.Fatal(err)
	}

	pub := NewPublicProductImageHandler(dir)
	for _, okURL := range []string{resp.ImageURL, "/uploads/" + legacyFile} {
		r := httptest.NewRecorder()
		pub.ServeHTTP(r, httptest.NewRequest(http.MethodGet, okURL, nil))
		if r.Code != http.StatusOK {
			t.Fatalf("GET %s harus 200, dapat %d", okURL, r.Code)
		}
	}
	for _, blockedURL := range []string{
		"/uploads/attachments/10/secret.png",
		"/uploads/proofs/10/qris.png",
		"/uploads/../secret.png",
		"/uploads/10/../../etc/passwd",
	} {
		r := httptest.NewRecorder()
		pub.ServeHTTP(r, httptest.NewRequest(http.MethodGet, blockedURL, nil))
		if r.Code != http.StatusNotFound {
			t.Fatalf("GET %s harus 404 di handler publik, dapat %d", blockedURL, r.Code)
		}
	}
}

func TestAttachmentUploadAndProtectedServeIsolation(t *testing.T) {
	dir := t.TempDir()
	pngBytes := makeValidPNG(t)

	ownerA := db.Employee{ID: uuid.New(), StoreID: 10, Role: "owner", IsActive: true}
	kasirA1 := db.Employee{ID: uuid.New(), StoreID: 10, Role: "cashier", IsActive: true}
	kasirA2 := db.Employee{ID: uuid.New(), StoreID: 10, Role: "cashier", IsActive: true}
	ownerB := db.Employee{ID: uuid.New(), StoreID: 20, Role: "owner", IsActive: true}

	// Upload lampiran oleh kasirA1 -> /uploads/attachments/10/<uuid>.png
	hUp := NewAttachmentHandler(dir)
	reqUp := makeMultipartImageRequest(t, "/work/upload-attachment", "surat.png", pngBytes)
	reqUp = reqUp.WithContext(auth.WithEmployee(reqUp.Context(), kasirA1))
	recUp := httptest.NewRecorder()
	hUp.ServeHTTP(recUp, reqUp)
	if recUp.Code != http.StatusCreated {
		t.Fatalf("upload lampiran gagal: code=%d body=%s", recUp.Code, recUp.Body.String())
	}
	var upResp response
	_ = json.Unmarshal(recUp.Body.Bytes(), &upResp)
	if !strings.HasPrefix(upResp.ImageURL, "/uploads/attachments/10/") {
		t.Fatalf("URL lampiran salah: %q", upResp.ImageURL)
	}

	// File lampiran lama (/uploads/attachments/<uuid>.png) juga harus bisa dilayani lewat route terproteksi.
	legacyAttachName := uuid.NewString() + ".png"
	legacyAttachURL := "/uploads/attachments/" + legacyAttachName
	if err := os.WriteFile(filepath.Join(dir, "attachments", legacyAttachName), pngBytes, 0o644); err != nil {
		t.Fatal(err)
	}

	attStore := &fakeAttachmentStore{
		rows: map[string]db.GetLeaveRequestByAttachmentURLRow{
			"new":    {ID: uuid.New(), StoreID: 10, EmployeeID: kasirA1.ID, AttachmentUrl: upResp.ImageURL},
			"legacy": {ID: uuid.New(), StoreID: 10, EmployeeID: kasirA1.ID, AttachmentUrl: legacyAttachURL},
		},
	}
	serve := NewAttachmentServeHandler(dir, attStore)

	// 1. Pemilik cuti (kasirA1) dan Owner Toko A bisa mengakses lampiran baru maupun lama -> 200.
	for _, emp := range []db.Employee{kasirA1, ownerA} {
		for _, targetURL := range []string{upResp.ImageURL, legacyAttachURL} {
			r := httptest.NewRecorder()
			req := httptest.NewRequest(http.MethodGet, targetURL, nil)
			req = req.WithContext(auth.WithEmployee(req.Context(), emp))
			serve.ServeHTTP(r, req)
			if r.Code != http.StatusOK {
				t.Fatalf("user %s akses %s harus 200, dapat %d", emp.Role, targetURL, r.Code)
			}
		}
	}

	// 2. Kasir lain di toko yang sama (kasirA2) ditolak -> 403.
	rOtherSame := httptest.NewRecorder()
	reqOtherSame := httptest.NewRequest(http.MethodGet, upResp.ImageURL, nil)
	reqOtherSame = reqOtherSame.WithContext(auth.WithEmployee(reqOtherSame.Context(), kasirA2))
	serve.ServeHTTP(rOtherSame, reqOtherSame)
	if rOtherSame.Code != http.StatusForbidden {
		t.Fatalf("kasir lain di toko sama harus 403, dapat %d", rOtherSame.Code)
	}

	// 3. Owner Toko B menebak URL lampiran Toko A -> 404 (tidak bocor).
	rCross := httptest.NewRecorder()
	reqCross := httptest.NewRequest(http.MethodGet, upResp.ImageURL, nil)
	reqCross = reqCross.WithContext(auth.WithEmployee(reqCross.Context(), ownerB))
	serve.ServeHTTP(rCross, reqCross)
	if rCross.Code != http.StatusNotFound {
		t.Fatalf("Owner Toko B akses lampiran Toko A harus 404, dapat %d", rCross.Code)
	}

	// 4. Tanpa sesi -> 401.
	rNoAuth := httptest.NewRecorder()
	serve.ServeHTTP(rNoAuth, httptest.NewRequest(http.MethodGet, upResp.ImageURL, nil))
	if rNoAuth.Code != http.StatusUnauthorized {
		t.Fatalf("tanpa sesi harus 401, dapat %d", rNoAuth.Code)
	}
}
