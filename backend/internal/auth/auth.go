package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"net/netip"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
)

const (
	CookieName = "pos_session"
)

type Config struct {
	ClientID              string
	SessionTTL            time.Duration
	CookieSecure          bool
	AllowedOrigins        []string
	RegistrationEnabled   bool                // default false; tidak boleh diaktifkan oleh kode
	RegistrationAllowlist map[string]struct{} // opsional (beta tertutup); kosong = terbuka saat RegistrationEnabled=true
	TrustedProxies        []netip.Prefix
	LoginLimitPerMin      int
	LoginIPLimitPerMin    int
	RegisterLimitPerHour  int
	RegisterLimitPerEmail int
	ForgotLimitPerHour    int
	MailLimitPerEmailHour int
	MailCooldownSec       int
	MailLimitPerIPHour    int
	HashConcurrency       int
	AppBaseURL            string
	PasswordAuthEnabled   bool
	SMTP                  mailer.SMTPConfig
}

// ParseEmailAllowlist menormalkan daftar email dari env REGISTRATION_ALLOWLIST (trim + lowercase).
func ParseEmailAllowlist(raw []string) map[string]struct{} {
	out := make(map[string]struct{}, len(raw))
	for _, item := range raw {
		e := strings.ToLower(strings.TrimSpace(item))
		if e != "" {
			out[e] = struct{}{}
		}
	}
	if len(out) == 0 {
		return nil
	}
	return out
}

// IsEmailAllowedForRegistration memeriksa apakah email boleh mendaftar toko baru.
// Berlaku hanya bila RegistrationAllowlist tidak kosong; jika kosong, semua email diizinkan.
func (c Config) IsEmailAllowedForRegistration(email string) bool {
	if len(c.RegistrationAllowlist) == 0 {
		return true
	}
	_, ok := c.RegistrationAllowlist[strings.ToLower(strings.TrimSpace(email))]
	return ok
}

// Store adalah bagian query yang dipakai autentikasi. *db.Queries memenuhinya.
type Store interface {
	GetEmployee(ctx context.Context, id uuid.UUID) (db.Employee, error)
	GetEmployeeWithStoreByEmail(ctx context.Context, email string) (db.GetEmployeeWithStoreByEmailRow, error)
	ActivateEmployeeFromGoogle(ctx context.Context, arg db.ActivateEmployeeFromGoogleParams) (db.Employee, error)
}

type HandlerOption func(*Handlers)

func WithRegTokenStore(ts RegTokenStore) HandlerOption {
	return func(h *Handlers) { h.regTokens = ts }
}

func WithStoreRegistrar(reg StoreRegistrar) HandlerOption {
	return func(h *Handlers) { h.registrar = reg }
}

func WithRateLimiter(rl RateLimiter) HandlerOption {
	return func(h *Handlers) { h.limiter = rl }
}

func WithPasswordStore(ps PasswordStore) HandlerOption {
	return func(h *Handlers) { h.pwStore = ps }
}

func WithPasswordHasher(hasher *password.Hasher) HandlerOption {
	return func(h *Handlers) { h.hasher = hasher }
}

func WithMailer(m mailer.Dispatcher) HandlerOption {
	return func(h *Handlers) { h.mailer = m }
}

// RegistrationPolicyProvider menyediakan status pendaftaran & allowlist secara dinamis
// (mis. dari tabel platform_settings yang dikelola oleh Platform Admin).
type RegistrationPolicyProvider interface {
	GetRegistrationPolicy(ctx context.Context) (enabled bool, allowlist map[string]struct{}, err error)
}

func WithRegistrationPolicy(p RegistrationPolicyProvider) HandlerOption {
	return func(h *Handlers) { h.regPolicy = p }
}

func WithLoginGuard(lg LoginGuard) HandlerOption {
	return func(h *Handlers) { h.loginGuard = lg }
}

