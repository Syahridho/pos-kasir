package security_test

import (
	"fmt"
	"net/url"
	"os"
	"strings"
	"testing"
)

// checkDestructiveDBGuard memastikan test destruktif (buat/hapus/isi DB) hanya boleh
// berjalan jika RUN_DESTRUCTIVE_TESTS=1 DAN nama database target mengandung
// kata "test", "bench", atau "verify".
func checkDestructiveDBGuard(runEnv, dsn string) error {
	if strings.TrimSpace(runEnv) != "1" {
		return fmt.Errorf("dilewati: set RUN_DESTRUCTIVE_TESTS=1 untuk menjalankan uji destruktif")
	}
	u, err := url.Parse(strings.TrimSpace(dsn))
	if err != nil {
		return fmt.Errorf("ditolak: DSN database tidak valid: %w", err)
	}
	dbName := strings.ToLower(strings.TrimPrefix(u.Path, "/"))
	if dbName == "" {
		return fmt.Errorf("ditolak: nama database pada DSN kosong")
	}
	if !strings.Contains(dbName, "test") &&
		!strings.Contains(dbName, "bench") &&
		!strings.Contains(dbName, "verify") {
		return fmt.Errorf("ditolak: nama database %q tidak mengandung 'test', 'bench', atau 'verify'", dbName)
	}
	return nil
}

func requireDestructiveGuard(t *testing.T, dsn string) {
	t.Helper()
	if err := checkDestructiveDBGuard(os.Getenv("RUN_DESTRUCTIVE_TESTS"), dsn); err != nil {
		t.Skip(err.Error())
	}
}

func TestCheckDestructiveDBGuard(t *testing.T) {
	cases := []struct {
		name    string
		runEnv  string
		dsn     string
		wantErr bool
	}{
		{"tanpa env ditolak", "", "postgres://pos:x@localhost:5433/pos_bench?sslmode=disable", true},
		{"env bukan 1 ditolak", "true", "postgres://pos:x@localhost:5433/pos_test?sslmode=disable", true},
		{"nama DB produksi ditolak walau env=1", "1", "postgres://pos:x@localhost:5433/pos?sslmode=disable", true},
		{"nama DB prod ditolak", "1", "postgres://pos:x@localhost:5433/pos_prod?sslmode=disable", true},
		{"nama DB kosong ditolak", "1", "postgres://pos:x@localhost:5433/", true},
		{"pos_bench dengan env=1 lolos", "1", "postgres://pos:x@localhost:5433/pos_bench?sslmode=disable", false},
		{"pos_test dengan env=1 lolos", "1", "postgres://pos:x@localhost:5433/pos_test?sslmode=disable", false},
		{"pos_verify dengan env=1 lolos", "1", "postgres://pos:x@localhost:5433/pos_verify?sslmode=disable", false},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := checkDestructiveDBGuard(tc.runEnv, tc.dsn)
			if tc.wantErr && err == nil {
				t.Fatalf("harap ditolak, tapi lolos untuk env=%q dsn=%q", tc.runEnv, tc.dsn)
			}
			if !tc.wantErr && err != nil {
				t.Fatalf("harap lolos, tapi ditolak: %v", err)
			}
		})
	}
}
