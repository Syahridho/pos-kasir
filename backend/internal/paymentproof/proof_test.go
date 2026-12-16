package paymentproof

import (
	"bytes"
	"context"
	"image"
	"image/color"
	"image/jpeg"
	"image/png"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/google/uuid"
)

func makeJPEG(w, h int) []byte {
	img := image.NewRGBA(image.Rect(0, 0, w, h))
	img.Set(0, 0, color.RGBA{R: 255, A: 255})
	var buf bytes.Buffer
	_ = jpeg.Encode(&buf, img, nil)
	return buf.Bytes()
}

func makePNG(w, h int) []byte {
	img := image.NewRGBA(image.Rect(0, 0, w, h))
	img.Set(0, 0, color.RGBA{G: 255, A: 255})
	var buf bytes.Buffer
	_ = png.Encode(&buf, img)
	return buf.Bytes()
}

func TestValidateAndInspectImage(t *testing.T) {
	validJPG := makeJPEG(16, 16)
	validPNG := makePNG(16, 16)
	// Minimal valid lossless WebP (1x1)
	validWebP := []byte{
		'R', 'I', 'F', 'F', 0x1a, 0x00, 0x00, 0x00,
		'W', 'E', 'B', 'P', 'V', 'P', '8', 'L',
		0x0d, 0x00, 0x00, 0x00, 0x2f, 0x00, 0x00, 0x00,
		0x00, 0x07, 0x10, 0x11, 0x11, 0x88, 0x88, 0xfe,
		0x07, 0x00,
	}

	tests := []struct {
		name     string
		data     []byte
		maxBytes int64
		wantMime string
		wantErr  bool
	}{
		{"valid jpeg", validJPG, 1 << 20, "image/jpeg", false},
		{"valid png", validPNG, 1 << 20, "image/png", false},
		{"valid webp", validWebP, 1 << 20, "image/webp", false},
		{"empty", nil, 1 << 20, "", true},
		{"oversized", validJPG, 10, "", true},
		{"text masquerading", []byte("<html>not an image</html>"), 1 << 20, "", true},
		{"corrupt jpeg header", []byte{0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 'J', 'F', 'I', 'F'}, 1 << 20, "", true},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			mime, _, err := ValidateAndInspectImage(tc.data, tc.maxBytes)
			if tc.wantErr {
				if err == nil {
					t.Fatalf("expected error, got nil (mime=%s)", mime)
				}
				return
			}
			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}
			if mime != tc.wantMime {
				t.Fatalf("got mime=%s, want %s", mime, tc.wantMime)
			}
		})
	}
}

func TestLocalProofStoragePathTraversal(t *testing.T) {
	dir := t.TempDir()
	st, err := NewLocalProofStorage(dir)
	if err != nil {
		t.Fatal(err)
	}

	ctx := context.Background()
	badPaths := []string{
		"",
		".",
		"../evil.jpg",
		"1/../../evil.jpg",
		"/etc/passwd",
		`..\evil.jpg`,
	}
	for _, p := range badPaths {
		if err := st.Put(ctx, p, []byte("x")); err == nil {
			t.Fatalf("expected path traversal error for %q", p)
		}
		if _, err := st.Open(ctx, p); err == nil {
			t.Fatalf("expected open error for %q", p)
		}
	}

	rel := "1/2026/12/test.jpg"
	payload := []byte("hello-proof")
	if err := st.Put(ctx, rel, payload); err != nil {
		t.Fatalf("put failed: %v", err)
	}
	rc, err := st.Open(ctx, rel)
	if err != nil {
		t.Fatalf("open failed: %v", err)
	}
	buf := new(bytes.Buffer)
	_, _ = buf.ReadFrom(rc)
	_ = rc.Close()
	if !bytes.Equal(buf.Bytes(), payload) {
		t.Fatalf("content mismatch: got %q", buf.String())
	}
	if err := st.Delete(ctx, rel); err != nil {
		t.Fatalf("delete failed: %v", err)
	}
	if _, err := st.Open(ctx, rel); err == nil {
		t.Fatalf("expected file to be deleted")
	}
}

func TestHTTPHandlerTokenValidation(t *testing.T) {
	dir := t.TempDir()
	st, err := NewLocalProofStorage(dir)
	if err != nil {
		t.Fatal(err)
	}
	tokens := &stubTokenStore{tokens: map[string]stubTokenEntry{}}
	h := NewHTTPHandler(nil, st, tokens)

	req := httptest.NewRequest(http.MethodGet, "/proofs/missing-token", nil)
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusNotFound {
		t.Fatalf("expected 404 for unknown token, got %d", rec.Code)
	}

	reqPost := httptest.NewRequest(http.MethodPost, "/proofs/any", nil)
	recPost := httptest.NewRecorder()
	h.ServeHTTP(recPost, reqPost)
	if recPost.Code != http.StatusNotFound {
		t.Fatalf("expected 404 for POST, got %d", recPost.Code)
	}
}

type stubTokenEntry struct {
	storeID int32
	proofID uuid.UUID
}

type stubTokenStore struct {
	tokens map[string]stubTokenEntry
}

func (s *stubTokenStore) SaveToken(_ context.Context, token string, storeID int32, proofID uuid.UUID, _ time.Duration) error {
	s.tokens[token] = stubTokenEntry{storeID: storeID, proofID: proofID}
	return nil
}

func (s *stubTokenStore) ResolveToken(_ context.Context, token string) (int32, uuid.UUID, error) {
	entry, ok := s.tokens[token]
	if !ok {
		return 0, uuid.Nil, context.DeadlineExceeded
	}
	return entry.storeID, entry.proofID, nil
}