type Handlers struct {
	cfg        Config
	store      Store
	sessions   SessionManager
	verifier   TokenVerifier
	regTokens  RegTokenStore
	registrar  StoreRegistrar
	limiter    RateLimiter
	pwStore    PasswordStore
	hasher     *password.Hasher
	mailer     mailer.Dispatcher
	loginGuard LoginGuard
	regPolicy  RegistrationPolicyProvider
}

func (h *Handlers) registrationPolicy(ctx context.Context) (bool, map[string]struct{}) {
	if h.regPolicy != nil {
		if enabled, allowlist, err := h.regPolicy.GetRegistrationPolicy(ctx); err == nil {
			return enabled, allowlist
		}
	}
	return h.cfg.RegistrationEnabled, h.cfg.RegistrationAllowlist
}

func (h *Handlers) isRegistrationAllowed(ctx context.Context, email string) bool {
	enabled, allowlist := h.registrationPolicy(ctx)
	if !enabled {
		return false
	}
	if len(allowlist) == 0 {
		return true
	}
	_, ok := allowlist[strings.ToLower(strings.TrimSpace(email))]
	return ok
}

func (h *Handlers) isRegistrationOpen(ctx context.Context) bool {
	enabled, _ := h.registrationPolicy(ctx)
	return enabled
}

func NewHandlers(cfg Config, store Store, sessions SessionManager, verifier TokenVerifier, opts ...HandlerOption) *Handlers {
	h := &Handlers{cfg: cfg, store: store, sessions: sessions, verifier: verifier}
	for _, opt := range opts {
		opt(h)
	}
	return h
}

type employeeResponse struct {
	ID                 string   `json:"id"`
	StoreID            int32    `json:"storeId"`
	Name               string   `json:"name"`
	Email              string   `json:"email"`
	Phone              string   `json:"phone"`
	Role               string   `json:"role"`
	Status             string   `json:"status"`
	AvatarURL          string   `json:"avatarUrl"`
	HasPassword        bool     `json:"hasPassword"`
	HasPin             bool     `json:"hasPin"`
	PinVerified        bool     `json:"pinVerified"`
	MustChangePassword bool     `json:"mustChangePassword"`
	LoginMethods       []string `json:"loginMethods"`
	InviteMethod       string   `json:"inviteMethod"`
	AlreadyRegistered  bool     `json:"alreadyRegistered,omitempty"`
}

// ComputeLoginMethods menurunkan daftar metode login aktif dari kolom nyata pada employees
// tanpa pernah membocorkan hash password ataupun Google ID mentah.
func ComputeLoginMethods(emp db.Employee) []string {
	hasPassword := emp.PasswordHash.Valid && emp.PasswordHash.String != ""
	hasGoogle := (emp.GoogleID.Valid && emp.GoogleID.String != "") ||
		(emp.Status == "active" && !hasPassword && NormalizeInviteMethod(emp.InviteMethod) == "google")

	methods := make([]string, 0, 2)
	if hasPassword {
		methods = append(methods, "email")
	}
	if hasGoogle {
		methods = append(methods, "google")
	}
	return methods
}

// NormalizeInviteMethod menormalkan nilai invite_method ke "google" (default) atau "email".
func NormalizeInviteMethod(raw string) string {
	if strings.EqualFold(strings.TrimSpace(raw), "email") {
		return "email"
	}
	return "google"
}

func toEmployeeResponse(emp db.Employee) employeeResponse {
	return toEmployeeResponseWithPin(emp, false)
}

func toEmployeeResponseWithPin(emp db.Employee, pinPending bool) employeeResponse {
	hasPin := emp.PinHash.Valid && emp.PinHash.String != ""
	return employeeResponse{
		ID:                 emp.ID.String(),
		StoreID:            emp.StoreID,
		Name:               emp.Name,
		Email:              emp.Email,
		Phone:              emp.Phone,
		Role:               emp.Role,
		Status:             emp.Status,
		AvatarURL:          emp.AvatarUrl,
		HasPassword:        emp.PasswordHash.Valid && emp.PasswordHash.String != "",
		HasPin:             hasPin,
		PinVerified:        !hasPin || !pinPending,
		MustChangePassword: emp.MustChangePassword,
		LoginMethods:       ComputeLoginMethods(emp),
		InviteMethod:       NormalizeInviteMethod(emp.InviteMethod),
	}
}

