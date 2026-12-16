package db

import (
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// tenantTables adalah seluruh tabel yang memiliki kolom store_id dan wajib terisolasi per toko.
var tenantTables = []string{
	"audit_logs",
	"cash_movements",
	"discount_categories",
	"discount_products",
	"discounts",
	"employees",
	"leave_requests",
	"payment_proofs",
	"payments",
	"product_categories",
	"products",
	"receipt_counters",
	"sale_items",
	"sales",
	"shift_swap_requests",
	"shifts",
	"stock_movements",
	"store_settings",
	"work_audit_logs",
	"work_holidays",
	"work_schedule_settings",
	"work_schedules",
	"work_shift_templates",
}

// sqlAuditAllowlist berisi pengecualian eksplisit yang sah dan beralasan untuk query
// pada tabel bertanda toko yang memang tidak memfilter store_id.
var sqlAuditAllowlist = map[string]string{
	"CountEmployees":              "Hanya dipakai BootstrapOwner saat startup bersama CountStores untuk memastikan DB kosong.",
	"GetEmployee":                 "Dipakai middleware RequireSession ketika hanya punya employee_id dari sesi; join stores aktif dan memuat store_id ke context.",
	"GetEmployeeByEmail":          "Dipakai saat login Google (email unik global) dan cek konflik email lintas toko saat undangan karyawan.",
	"GetEmployeeWithStoreByEmail": "Dipakai saat login Google (POST /auth/google) untuk memuat karyawan (email unik global) beserta status tokonya.",
	"AdminGetPlatformOverview":    "Khusus Platform Admin (dibalik RequirePlatformAdmin): menghitung agregat lintas toko tanpa membuka data rinci transaksi.",
	"AdminListStores":             "Khusus Platform Admin (dibalik RequirePlatformAdmin): daftar usaha beserta ringkasan agregat per toko.",
	"AdminGetStoreDetail":         "Khusus Platform Admin (dibalik RequirePlatformAdmin): profil usaha dan ringkasan agregat satu toko berdasarkan s.id.",
}

var (
	queryHeaderRe     = regexp.MustCompile(`(?m)^--\s*name:\s*(\S+)\s+:\S+`)
	hardcodedStore1Re = regexp.MustCompile(`(?i)\bstore_id\s*=\s*1\b|VALUES\s*\(\s*1\s*,`)
	insertIntoRe      = regexp.MustCompile(`(?is)INSERT\s+INTO\s+([a-z_]+)\s*\(([^)]+)\)`)
	mainTableRe       = regexp.MustCompile(`(?is)\b(?:FROM|UPDATE|DELETE\s+FROM)\s+([a-z_]+)(?:\s+(?:AS\s+)?([a-z_][a-z0-9_]*))?`)
	whereSplitRe      = regexp.MustCompile(`(?i)\bWHERE\b`)
	sqlKeywords       = map[string]bool{
		"where": true, "set": true, "join": true, "left": true, "right": true,
		"inner": true, "outer": true, "cross": true, "order": true, "group": true,
		"limit": true, "returning": true, "on": true, "using": true, "values": true,
	}
)

func TestSQLQueriesEnforceStoreIDIsolation(t *testing.T) {
	queriesDir := filepath.Join("..", "..", "db", "queries")
	entries, err := os.ReadDir(queriesDir)
	if err != nil {
		t.Fatalf("gagal membaca folder %s: %v", queriesDir, err)
	}

	tableRes := make(map[string]*regexp.Regexp, len(tenantTables))
	for _, tbl := range tenantTables {
		tableRes[tbl] = regexp.MustCompile(`(?i)\b` + regexp.QuoteMeta(tbl) + `\b`)
	}

	checkedQueries := 0
	for _, e := range entries {
		if e.IsDir() || !strings.HasSuffix(e.Name(), ".sql") {
			continue
		}
		rawBytes, err := os.ReadFile(filepath.Join(queriesDir, e.Name()))
		if err != nil {
			t.Fatalf("gagal baca %s: %v", e.Name(), err)
		}
		content := string(rawBytes)
		locs := queryHeaderRe.FindAllStringSubmatchIndex(content, -1)
		for i, loc := range locs {
			qName := content[loc[2]:loc[3]]
			start := loc[1]
			end := len(content)
			if i+1 < len(locs) {
				end = locs[i+1][0]
			}
			body := strings.TrimSpace(content[start:end])
			checkedQueries++

			// 1. Dilarang ada hardcode store_id = 1 atau VALUES (1, ...).
			if hardcodedStore1Re.MatchString(body) {
				t.Errorf("%s [%s]: ditemukan hardcode store_id = 1 / VALUES (1, ...)", e.Name(), qName)
			}

			// 2. Cek apakah query menyentuh tabel bertanda toko.
			var touched []string
			for _, tbl := range tenantTables {
				if tableRes[tbl].MatchString(body) {
					touched = append(touched, tbl)
				}
			}
			if len(touched) == 0 {
				continue
			}

			if _, allowed := sqlAuditAllowlist[qName]; allowed {
				continue
			}

			// 3. Query pada tabel bertanda toko wajib menyebut store_id.
			if !strings.Contains(strings.ToLower(body), "store_id") {
				t.Errorf("%s [%s]: menyentuh tabel %v tanpa filter/kolom store_id", e.Name(), qName, touched)
			}

			// 4. Setiap INSERT ke tabel bertanda toko wajib mencantumkan store_id di daftar kolom (tidak mengandalkan DEFAULT).
			if m := insertIntoRe.FindStringSubmatch(body); len(m) == 3 {
				targetTbl := strings.ToLower(m[1])
				cols := strings.ToLower(m[2])
				for _, tbl := range tenantTables {
					if targetTbl == tbl && !strings.Contains(cols, "store_id") {
						t.Errorf("%s [%s]: INSERT INTO %s tidak menyertakan kolom store_id", e.Name(), qName, targetTbl)
					}
				}
			}

			// 5. Setiap SELECT/UPDATE/DELETE pada tabel utama (FROM/UPDATE/DELETE FROM) bertanda toko
			// wajib memfilter store_id pada TABEL UTAMA di klausa WHERE (bukan hanya di tabel JOIN).
			if m := mainTableRe.FindStringSubmatch(body); len(m) >= 2 {
				mainTbl := strings.ToLower(m[1])
				isTenantMain := false
				for _, tbl := range tenantTables {
					if mainTbl == tbl {
						isTenantMain = true
						break
					}
				}
				if isTenantMain {
					alias := ""
					if len(m) >= 3 {
						cand := strings.ToLower(m[2])
						if !sqlKeywords[cand] {
							alias = cand
						}
					}
					whereLoc := whereSplitRe.FindStringIndex(body)
					wherePart := ""
					if whereLoc != nil {
						wherePart = body[whereLoc[0]:]
					}
					var mainFilterRe *regexp.Regexp
					if alias != "" {
						mainFilterRe = regexp.MustCompile(`(?i)\b` + regexp.QuoteMeta(alias) + `\.store_id\b`)
					} else {
						mainFilterRe = regexp.MustCompile(`(?i)\bstore_id\b`)
					}
					if !mainFilterRe.MatchString(wherePart) {
						t.Errorf("%s [%s]: tabel utama %s (alias %q) tidak difilter store_id pada klausa WHERE", e.Name(), qName, mainTbl, alias)
					}
				}
			}
		}
	}

	if checkedQueries == 0 {
		t.Fatal("tidak ada query SQL yang dipindai")
	}
	t.Logf("Memindai %d query SQL di %s: semua memenuhi aturan isolasi store_id", checkedQueries, queriesDir)
}

func TestValidateTestDSNRejectsDevDB(t *testing.T) {
	if err := ValidateTestDSN(""); err == nil {
		t.Fatal("DSN kosong harus ditolak")
	}
	if err := ValidateTestDSN("postgres://pos:pos123@localhost:5433/pos?sslmode=disable"); err == nil {
		t.Fatal("DB dev 'pos' harus ditolak")
	}
	if err := ValidateTestDSN("postgres://pos:pos123@localhost:5433/pos_test?sslmode=disable"); err != nil {
		t.Fatalf("DB uji 'pos_test' harus lolos, dapat %v", err)
	}
}
