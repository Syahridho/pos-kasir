package db

import (
	"fmt"
	"net/url"
	"os"
	"strings"
	"testing"
)

// ValidateTestDSN memastikan DSN database uji menunjuk ke database terpisah
// yang namanya mengandung "test", "bench", atau "verify" (tidak pernah DB dev/produksi).
func ValidateTestDSN(dsn string) error {
	trimmed := strings.TrimSpace(dsn)
	if trimmed == "" {
		return fmt.Errorf("dilewati: set TEST_DATABASE_URL ke database uji (nama harus mengandung 'test')")
	}
	u, err := url.Parse(trimmed)
	if err != nil {
		return fmt.Errorf("ditolak: DSN database uji tidak valid: %w", err)
	}
	name := strings.ToLower(strings.TrimPrefix(u.Path, "/"))
	if name == "" {
		return fmt.Errorf("ditolak: nama database pada DSN kosong")
	}
	if !strings.Contains(name, "test") && !strings.Contains(name, "bench") && !strings.Contains(name, "verify") {
		return fmt.Errorf("ditolak: test tidak boleh menulis ke database dev/produksi %q (nama DB harus mengandung 'test')", name)
	}
	return nil
}

// RequireTestDSN membaca TEST_DATABASE_URL (atau DATABASE_URL) dan menolak berjalan
// jika RUN_DESTRUCTIVE_TESTS != "1" atau DSN menunjuk ke database dev/produksi.
func RequireTestDSN(t *testing.T) string {
	t.Helper()
	if strings.TrimSpace(os.Getenv("RUN_DESTRUCTIVE_TESTS")) != "1" {
		t.Skip("dilewati: set RUN_DESTRUCTIVE_TESTS=1 dan TEST_DATABASE_URL ke DB uji untuk menjalankan test DB")
	}
	dsn := strings.TrimSpace(os.Getenv("TEST_DATABASE_URL"))
	if dsn == "" {
		dsn = strings.TrimSpace(os.Getenv("DATABASE_URL"))
	}
	if err := ValidateTestDSN(dsn); err != nil {
		t.Skip(err.Error())
	}
	return dsn
}