type needsRegistrationResponse struct {
	Status  string                   `json:"status"`
	Profile needsRegistrationProfile `json:"profile"`
}

type needsRegistrationProfile struct {
	Email     string `json:"email"`
	Name      string `json:"name"`
	AvatarURL string `json:"avatarUrl"`
}

// Google menukar ID token Google menjadi sesi cookie (atau token pendaftaran sementara bila
// REGISTRATION_ENABLED=true dan email belum terdaftar). POST /auth/google.
func (h *Handlers) Google(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	if h.limiter != nil {
		limit := h.cfg.LoginLimitPerMin
		if limit <= 0 {
			limit = 10
		}
		allowed, rlErr := h.limiter.Allow(r.Context(), "login:ip:"+clientIP, limit, time.Minute)
		if rlErr == nil && !allowed {
			log.Printf("security event=auth_rate_limited endpoint=google scope=ip ip=%s", clientIP)
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: "Terlalu banyak percobaan login. Coba lagi sebentar lagi."})
			return
		}
	}

	var body struct {
		Credential string `json:"credential"`
		Intent     string `json:"intent"` // opsional: "register" bila dimulai dari /daftar
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}

	profile, err := h.verifier.Verify(r.Context(), body.Credential)
	if err != nil {
		log.Printf("security event=auth_login_failed method=google reason=invalid_google_token ip=%s", clientIP)
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Token Google tidak valid."})
		return
	}

	row, err := h.store.GetEmployeeWithStoreByEmail(r.Context(), profile.Email)
	if errors.Is(err, pgx.ErrNoRows) {
		if !h.isRegistrationAllowed(r.Context(), profile.Email) {
			log.Printf("security event=auth_login_failed method=google reason=unregistered ip=%s", clientIP)
			writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun belum terdaftar, hubungi pemilik toko"})
			return
		}
		if h.regTokens == nil {
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan pendaftaran belum tersedia."})
			return
		}
		regToken, tokErr := newToken()
		if tokErr != nil {
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyiapkan sesi pendaftaran."})
			return
		}
		if saveErr := h.regTokens.SaveRegToken(r.Context(), hashToken(regToken), RegTokenData{
			Email:      profile.Email,
			Name:       profile.Name,
			AvatarURL:  profile.AvatarURL,
			Subject:    profile.Subject,
			AuthMethod: "google",
		}, RegTokenTTL); saveErr != nil {
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyimpan sesi pendaftaran."})
			return
		}
		h.setRegCookie(w, regToken)
		writeJSON(w, http.StatusOK, needsRegistrationResponse{
			Status: "needs_registration",
			Profile: needsRegistrationProfile{
				Email:     profile.Email,
				Name:      profile.Name,
				AvatarURL: profile.AvatarURL,
			},
		})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memuat data karyawan."})
		return
	}

	emp, ok := h.validateLoginStatus(w, row, "google", clientIP)
	if !ok {
		return
	}

	// Tolak bila akun sudah tertaut ke identitas Google (sub) yang berbeda.
	if profile.Subject != "" && emp.GoogleID.Valid && emp.GoogleID.String != "" && emp.GoogleID.String != profile.Subject {
		log.Printf("security event=auth_login_failed method=google reason=google_sub_mismatch employee_id=%s store_id=%d ip=%s", emp.ID, emp.StoreID, clientIP)
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun Google tidak cocok dengan akun yang sudah terhubung."})
		return
	}

	// Saat login pertama kali, menautkan metode Google ke akun email-saja, atau memperbarui profil Google,
	// pastikan tetap memperbarui baris karyawan yang sama tanpa duplikasi.
	needsGoogleUpdate := emp.Status == "pending" ||
		(profile.Subject != "" && (!emp.GoogleID.Valid || emp.GoogleID.String == "")) ||
		(profile.AvatarURL != "" && emp.AvatarUrl != profile.AvatarURL) ||
		(emp.Name == "" && profile.Name != "")
	if needsGoogleUpdate {
		activated, actErr := h.store.ActivateEmployeeFromGoogle(r.Context(), db.ActivateEmployeeFromGoogleParams{
			ID:        emp.ID,
			StoreID:   emp.StoreID,
			Name:      profile.Name,
			AvatarUrl: profile.AvatarURL,
			GoogleID:  profile.Subject,
		})
		if actErr != nil {
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal mengaktifkan akun karyawan."})
			return
		}
		emp = activated
	}

	fromRegister := strings.EqualFold(strings.TrimSpace(body.Intent), "register")
	h.completeEmployeeLogin(w, r, emp, "google", clientIP, fromRegister)
}

