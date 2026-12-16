package envcfg

import (
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

func TestLoadRootEnvReadsParentRootFile(t *testing.T) {
	root := t.TempDir()
	backendDir := filepath.Join(root, "backend")
	if err := os.MkdirAll(backendDir, 0o755); err != nil {
		t.Fatal(err)
	}
	rootEnv := filepath.Join(root, ".env")
	if err := os.WriteFile(rootEnv, []byte("POS_TEST_ROOT_VAR=dari_root\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	t.Setenv("POS_TEST_ROOT_VAR", "")
	_ = os.Unsetenv("POS_TEST_ROOT_VAR")
	t.Cleanup(func() { _ = os.Unsetenv("POS_TEST_ROOT_VAR") })

	loaded, err := LoadRootEnv(backendDir)
	if err != nil {
		t.Fatalf("LoadRootEnv gagal: %v", err)
	}
	if filepath.Clean(loaded) != filepath.Clean(rootEnv) {
		t.Fatalf("harapan memuat %s, dapat %s", rootEnv, loaded)
	}
	if got := os.Getenv("POS_TEST_ROOT_VAR"); got != "dari_root" {
		t.Fatalf("harapan POS_TEST_ROOT_VAR=dari_root, dapat %q", got)
	}
}

func TestLoadRootEnvProcessEnvWinsOverFile(t *testing.T) {
	root := t.TempDir()
	backendDir := filepath.Join(root, "backend")
	if err := os.MkdirAll(backendDir, 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(root, ".env"), []byte("POS_TEST_OVERRIDE=dari_file\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	t.Setenv("POS_TEST_OVERRIDE", "dari_proses")

	if _, err := LoadRootEnv(backendDir); err != nil {
		t.Fatalf("LoadRootEnv gagal: %v", err)
	}
	if got := os.Getenv("POS_TEST_OVERRIDE"); got != "dari_proses" {
		t.Fatalf("env proses harus menang atas file .env, dapat %q", got)
	}
}

func TestValidateRequiredEnvFailsWithMissingNamesOnly(t *testing.T) {
	env := map[string]string{
		"GOOGLE_CLIENT_ID": "abc.apps.googleusercontent.com",
		"DATABASE_URL":     "",
		"REDIS_ADDR":       "localhost:6379",
		"ALLOWED_ORIGINS":  "",
	}
	err := ValidateRequiredEnv(func(k string) string { return env[k] })
	if err == nil {
		t.Fatal("harapan error saat variabel wajib kosong")
	}
	msg := err.Error()
	if !strings.Contains(msg, "DATABASE_URL") || !strings.Contains(msg, "ALLOWED_ORIGINS") {
		t.Fatalf("pesan error harus menyebut nama variabel yang kosong, dapat: %s", msg)
	}
	if strings.Contains(msg, "abc.apps.googleusercontent.com") {
		t.Fatalf("pesan error tidak boleh memuat nilai variabel: %s", msg)
	}

	env["DATABASE_URL"] = "postgres://u:p@localhost:5433/pos"
	env["ALLOWED_ORIGINS"] = "http://localhost:5173"
	if err := ValidateRequiredEnv(func(k string) string { return env[k] }); err != nil {
		t.Fatalf("harapan lulus saat semua variabel wajib terisi: %v", err)
	}
}

func repoRoot(t *testing.T) string {
	t.Helper()
	// internal/envcfg -> backend -> repo root
	abs, err := filepath.Abs(filepath.Join("..", "..", ".."))
	if err != nil {
		t.Fatal(err)
	}
	return abs
}

func parseEnvFileKeys(t *testing.T, path string) map[string]string {
	t.Helper()
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatalf("gagal baca %s: %v", path, err)
	}
	out := make(map[string]string)
	for _, line := range strings.Split(string(raw), "\n") {
		trimmed := strings.TrimSpace(line)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}
		parts := strings.SplitN(trimmed, "=", 2)
		if len(parts) == 2 {
			out[strings.TrimSpace(parts[0])] = strings.TrimSpace(parts[1])
		}
	}
	return out
}

func TestNoSecretViteVariables(t *testing.T) {
	root := repoRoot(t)
	forbidden := []string{"SECRET", "PASSWORD", "KEY", "TOKEN"}
	viteRe := regexp.MustCompile(`\b(VITE_[A-Z0-9_]+)\b`)

	checkText := func(source, content string) {
		for _, m := range viteRe.FindAllStringSubmatch(content, -1) {
			name := m[1]
			for _, bad := range forbidden {
				if strings.Contains(name, bad) {
					t.Errorf("variabel frontend berbahaya ditemukan di %s: %s (mengandung %s)", source, name, bad)
				}
			}
		}
	}

	files := []string{
		filepath.Join(root, ".env.example"),
		filepath.Join(root, ".env.staging.example"),
		filepath.Join(root, "docker-compose.yml"),
		filepath.Join(root, "web", "Dockerfile"),
	}
	for _, f := range files {
		if b, err := os.ReadFile(f); err == nil {
			checkText(f, string(b))
		}
	}

	webSrc := filepath.Join(root, "web", "src")
	_ = filepath.WalkDir(webSrc, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return nil
		}
		if strings.HasSuffix(p, ".ts") || strings.HasSuffix(p, ".tsx") {
			if b, rErr := os.ReadFile(p); rErr == nil {
				checkText(p, string(b))
			}
		}
		return nil
	})
}

func TestEnvExampleCoversAllCodeVariables(t *testing.T) {
	root := repoRoot(t)
	exampleVars := parseEnvFileKeys(t, filepath.Join(root, ".env.example"))
	stagingVars := parseEnvFileKeys(t, filepath.Join(root, ".env.staging.example"))

	// Pastikan REGISTRATION_ENABLED tetap false di kedua file contoh.
	if exampleVars["REGISTRATION_ENABLED"] != "false" {
		t.Fatalf(".env.example: REGISTRATION_ENABLED harus false, dapat %q", exampleVars["REGISTRATION_ENABLED"])
	}
	if stagingVars["REGISTRATION_ENABLED"] != "false" {
		t.Fatalf(".env.staging.example: REGISTRATION_ENABLED harus false, dapat %q", stagingVars["REGISTRATION_ENABLED"])
	}

	// Pindai semua variabel runtime di backend/cmd/server/main.go.
	mainGo, err := os.ReadFile(filepath.Join(root, "backend", "cmd", "server", "main.go"))
	if err != nil {
		t.Fatalf("gagal baca main.go: %v", err)
	}
	goEnvRe := regexp.MustCompile(`(?:os\.Getenv|envString|envBool|envInt64|envHours|envDuration|envList)\("([A-Z0-9_]+)"`)
	for _, m := range goEnvRe.FindAllStringSubmatch(string(mainGo), -1) {
		k := m[1]
		if _, ok := exampleVars[k]; !ok {
			t.Errorf("variabel backend %q dibaca di main.go tetapi tidak ada di .env.example", k)
		}
		if _, ok := stagingVars[k]; !ok {
			t.Errorf("variabel backend %q dibaca di main.go tetapi tidak ada di .env.staging.example", k)
		}
	}

	// Pindai semua variabel VITE_* di web/src.
	viteRe := regexp.MustCompile(`import\.meta\.env\.(VITE_[A-Z0-9_]+)`)
	webSrc := filepath.Join(root, "web", "src")
	_ = filepath.WalkDir(webSrc, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return nil
		}
		if strings.HasSuffix(p, ".ts") || strings.HasSuffix(p, ".tsx") {
			b, rErr := os.ReadFile(p)
			if rErr != nil {
				return nil
			}
			for _, m := range viteRe.FindAllStringSubmatch(string(b), -1) {
				k := m[1]
				if _, ok := exampleVars[k]; !ok {
					t.Errorf("variabel frontend %q dibaca di %s tetapi tidak ada di .env.example", k, p)
				}
				if _, ok := stagingVars[k]; !ok {
					t.Errorf("variabel frontend %q dibaca di %s tetapi tidak ada di .env.staging.example", k, p)
				}
			}
		}
		return nil
	})
}
