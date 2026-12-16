package platformadmin

import (
	"context"
	"encoding/json"
	"errors"
	"io/fs"
	"log"
	"net/http"
	"net/netip"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

type adminCtxKey struct{}

func AdminFromContext(ctx context.Context) (db.PlatformAdmin, bool) {
	a, ok := ctx.Value(adminCtxKey{}).(db.PlatformAdmin)
	return a, ok
}

type Store interface {
	GetPlatformAdminByEmail(ctx context.Context, email string) (db.PlatformAdmin, error)
	GetPlatformAdminByID(ctx context.Context, id uuid.UUID) (db.PlatformAdmin, error)
	GetPlatformSettings(ctx context.Context) (db.PlatformSetting, error)
	UpdatePlatformSettings(ctx context.Context, arg db.UpdatePlatformSettingsParams) (db.PlatformSetting, error)
	InsertPlatformAuditLog(ctx context.Context, arg db.InsertPlatformAuditLogParams) (db.PlatformAuditLog, error)
	ListPlatformAuditLogs(ctx context.Context, arg db.ListPlatformAuditLogsParams) ([]db.ListPlatformAuditLogsRow, error)
	AdminGetPlatformOverview(ctx context.Context) (db.AdminGetPlatformOverviewRow, error)
	AdminListStores(ctx context.Context, arg db.AdminListStoresParams) ([]db.AdminListStoresRow, error)
	AdminGetStoreDetail(ctx context.Context, id int32) (db.AdminGetStoreDetailRow, error)
	AdminListStoreEmployees(ctx context.Context, storeID int32) ([]db.AdminListStoreEmployeesRow, error)
	AdminListStoreEmployeeIDs(ctx context.Context, storeID int32) ([]uuid.UUID, error)
	AdminSuspendStore(ctx context.Context, arg db.AdminSuspendStoreParams) (db.Store, error)
	AdminActivateStore(ctx context.Context, id int32) (db.Store, error)
}

type Config struct {
	SessionTTL     time.Duration
	CookieSecure   bool
	TrustedProxies []netip.Prefix
	UploadDir      string
	SMTPConfigured bool
	FallbackRegOn  bool
	FallbackAllow  string
}

type HealthChecker struct {
	PingDB       func(ctx context.Context) error
	PingRedis    func(ctx context.Context) error
	RedisMemInfo func(ctx context.Context) string
}

type Handlers struct {
	cfg         Config
	store       Store
	sessions    AdminSessionManager
	empSessions auth.SessionManager
	hasher      *password.Hasher
	loginGuard  auth.LoginGuard
	health      HealthChecker
}

func NewHandlers(
	cfg Config,
	store Store,
	sessions AdminSessionManager,
	empSessions auth.SessionManager,
	hasher *password.Hasher,
	loginGuard auth.LoginGuard,
	health HealthChecker,
) *Handlers {
	if cfg.SessionTTL <= 0 {
		cfg.SessionTTL = DefaultAdminTTL
	}
	return &Handlers{
		cfg:         cfg,
		store:       store,
		sessions:    sessions,
		empSessions: empSessions,
		hasher:      hasher,
		loginGuard:  loginGuard,
		health:      health,
	}
}

// RequireAdmin memastikan hanya sesi pos_admin_session yang valid dapat mengakses endpoint /admin/*.
func (h *Handlers) RequireAdmin(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		c, err := r.Cookie(AdminCookieName)
		if err != nil || c.Value == "" {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Sesi admin tidak ditemukan. Silakan masuk."})
			return
		}
		adminID, err := h.sessions.GetAdminSessionID(r.Context(), hashAdminToken(c.Value))
		if err != nil || adminID == uuid.Nil {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Sesi admin tidak valid atau sudah berakhir."})
			return
		}
		admin, err := h.store.GetPlatformAdminByID(r.Context(), adminID)
		if err != nil || !admin.IsActive {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Akun admin tidak aktif."})
			return
		}
		ctx := context.WithValue(r.Context(), adminCtxKey{}, admin)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

// Login melayani POST /admin/auth/login (email + password saja).
func (h *Handlers) Login(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, map[string]string{"error": "Hanya metode POST yang didukung."})
		return
	}
	clientIP := auth.ClientIP(r, h.cfg.TrustedProxies)

	var body struct {
		Email    string `json:"email"`
		Password string `json:"password"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Permintaan tidak valid."})
		return
	}
	email := strings.ToLower(strings.TrimSpace(body.Email))
	if email == "" || body.Password == "" {
		writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Email atau password salah."})
		return
	}

	if h.loginGuard != nil {
		locked, delay, gErr := h.loginGuard.CheckLockout(r.Context(), "admin:"+email, clientIP)
		if gErr == nil && locked {
			writeJSON(w, http.StatusTooManyRequests, map[string]string{"error": "Terlalu banyak percobaan. Coba lagi beberapa menit lagi."})
			return
		}
		if gErr == nil && delay > 0 {
			select {
			case <-time.After(delay):
			case <-r.Context().Done():
				return
			}
		}
	}

	admin, err := h.store.GetPlatformAdminByEmail(r.Context(), email)
	if errors.Is(err, pgx.ErrNoRows) || (err == nil && !admin.IsActive) {
		if dErr := h.hasher.VerifyDummy(r.Context(), body.Password); errors.Is(dErr, password.ErrBusy) {
			writeJSON(w, http.StatusServiceUnavailable, map[string]string{"error": "Layanan sedang sibuk. Coba lagi sebentar."})
			return
		}
		if h.loginGuard != nil {
			_ = h.loginGuard.RecordFailure(r.Context(), "admin:"+email, clientIP)
		}
		writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Email atau password salah."})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memproses login admin."})
		return
	}

	matched, vErr := h.hasher.Verify(r.Context(), body.Password, admin.PasswordHash)
	if errors.Is(vErr, password.ErrBusy) {
		writeJSON(w, http.StatusServiceUnavailable, map[string]string{"error": "Layanan sedang sibuk. Coba lagi sebentar."})
		return
	}
	if vErr != nil || !matched {
		if h.loginGuard != nil {
			_ = h.loginGuard.RecordFailure(r.Context(), "admin:"+email, clientIP)
		}
		writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Email atau password salah."})
		return
	}

	if h.loginGuard != nil {
		_ = h.loginGuard.ResetFailures(r.Context(), "admin:"+email, clientIP)
	}
	// Rotasi sesi admin lama bila ada.
	if oldCookie, cErr := r.Cookie(AdminCookieName); cErr == nil && oldCookie.Value != "" {
		_ = h.sessions.DeleteAdminSession(r.Context(), hashAdminToken(oldCookie.Value))
	}

	tok, tokErr := newAdminToken()
	if tokErr != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal membuat sesi admin."})
		return
	}
	if err := h.sessions.SaveAdminSession(r.Context(), hashAdminToken(tok), admin.ID, h.cfg.SessionTTL); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal menyimpan sesi admin."})
		return
	}
	http.SetCookie(w, &http.Cookie{
		Name:     AdminCookieName,
		Value:    tok,
		Path:     "/",
		HttpOnly: true,
		SameSite: http.SameSiteStrictMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   int(h.cfg.SessionTTL.Seconds()),
		Expires:  time.Now().Add(h.cfg.SessionTTL),
	})

	_, _ = h.store.InsertPlatformAuditLog(r.Context(), db.InsertPlatformAuditLogParams{
		AdminID:      admin.ID,
		Action:       "admin_login_success",
		Reason:       "",
		MetadataJson: []byte(`{}`),
		Ip:           clientIP,
	})
	log.Printf("security event=platform_admin_login_success admin_id=%s ip=%s", admin.ID, clientIP)

	writeJSON(w, http.StatusOK, map[string]string{
		"id":    admin.ID.String(),
		"email": admin.Email,
		"name":  admin.Name,
	})
}

// Logout melayani POST /admin/auth/logout.
func (h *Handlers) Logout(w http.ResponseWriter, r *http.Request) {
	if c, err := r.Cookie(AdminCookieName); err == nil && c.Value != "" {
		_ = h.sessions.DeleteAdminSession(r.Context(), hashAdminToken(c.Value))
	}
	http.SetCookie(w, &http.Cookie{
		Name:     AdminCookieName,
		Value:    "",
		Path:     "/",
		HttpOnly: true,
		SameSite: http.SameSiteStrictMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   -1,
	})
	w.WriteHeader(http.StatusNoContent)
}

// Me melayani GET /admin/auth/me.
func (h *Handlers) Me(w http.ResponseWriter, r *http.Request) {
	admin, ok := AdminFromContext(r.Context())
	if !ok {
		writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "Sesi admin tidak valid."})
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	writeJSON(w, http.StatusOK, map[string]string{
		"id":    admin.ID.String(),
		"email": admin.Email,
		"name":  admin.Name,
	})
}

// Overview melayani GET /admin/overview (ringkasan agregat platform).
func (h *Handlers) Overview(w http.ResponseWriter, r *http.Request) {
	row, err := h.store.AdminGetPlatformOverview(r.Context())
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat ringkasan platform."})
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"totalStores":     row.TotalStores,
		"activeStores":    row.ActiveStores,
		"suspendedStores": row.SuspendedStores,
		"newStores7d":     row.NewStores7d,
		"totalEmployees":  row.TotalEmployees,
		"totalProducts":   row.TotalProducts,
		"todaySalesCount": row.TodaySalesCount,
		"todayRevenue":    row.TodayRevenue,
		"monthSalesCount": row.MonthSalesCount,
		"monthRevenue":    row.MonthRevenue,
	})
}

// ListStores melayani GET /admin/stores?q=&status=&limit=&offset=.
func (h *Handlers) ListStores(w http.ResponseWriter, r *http.Request) {
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	statusFilter := strings.TrimSpace(r.URL.Query().Get("status"))
	if statusFilter != "" && statusFilter != "active" && statusFilter != "suspended" {
		statusFilter = ""
	}
	limit := parseIntParam(r.URL.Query().Get("limit"), 50, 1, 200)
	offset := parseIntParam(r.URL.Query().Get("offset"), 0, 0, 100000)

	rows, err := h.store.AdminListStores(r.Context(), db.AdminListStoresParams{
		Limit:        int32(limit),
		Offset:       int32(offset),
		StatusFilter: statusFilter,
		Search:       q,
	})
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat daftar usaha."})
		return
	}

	out := make([]map[string]any, 0, len(rows))
	for _, s := range rows {
		item := map[string]any{
			"id":              s.ID,
			"name":            s.Name,
			"status":          s.Status,
			"suspendedReason": s.SuspendedReason,
			"ownerName":       s.OwnerName,
			"ownerEmail":      s.OwnerEmail,
			"employeeCount":   s.EmployeeCount,
			"productCount":    s.ProductCount,
			"salesCount30d":   s.SalesCount30d,
			"revenue30d":      s.Revenue30d,
			"createdAt":       formatTime(s.CreatedAt),
			"suspendedAt":     formatTime(s.SuspendedAt),
			"lastSaleAt":      formatAnyTime(s.LastSaleAt),
		}
		out = append(out, item)
	}
	writeJSON(w, http.StatusOK, map[string]any{"stores": out})
}

// GetStoreDetail melayani GET /admin/stores/{id}.
func (h *Handlers) GetStoreDetail(w http.ResponseWriter, r *http.Request) {
	storeID, ok := parseStoreIDPath(r)
	if !ok {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "ID usaha tidak valid."})
		return
	}
	detail, err := h.store.AdminGetStoreDetail(r.Context(), storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "Usaha tidak ditemukan."})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat detail usaha."})
		return
	}
	emps, err := h.store.AdminListStoreEmployees(r.Context(), storeID)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat daftar karyawan."})
		return
	}
	empOut := make([]map[string]any, 0, len(emps))
	for _, e := range emps {
		empOut = append(empOut, map[string]any{
			"id":        e.ID.String(),
			"name":      e.Name,
			"email":     e.Email,
			"role":      e.Role,
			"status":    e.Status,
			"isActive":  e.IsActive,
			"createdAt": formatTime(e.CreatedAt),
		})
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"store": map[string]any{
			"id":                  detail.ID,
			"name":                detail.Name,
			"status":              detail.Status,
			"suspendedReason":     detail.SuspendedReason,
			"suspendedAt":         formatTime(detail.SuspendedAt),
			"createdAt":           formatTime(detail.CreatedAt),
			"ownerName":           detail.OwnerName,
			"ownerEmail":          detail.OwnerEmail,
			"phone":               detail.Phone,
			"address":             detail.Address,
			"stockFeatureEnabled": detail.StockFeatureEnabled,
			"employeeCount":       detail.EmployeeCount,
			"productCount":        detail.ProductCount,
			"totalSalesCount":     detail.TotalSalesCount,
			"totalRevenue":        detail.TotalRevenue,
			"openShiftsCount":     detail.OpenShiftsCount,
			"lastSaleAt":          formatAnyTime(detail.LastSaleAt),
		},
		"employees": empOut,
	})
}

// SuspendStore melayani POST /admin/stores/{id}/suspend (wajib alasan + cabut semua sesi karyawan toko).
func (h *Handlers) SuspendStore(w http.ResponseWriter, r *http.Request) {
	admin, _ := AdminFromContext(r.Context())
	storeID, ok := parseStoreIDPath(r)
	if !ok {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "ID usaha tidak valid."})
		return
	}
	reason, ok := decodeReason(w, r)
	if !ok {
		return
	}

	updated, err := h.store.AdminSuspendStore(r.Context(), db.AdminSuspendStoreParams{
		ID:              storeID,
		SuspendedReason: reason,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "Usaha tidak ditemukan."})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal menonaktifkan usaha."})
		return
	}

	revokedCount := h.revokeAllStoreEmployeeSessions(r.Context(), storeID)
	meta, _ := json.Marshal(map[string]any{"revoked_employees": revokedCount})
	_, _ = h.store.InsertPlatformAuditLog(r.Context(), db.InsertPlatformAuditLogParams{
		AdminID:       admin.ID,
		Action:        "store_suspended",
		TargetStoreID: pgtype.Int4{Int32: storeID, Valid: true},
		Reason:        reason,
		MetadataJson:  meta,
		Ip:            auth.ClientIP(r, h.cfg.TrustedProxies),
	})

	writeJSON(w, http.StatusOK, map[string]any{
		"message":          "Usaha berhasil dinonaktifkan dan seluruh sesinya telah dicabut.",
		"status":           updated.Status,
		"revokedEmployees": revokedCount,
	})
}

// ActivateStore melayani POST /admin/stores/{id}/activate (wajib alasan).
func (h *Handlers) ActivateStore(w http.ResponseWriter, r *http.Request) {
	admin, _ := AdminFromContext(r.Context())
	storeID, ok := parseStoreIDPath(r)
	if !ok {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "ID usaha tidak valid."})
		return
	}
	reason, ok := decodeReason(w, r)
	if !ok {
		return
	}

	updated, err := h.store.AdminActivateStore(r.Context(), storeID)
	if errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "Usaha tidak ditemukan."})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal mengaktifkan usaha."})
		return
	}

	_, _ = h.store.InsertPlatformAuditLog(r.Context(), db.InsertPlatformAuditLogParams{
		AdminID:       admin.ID,
		Action:        "store_activated",
		TargetStoreID: pgtype.Int4{Int32: storeID, Valid: true},
		Reason:        reason,
		MetadataJson:  []byte(`{}`),
		Ip:            auth.ClientIP(r, h.cfg.TrustedProxies),
	})

	writeJSON(w, http.StatusOK, map[string]any{
		"message": "Usaha berhasil diaktifkan kembali.",
		"status":  updated.Status,
	})
}

// RevokeStoreSessions melayani POST /admin/stores/{id}/revoke-sessions.
func (h *Handlers) RevokeStoreSessions(w http.ResponseWriter, r *http.Request) {
	admin, _ := AdminFromContext(r.Context())
	storeID, ok := parseStoreIDPath(r)
	if !ok {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "ID usaha tidak valid."})
		return
	}
	reason, ok := decodeReason(w, r)
	if !ok {
		return
	}
	if _, err := h.store.AdminGetStoreDetail(r.Context(), storeID); errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "Usaha tidak ditemukan."})
		return
	}

	revokedCount := h.revokeAllStoreEmployeeSessions(r.Context(), storeID)
	meta, _ := json.Marshal(map[string]any{"revoked_employees": revokedCount})
	_, _ = h.store.InsertPlatformAuditLog(r.Context(), db.InsertPlatformAuditLogParams{
		AdminID:       admin.ID,
		Action:        "store_sessions_revoked",
		TargetStoreID: pgtype.Int4{Int32: storeID, Valid: true},
		Reason:        reason,
		MetadataJson:  meta,
		Ip:            auth.ClientIP(r, h.cfg.TrustedProxies),
	})

	writeJSON(w, http.StatusOK, map[string]any{
		"message":          "Seluruh sesi karyawan di usaha ini telah dicabut.",
		"revokedEmployees": revokedCount,
	})
}

func (h *Handlers) revokeAllStoreEmployeeSessions(ctx context.Context, storeID int32) int {
	if h.empSessions == nil {
		return 0
	}
	ids, err := h.store.AdminListStoreEmployeeIDs(ctx, storeID)
	if err != nil {
		return 0
	}
	for _, id := range ids {
		_ = h.empSessions.DeleteSessionsByEmployee(ctx, id)
	}
	return len(ids)
}

// GetRegistrationSettings melayani GET /admin/settings/registration.
func (h *Handlers) GetRegistrationSettings(w http.ResponseWriter, r *http.Request) {
	row, err := h.store.GetPlatformSettings(r.Context())
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat pengaturan pendaftaran."})
		return
	}
	enabled := row.RegistrationEnabled
	allowlist := row.RegistrationAllowlist
	source := "database"
	if !row.UpdatedBy.Valid {
		enabled = h.cfg.FallbackRegOn
		allowlist = h.cfg.FallbackAllow
		source = "env_default"
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"registrationEnabled":   enabled,
		"registrationAllowlist": allowlist,
		"source":                source,
		"updatedAt":             formatTime(row.UpdatedAt),
	})
}

// UpdateRegistrationSettings melayani PUT /admin/settings/registration.
func (h *Handlers) UpdateRegistrationSettings(w http.ResponseWriter, r *http.Request) {
	admin, _ := AdminFromContext(r.Context())
	var body struct {
		RegistrationEnabled   bool   `json:"registrationEnabled"`
		RegistrationAllowlist string `json:"registrationAllowlist"`
		Reason                string `json:"reason"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Permintaan tidak valid."})
		return
	}
	cleanAllowlist := FormatAllowlistCSV(body.RegistrationAllowlist)
	updated, err := h.store.UpdatePlatformSettings(r.Context(), db.UpdatePlatformSettingsParams{
		RegistrationEnabled:   body.RegistrationEnabled,
		RegistrationAllowlist: cleanAllowlist,
		UpdatedBy:             pgtype.UUID{Bytes: admin.ID, Valid: true},
	})
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal menyimpan pengaturan pendaftaran."})
		return
	}

	meta, _ := json.Marshal(map[string]any{
		"registration_enabled": updated.RegistrationEnabled,
		"allowlist_count":      len(ParseAllowlistCSV(updated.RegistrationAllowlist)),
	})
	_, _ = h.store.InsertPlatformAuditLog(r.Context(), db.InsertPlatformAuditLogParams{
		AdminID:      admin.ID,
		Action:       "registration_settings_updated",
		Reason:       strings.TrimSpace(body.Reason),
		MetadataJson: meta,
		Ip:           auth.ClientIP(r, h.cfg.TrustedProxies),
	})

	writeJSON(w, http.StatusOK, map[string]any{
		"registrationEnabled":   updated.RegistrationEnabled,
		"registrationAllowlist": updated.RegistrationAllowlist,
		"source":                "database",
		"updatedAt":             formatTime(updated.UpdatedAt),
		"message":               "Pengaturan pendaftaran berhasil diperbarui.",
	})
}