func (h *Handlers) setRegCookie(w http.ResponseWriter, regToken string) {
	http.SetCookie(w, &http.Cookie{
		Name:     RegCookieName,
		Value:    regToken,
		Path:     "/auth",
		HttpOnly: true,
		SameSite: http.SameSiteStrictMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   int(RegTokenTTL.Seconds()),
		Expires:  time.Now().Add(RegTokenTTL),
	})
}

// validateLoginStatus memeriksa status karyawan dan toko secara konsisten untuk Google & password (B.4).
func (h *Handlers) validateLoginStatus(w http.ResponseWriter, row db.GetEmployeeWithStoreByEmailRow, method, clientIP string) (db.Employee, bool) {
	if !row.IsActive || row.Status == "inactive" || row.DeletedAt.Valid {
		log.Printf("security event=auth_login_failed method=%s reason=employee_inactive employee_id=%s ip=%s", method, row.ID, clientIP)
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun Anda dinonaktifkan, hubungi pemilik toko"})
		return db.Employee{}, false
	}
	if row.StoreStatus != "active" || row.StoreDeletedAt.Valid {
		log.Printf("security event=auth_login_failed method=%s reason=store_suspended store_id=%d ip=%s", method, row.StoreID, clientIP)
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Toko Anda sedang dinonaktifkan, hubungi dukungan"})
		return db.Employee{}, false
	}
	return db.Employee{
		ID:                row.ID,
		StoreID:           row.StoreID,
		Name:              row.Name,
		Email:             row.Email,
		Phone:             row.Phone,
		Role:              row.Role,
		IsActive:          row.IsActive,
		Status:            row.Status,
		AvatarUrl:         row.AvatarUrl,
		InvitedBy:         row.InvitedBy,
		CreatedAt:         row.CreatedAt,
		DeletedAt:         row.DeletedAt,
		PasswordHash:      row.PasswordHash,
		PasswordUpdatedAt: row.PasswordUpdatedAt,
		PinHash:           row.PinHash,
		PinUpdatedAt:      row.PinUpdatedAt,
		PinResetAt:        row.PinResetAt,
		PinResetBy:        row.PinResetBy,
		GoogleID:           row.GoogleID,
		GoogleLinkedAt:     row.GoogleLinkedAt,
		InviteMethod:       row.InviteMethod,
		MustChangePassword: row.MustChangePassword,
	}, true
}

