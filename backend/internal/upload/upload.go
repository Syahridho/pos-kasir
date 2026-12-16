package upload

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path"
	"path/filepath"
	"strings"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

// MaxImageSize adalah batas ukuran gambar yang diterima (2 MB).
const MaxImageSize = 2 << 20

// multipartOverhead memberi ruang untuk header multipart di atas batas file.
const multipartOverhead = 512 << 10

var allowedTypes = map[string]string{
	"image/jpeg": ".jpg",
	"image/png":  ".png",
	"image/webp": ".webp",
}

type response struct {
	ImageURL string `json:"image_url"`
}

type errorResponse struct {
	Error string `json:"error"`
}

// AttachmentStore adalah subset query untuk memverifikasi kepemilikan lampiran cuti.
type AttachmentStore interface {
	GetLeaveRequestByAttachmentURL(ctx context.Context, arg db.GetLeaveRequestByAttachmentURLParams) (db.GetLeaveRequestByAttachmentURLRow, error)
}

// NewHandler menangani POST /upload dan menyimpan gambar produk ke /uploads/{store_id}/<uuid>.<ext> (khusus owner).
func NewHandler(dir string) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			writeError(w, http.StatusMethodNotAllowed, "Hanya metode POST yang didukung.")
			return
		}
		if err := auth.RequireOwner(r.Context()); err != nil {
			writeError(w, http.StatusForbidden, "Akses ditolak. Hanya pemilik yang dapat mengunggah gambar.")
			return
		}
		storeID, err := auth.StoreIDFromContext(r.Context())
		if err != nil {
			writeError(w, http.StatusUnauthorized, "Sesi tidak valid.")
			return
		}
		storeSeg := fmt.Sprintf("%d", storeID)
		saveUploadedImage(w, r, filepath.Join(dir, storeSeg), "/uploads/"+storeSeg+"/")
	})
}

// NewAttachmentHandler menangani POST /work/upload-attachment untuk lampiran cuti/sakit per toko.
func NewAttachmentHandler(dir string) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			writeError(w, http.StatusMethodNotAllowed, "Hanya metode POST yang didukung.")
			return
		}
		if _, ok := auth.FromContext(r.Context()); !ok {
			writeError(w, http.StatusUnauthorized, "Sesi tidak valid.")
			return
		}
		storeID, err := auth.StoreIDFromContext(r.Context())
		if err != nil {
			writeError(w, http.StatusUnauthorized, "Sesi tidak valid.")
			return
		}
		storeSeg := fmt.Sprintf("%d", storeID)
		saveUploadedImage(w, r, filepath.Join(dir, "attachments", storeSeg), "/uploads/attachments/"+storeSeg+"/")
	})
}

// NewPublicProductImageHandler melayani gambar produk publik di /uploads/<uuid>.<ext> (lama)
// dan /uploads/{store_id}/<uuid>.<ext> (baru), sambil MEMBLOKIR akses publik ke folder
// sensitif (attachments/ dan proofs/) serta mencegah path traversal & directory listing.
func NewPublicProductImageHandler(dir string) http.Handler {
	absRoot, err := filepath.Abs(dir)
	if err != nil {
		absRoot = dir
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			http.NotFound(w, r)
			return
		}
		rel := strings.TrimPrefix(r.URL.Path, "/uploads/")
		if rel == "" || strings.Contains(rel, "\\") || strings.Contains(rel, "..") {
			http.NotFound(w, r)
			return
		}
		clean := path.Clean("/" + rel)
		trimmed := strings.TrimPrefix(clean, "/")
		if trimmed == "" || strings.HasPrefix(trimmed, "attachments") || strings.HasPrefix(trimmed, "proofs") {
			http.NotFound(w, r)
			return
		}
		fullPath, ok := safeJoinUnder(absRoot, trimmed)
		if !ok {
			http.NotFound(w, r)
			return
		}
		info, statErr := os.Stat(fullPath)
		if statErr != nil || info.IsDir() {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("X-Content-Type-Options", "nosniff")
		http.ServeFile(w, r, fullPath)
	})
}