// ListAuditLogs melayani GET /admin/audit-logs?limit=&offset=.
func (h *Handlers) ListAuditLogs(w http.ResponseWriter, r *http.Request) {
	limit := parseIntParam(r.URL.Query().Get("limit"), 50, 1, 200)
	offset := parseIntParam(r.URL.Query().Get("offset"), 0, 0, 100000)

	rows, err := h.store.ListPlatformAuditLogs(r.Context(), db.ListPlatformAuditLogsParams{
		Limit:  int32(limit),
		Offset: int32(offset),
	})
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "Gagal memuat log audit."})
		return
	}
	out := make([]map[string]any, 0, len(rows))
	for _, l := range rows {
		var targetStoreID *int32
		if l.TargetStoreID.Valid {
			v := l.TargetStoreID.Int32
			targetStoreID = &v
		}
		out = append(out, map[string]any{
			"id":              l.ID.String(),
			"adminEmail":      l.AdminEmail,
			"adminName":       l.AdminName,
			"action":          l.Action,
			"targetStoreId":   targetStoreID,
			"targetStoreName": l.TargetStoreName,
			"reason":          l.Reason,
			"ip":              l.Ip,
			"createdAt":       formatTime(l.CreatedAt),
		})
	}
	writeJSON(w, http.StatusOK, map[string]any{"logs": out})
}