// completeEmployeeLogin merotasi sesi lama (bila ada), menerbitkan cookie pos_session baru,
// mencatat log keamanan tanpa password/token, dan menulis respons karyawan (B.4).
func (h *Handlers) completeEmployeeLogin(w http.ResponseWriter, r *http.Request, emp db.Employee, method, clientIP string, alreadyRegistered bool) {
	// Rotasi ID sesi: hapus sesi lama yang mungkin menempel di cookie sebelumnya.
	if oldCookie, err := r.Cookie(CookieName); err == nil && oldCookie.Value != "" {
		_ = h.sessions.DeleteSession(r.Context(), hashToken(oldCookie.Value))
	}
	tokenHash, err := h.issueSessionCookieHash(w, r, emp.ID)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyimpan sesi."})
		return
	}
	hasPin := emp.PinHash.Valid && emp.PinHash.String != ""
	pinPending := false
	if hasPin {
		pinPending = true
		if psm, ok := h.sessions.(PinSessionManager); ok {
			if err := psm.MarkSessionPinPending(r.Context(), tokenHash, h.cfg.SessionTTL); err != nil {
				writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyiapkan verifikasi PIN."})
				return
			}
		}
	}
	log.Printf("security event=auth_login_success method=%s employee_id=%s store_id=%d role=%s pin_required=%v ip=%s",
		method, emp.ID, emp.StoreID, emp.Role, pinPending, clientIP)
	resp := toEmployeeResponseWithPin(emp, pinPending)
	resp.AlreadyRegistered = alreadyRegistered
	writeJSON(w, http.StatusOK, resp)
}

// RegistrationStatus mengembalikan apakah pendaftaran toko baru sedang dibuka.
// GET /auth/registration-status (publik, tanpa membocorkan allowlist atau data lain).
func (h *Handlers) RegistrationStatus(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode GET yang didukung."})
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	writeJSON(w, http.StatusOK, struct {
		Open bool `json:"open"`
	}{
		Open: h.isRegistrationOpen(r.Context()),
	})
}

// Me mengembalikan profil karyawan aktif beserta storeId dari sesi server. GET /auth/me.
func (h *Handlers) Me(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode GET yang didukung."})
		return
	}
	emp, ok := FromContext(r.Context())
	if !ok || emp.StoreID <= 0 {
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Sesi tidak valid, silakan login kembali."})
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	writeJSON(w, http.StatusOK, toEmployeeResponseWithPin(emp, IsPinPending(r.Context())))
}

func (h *Handlers) issueSessionCookie(w http.ResponseWriter, r *http.Request, empID uuid.UUID) error {
	_, err := h.issueSessionCookieHash(w, r, empID)
	return err
}

func (h *Handlers) issueSessionCookieHash(w http.ResponseWriter, r *http.Request, empID uuid.UUID) (string, error) {
	token, err := newToken()
	if err != nil {
		return "", err
	}
	tokenHash := hashToken(token)
	expires := time.Now().Add(h.cfg.SessionTTL)
	if err := h.sessions.SaveSession(r.Context(), tokenHash, empID, h.cfg.SessionTTL); err != nil {
		return "", err
	}
	http.SetCookie(w, &http.Cookie{
		Name:     CookieName,
		Value:    token,
		Path:     "/",
		HttpOnly: true,
		SameSite: http.SameSiteLaxMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   int(h.cfg.SessionTTL.Seconds()),
		Expires:  expires,
	})
	return tokenHash, nil
}

// Logout menghapus sesi di Redis dan cookie di klien. POST /auth/logout.
func (h *Handlers) Logout(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if c, err := r.Cookie(CookieName); err == nil {
		_ = h.sessions.DeleteSession(r.Context(), hashToken(c.Value))
	}
	http.SetCookie(w, &http.Cookie{
		Name:     CookieName,
		Value:    "",
		Path:     "/",
		HttpOnly: true,
		SameSite: http.SameSiteLaxMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   -1,
	})
	w.WriteHeader(http.StatusNoContent)
}

type errorBody struct {
	Error string `json:"error"`
}

func writeJSON(w http.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func newToken() (string, error) {
	b := make([]byte, 32)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return base64.RawURLEncoding.EncodeToString(b), nil
}

func hashToken(token string) string {
	sum := sha256.Sum256([]byte(token))
	return hex.EncodeToString(sum[:])
}
