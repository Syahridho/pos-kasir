package security_test

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/upload"
)

func findPGTool(name string) string {
	if p, err := exec.LookPath(name); err == nil {
		return p
	}
	candidates := []string{
		filepath.Join(`C:\Program Files\PostgreSQL\17\bin`, name+".exe"),
		filepath.Join(`C:\Program Files\PostgreSQL\16\bin`, name+".exe"),
	}
	for _, c := range candidates {
		if _, err := os.Stat(c); err == nil {
			return c
		}
	}
	return ""
}

// TestPhase6DFullBackupRestoreAndAttachmentAccess menguji backup + restore penuh
// (PostgreSQL + folder uploads) ke lingkungan kosong, lalu memverifikasi jumlah baris,
// jumlah file, dan akses 1 lampiran cuti lewat route ber-sesi /uploads/attachments/.
func TestPhase6DFullBackupRestoreAndAttachmentAccess(t *testing.T) {
	runTag := uuid.NewString()[:8]
	restoreDBName := "pos_restore_verify_" + runTag
	requireDestructiveGuard(t, fmt.Sprintf("postgres://pos@localhost:5433/%s", restoreDBName))

	pgDump := findPGTool("pg_dump")
	pgRestore := findPGTool("pg_restore")
	if pgDump == "" || pgRestore == "" {
		t.Skip("pg_dump / pg_restore tidak ditemukan di lingkungan ini")
	}

	srcPool := openAuditDB(t)
	ctx := context.Background()

	// 1. Seed 1 toko sementara + 1 lampiran cuti di DB sumber & folder uploads sumber.
	qSrc := db.New(srcPool)
	registrar := auth.NewPGStoreRegistrar(srcPool, qSrc)
	owner, err := registrar.RegisterStore(ctx, auth.RegisterStoreInput{
		StoreName: "Toko Restore " + runTag,
		OwnerName: "Owner Restore",
		Email:     fmt.Sprintf("restore-%s@audit.test", runTag),
	})
	if err != nil {
		t.Fatalf("seed restore store: %v", err)
	}
	t.Cleanup(func() {
		_, _ = srcPool.Exec(context.Background(), "UPDATE stores SET owner_employee_id = NULL WHERE id = $1", owner.StoreID)
		for _, tbl := range []string{"leave_requests", "work_schedule_settings", "product_categories", "audit_logs", "store_settings", "employees"} {
			_, _ = srcPool.Exec(context.Background(), "DELETE FROM "+tbl+" WHERE store_id = $1", owner.StoreID)
		}
		_, _ = srcPool.Exec(context.Background(), "DELETE FROM stores WHERE id = $1", owner.StoreID)
	})

	srcUploads := t.TempDir()
	attDir := filepath.Join(srcUploads, "attachments")
	if err := os.MkdirAll(attDir, 0o755); err != nil {
		t.Fatalf("mkdir src attachments: %v", err)
	}
	attName := fmt.Sprintf("cuti-restore-%s.jpg", runTag)
	attBytes := []byte("ISI-LAMPIRAN-CUTI-VALID-" + runTag)
	if err := os.WriteFile(filepath.Join(attDir, attName), attBytes, 0o600); err != nil {
		t.Fatalf("write src attachment: %v", err)
	}
	if _, err := srcPool.Exec(ctx, `
		INSERT INTO leave_requests (store_id, employee_id, type, start_date, end_date, reason, attachment_url, status, created_by)
		VALUES ($1, $2, 'sakit', CURRENT_DATE, CURRENT_DATE, 'Uji Restore', $3, 'menunggu', $2)
	`, owner.StoreID, owner.ID, "/uploads/attachments/"+attName); err != nil {
		t.Fatalf("seed leave_request: %v", err)
	}

	// Hitung jumlah baris di DB sumber.
	countRows := func(p *pgxpool.Pool) map[string]int64 {
		out := map[string]int64{}
		for _, tbl := range []string{"stores", "employees", "products", "sales", "leave_requests"} {
			var n int64
			if err := p.QueryRow(ctx, "SELECT count(*) FROM "+tbl).Scan(&n); err != nil {
				t.Fatalf("count %s: %v", tbl, err)
			}
			out[tbl] = n
		}
		return out
	}
	srcCounts := countRows(srcPool)

	// 2. Backup DB dengan pg_dump ke file temp.
	backupDir := t.TempDir()
	dumpPath := filepath.Join(backupDir, "pos_full.dump")
	dumpCmd := exec.Command(pgDump, "-h", "localhost", "-p", "5433", "-U", "pos", "-d", "pos", "-Fc", "-f", dumpPath)
	dumpCmd.Env = append(os.Environ(), "PGPASSWORD=pos123")
	if out, err := dumpCmd.CombinedOutput(); err != nil {
		t.Fatalf("pg_dump gagal: %v (%s)", err, string(out))
	}

	// 3. Buat DB kosong target & restore dengan pg_restore.
	adminPool, err := pgxpool.New(ctx, "postgres://pos:pos123@localhost:5433/postgres?sslmode=disable")
	if err != nil {
		t.Fatalf("connect postgres admin: %v", err)
	}
	defer adminPool.Close()
	if _, err := adminPool.Exec(ctx, "CREATE DATABASE "+restoreDBName); err != nil {
		t.Fatalf("create restore db: %v", err)
	}
	t.Cleanup(func() {
		_, _ = adminPool.Exec(context.Background(), "DROP DATABASE IF EXISTS "+restoreDBName+" WITH (FORCE)")
	})

	resCmd := exec.Command(pgRestore, "-h", "localhost", "-p", "5433", "-U", "pos", "-d", restoreDBName, "--no-owner", "--no-privileges", dumpPath)
	resCmd.Env = append(os.Environ(), "PGPASSWORD=pos123")
	if out, err := resCmd.CombinedOutput(); err != nil {
		t.Fatalf("pg_restore gagal: %v (%s)", err, string(out))
	}

	// 4. Restore folder uploads ke direktori kosong baru.
	restoredUploads := t.TempDir()
	copiedFiles := 0
	if err := filepath.Walk(srcUploads, func(path string, info os.FileInfo, walkErr error) error {
		if walkErr != nil {
			return walkErr
		}
		rel, err := filepath.Rel(srcUploads, path)
		if err != nil || rel == "." {
			return err
		}
		dst := filepath.Join(restoredUploads, rel)
		if info.IsDir() {
			return os.MkdirAll(dst, 0o755)
		}
		data, err := os.ReadFile(path)
		if err != nil {
			return err
		}
		copiedFiles++
		return os.WriteFile(dst, data, 0o600)
	}); err != nil {
		t.Fatalf("restore uploads: %v", err)
	}
	if copiedFiles != 1 {
		t.Fatalf("jumlah file restored uploads harap 1, dapat %d", copiedFiles)
	}

	// 5. Verifikasi jumlah baris DB hasil restore identik dengan DB sumber.
	restoredPool, err := pgxpool.New(ctx, fmt.Sprintf("postgres://pos:pos123@localhost:5433/%s?sslmode=disable", restoreDBName))
	if err != nil {
		t.Fatalf("connect restored db: %v", err)
	}
	defer restoredPool.Close()

	restoredCounts := countRows(restoredPool)
	for tbl, expected := range srcCounts {
		if restoredCounts[tbl] != expected {
			t.Fatalf("jumlah baris tabel %s tidak cocok: sumber=%d, restored=%d", tbl, expected, restoredCounts[tbl])
		}
	}
	t.Logf("FULL_RESTORE_VERIFIED rows=%v files=%d", restoredCounts, copiedFiles)

	// 6. Uji buka lampiran cuti hasil restore lewat route ber-sesi /uploads/attachments/.
	qRestored := db.New(restoredPool)
	sessions := newMemSessionManager()
	verifier := &staticVerifier{profiles: map[string]auth.GoogleProfile{
		"cred-restore": {Email: owner.Email, Name: owner.Name},
	}}
	loginH := auth.NewHandlers(auth.Config{SessionTTL: time.Hour}, qRestored, sessions, verifier)
	loginReq := httptest.NewRequest(http.MethodPost, "/auth/google", strings.NewReader(`{"credential":"cred-restore"}`))
	loginReq.Header.Set("Content-Type", "application/json")
	loginRec := httptest.NewRecorder()
	loginH.Google(loginRec, loginReq)
	if loginRec.Code != http.StatusOK {
		t.Fatalf("login di DB restored gagal: %d %s", loginRec.Code, loginRec.Body.String())
	}
	var sessCookie string
	for _, c := range loginRec.Result().Cookies() {
		if c.Name == auth.CookieName {
			sessCookie = c.Value
		}
	}

	attMux := http.NewServeMux()
	attMux.Handle("/uploads/attachments/", auth.RequireSession(qRestored, sessions, upload.NewAttachmentServeHandler(restoredUploads, qRestored)))
	attSrv := httptest.NewServer(attMux)
	defer attSrv.Close()

	// Tanpa sesi -> 401
	unauthResp, err := http.Get(attSrv.URL + "/uploads/attachments/" + attName)
	if err != nil {
		t.Fatalf("unauth attachment req: %v", err)
	}
	_ = unauthResp.Body.Close()
	if unauthResp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("lampiran restored tanpa sesi harus 401, dapat %d", unauthResp.StatusCode)
	}

	// Dengan sesi pemilik toko -> 200 + isi byte identik
	authReq, _ := http.NewRequest(http.MethodGet, attSrv.URL+"/uploads/attachments/"+attName, nil)
	authResp, err := makeAuthHeaderClient(attSrv.URL, sessCookie).Do(authReq)
	if err != nil {
		t.Fatalf("auth attachment req: %v", err)
	}
	body, _ := io.ReadAll(authResp.Body)
	_ = authResp.Body.Close()
	if authResp.StatusCode != http.StatusOK || string(body) != string(attBytes) {
		t.Fatalf("lampiran restored dengan sesi gagal: status=%d body=%q", authResp.StatusCode, string(body))
	}
}