// SystemHealth melayani GET /admin/system-health.
func (h *Handlers) SystemHealth(w http.ResponseWriter, r *http.Request) {
	dbOK := true
	if h.health.PingDB != nil {
		if err := h.health.PingDB(r.Context()); err != nil {
			dbOK = false
		}
	}
	redisOK := true
	if h.health.PingRedis != nil {
		if err := h.health.PingRedis(r.Context()); err != nil {
			redisOK = false
		}
	}
	redisMem := ""
	if h.health.RedisMemInfo != nil {
		redisMem = h.health.RedisMemInfo(r.Context())
	}

	var uploadBytes int64
	var uploadFiles int64
	if h.cfg.UploadDir != "" {
		_ = filepath.WalkDir(h.cfg.UploadDir, func(_ string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return nil
			}
			if info, iErr := d.Info(); iErr == nil {
				uploadBytes += info.Size()
				uploadFiles++
			}
			return nil
		})
	}

	writeJSON(w, http.StatusOK, map[string]any{
		"databaseOk":     dbOK,
		"redisOk":        redisOK,
		"redisMemory":    redisMem,
		"smtpConfigured": h.cfg.SMTPConfigured,
		"uploadFiles":    uploadFiles,
		"uploadBytes":    uploadBytes,
	})
}

