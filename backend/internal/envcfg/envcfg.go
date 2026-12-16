package envcfg

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/joho/godotenv"
)

// RequiredVars adalah daftar variabel lingkungan wajib agar backend dapat berjalan aman
// tanpa fallback diam-diam ke kredensial bawaan.
var RequiredVars = []string{
	"GOOGLE_CLIENT_ID",
	"DATABASE_URL",
	"REDIS_ADDR",
	"ALLOWED_ORIGINS",
}

// LoadRootEnv memuat file .env dari root proyek (../.env bila dijalankan dari folder backend/,
// atau ./.env bila dijalankan dari root). Variabel yang sudah ada di environment proses
// SELALU menang atas isi file (perilaku bawaan godotenv.Load).
func LoadRootEnv(workDir string) (string, error) {
	candidates := []string{
		filepath.Join(workDir, "..", ".env"),
		filepath.Join(workDir, ".env"),
	}
	for _, path := range candidates {
		info, err := os.Stat(path)
		if err != nil || info.IsDir() {
			continue
		}
		if err := godotenv.Load(path); err != nil {
			return path, fmt.Errorf("gagal memuat %s: %w", path, err)
		}
		return path, nil
	}
	return "", nil
}

// ValidateRequiredEnv memastikan seluruh variabel wajib terisi.
// Pesan error hanya menyebut NAMA variabel yang kosong, tidak pernah nilainya (C.11).
func ValidateRequiredEnv(getenv func(string) string) error {
	var missing []string
	for _, key := range RequiredVars {
		if strings.TrimSpace(getenv(key)) == "" {
			missing = append(missing, key)
		}
	}
	if len(missing) > 0 {
		return errors.New("variabel lingkungan wajib belum diisi: " + strings.Join(missing, ", "))
	}
	return nil
}