// NewAttachmentServeHandler melayani GET /uploads/attachments/... secara terproteksi:
// wajib sesi valid, wajib cocok store_id dengan leave_requests di database, dan hanya
// boleh diakses oleh pemilik cuti atau owner tokonya. File lama (/uploads/attachments/<uuid>.ext)
// maupun baru (/uploads/attachments/{store_id}/<uuid>.ext) didukung selama tercatat di leave_requests.
func NewAttachmentServeHandler(dir string, store AttachmentStore) http.Handler {
	absAttachRoot, err := filepath.Abs(filepath.Join(dir, "attachments"))
	if err != nil {
		absAttachRoot = filepath.Join(dir, "attachments")
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			http.NotFound(w, r)
			return
		}
		caller, ok := auth.FromContext(r.Context())
		if !ok {
			http.Error(w, "sesi tidak valid", http.StatusUnauthorized)
			return
		}
		storeID, err := auth.StoreIDFromContext(r.Context())
		if err != nil {
			http.Error(w, "sesi tidak valid", http.StatusUnauthorized)
			return
		}

		rel := strings.TrimPrefix(r.URL.Path, "/uploads/attachments/")
		if rel == "" || strings.Contains(rel, "\\") || strings.Contains(rel, "..") {
			http.NotFound(w, r)
			return
		}
		clean := strings.TrimPrefix(path.Clean("/"+rel), "/")
		if clean == "" {
			http.NotFound(w, r)
			return
		}

		canonicalURL := "/uploads/attachments/" + clean
		lr, gErr := store.GetLeaveRequestByAttachmentURL(r.Context(), db.GetLeaveRequestByAttachmentURLParams{
			StoreID:       storeID,
			AttachmentUrl: canonicalURL,
		})
		if errors.Is(gErr, pgx.ErrNoRows) {
			http.NotFound(w, r)
			return
		}
		if gErr != nil {
			http.Error(w, "gagal memverifikasi lampiran", http.StatusInternalServerError)
			return
		}

		if caller.Role != "owner" && lr.EmployeeID != caller.ID {
			http.Error(w, "akses ditolak", http.StatusForbidden)
			return
		}

		fullPath, ok := safeJoinUnder(absAttachRoot, clean)
		if !ok {
			http.NotFound(w, r)
			return
		}
		info, statErr := os.Stat(fullPath)
		if statErr != nil || info.IsDir() {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("Cache-Control", "private, no-store")
		w.Header().Set("X-Content-Type-Options", "nosniff")
		http.ServeFile(w, r, fullPath)
	})
}

func safeJoinUnder(absRoot, relSlash string) (string, bool) {
	joined := filepath.Join(absRoot, filepath.FromSlash(relSlash))
	absTarget, err := filepath.Abs(joined)
	if err != nil {
		return "", false
	}
	relCheck, err := filepath.Rel(absRoot, absTarget)
	if err != nil || relCheck == "." || strings.HasPrefix(relCheck, "..") {
		return "", false
	}
	return absTarget, true
}

func saveUploadedImage(w http.ResponseWriter, r *http.Request, targetDir, urlPrefix string) {
	r.Body = http.MaxBytesReader(w, r.Body, MaxImageSize+multipartOverhead)
	if err := r.ParseMultipartForm(MaxImageSize); err != nil {
		var tooLarge *http.MaxBytesError
		if errors.As(err, &tooLarge) {
			writeError(w, http.StatusRequestEntityTooLarge, "Gambar terlalu besar. Maksimal 2 MB.")
			return
		}
		writeError(w, http.StatusBadRequest, "Berkas tidak terbaca. Coba pilih ulang gambar.")
		return
	}

	file, _, err := r.FormFile("image")
	if err != nil {
		writeError(w, http.StatusBadRequest, "Gambar belum dipilih.")
		return
	}
	defer file.Close()

	data, err := io.ReadAll(io.LimitReader(file, MaxImageSize+1))
	if err != nil {
		writeError(w, http.StatusBadRequest, "Gambar gagal dibaca.")
		return
	}
	if len(data) > MaxImageSize {
		writeError(w, http.StatusRequestEntityTooLarge, "Gambar terlalu besar. Maksimal 2 MB.")
		return
	}

	ext, ok := allowedTypes[http.DetectContentType(data)]
	if !ok {
		writeError(w, http.StatusUnsupportedMediaType, "Format gambar harus JPG, PNG, atau WebP.")
		return
	}

	if err := os.MkdirAll(targetDir, 0o755); err != nil {
		writeError(w, http.StatusInternalServerError, "Folder gambar tidak bisa dibuat.")
		return
	}

	name := uuid.NewString() + ext
	if err := os.WriteFile(filepath.Join(targetDir, name), data, 0o644); err != nil {
		writeError(w, http.StatusInternalServerError, "Gambar gagal disimpan.")
		return
	}

	writeJSON(w, http.StatusCreated, response{ImageURL: urlPrefix + name})
}

func writeJSON(w http.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, errorResponse{Error: message})
}