func decodeReason(w http.ResponseWriter, r *http.Request) (string, bool) {
	var body struct {
		Reason string `json:"reason"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Permintaan tidak valid."})
		return "", false
	}
	reason := strings.TrimSpace(body.Reason)
	if len(reason) < 3 || len(reason) > 300 {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "Alasan wajib diisi (3 sampai 300 karakter)."})
		return "", false
	}
	return reason, true
}

func parseStoreIDPath(r *http.Request) (int32, bool) {
	raw := strings.TrimSpace(r.PathValue("id"))
	n, err := strconv.Atoi(raw)
	if err != nil || n <= 0 {
		return 0, false
	}
	return int32(n), true
}

func parseIntParam(raw string, def, minVal, maxVal int) int {
	n, err := strconv.Atoi(strings.TrimSpace(raw))
	if err != nil {
		return def
	}
	if n < minVal {
		return minVal
	}
	if n > maxVal {
		return maxVal
	}
	return n
}

func formatTime(t pgtype.Timestamptz) string {
	if !t.Valid {
		return ""
	}
	return t.Time.UTC().Format(time.RFC3339)
}

func formatAnyTime(v any) string {
	switch tv := v.(type) {
	case time.Time:
		if tv.IsZero() {
			return ""
		}
		return tv.UTC().Format(time.RFC3339)
	case pgtype.Timestamptz:
		return formatTime(tv)
	default:
		return ""
	}
}

func writeJSON(w http.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}
