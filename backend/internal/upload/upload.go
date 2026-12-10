package upload

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"os"
	"path/filepath"

	"github.com/google/uuid"

	"github.com/syahridho/pos/internal/auth"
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

// NewHandler menangani POST /upload dan menyimpan gambar ke folder dir (khusus owner).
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
		saveUploadedImage(w, r, dir, "/uploads/")
	})
}

// NewAttachmentHandler menangani POST /work/upload-attachment untuk lampiran cuti/sakit.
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
		saveUploadedImage(w, r, filepath.Join(dir, "attachments"), "/uploads/attachments/")
	})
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
