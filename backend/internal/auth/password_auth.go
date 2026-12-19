package auth

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"net/mail"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
)

const (
	TokenKindEmailVerification = "email_verification"
	TokenKindInvite            = "invite"
	TokenKindPasswordReset     = "password_reset"

	EmailVerificationTTL = 24 * time.Hour
	InviteTokenTTL       = 72 * time.Hour
	PasswordResetTTL     = 30 * time.Minute

	genericLoginErrorMsg    = "Email atau password salah."
	genericLockoutErrorMsg  = "Terlalu banyak percobaan. Coba lagi beberapa menit lagi."
	genericBusyErrorMsg     = "Layanan sedang sibuk. Coba lagi sebentar."
	genericRegisterEmailMsg = "Cek email Anda untuk melanjutkan."
	genericForgotMsg        = "Jika email terdaftar, tautan atur ulang password telah dikirim."
)

// PasswordStore adalah subset query DB yang diperlukan oleh autentikasi email+password dan token.
// *db.Queries memenuhi interface ini.
type PasswordStore interface {
	SetEmployeePassword(ctx context.Context, arg db.SetEmployeePasswordParams) (db.Employee, error)
	UpdateEmployeePassword(ctx context.Context, arg db.UpdateEmployeePasswordParams) (db.Employee, error)
	InsertAuthToken(ctx context.Context, arg db.InsertAuthTokenParams) (db.AuthToken, error)
	ConsumeAuthToken(ctx context.Context, arg db.ConsumeAuthTokenParams) (db.AuthToken, error)
	ConsumeAuthTokenAnyKind(ctx context.Context, tokenHash string) (db.AuthToken, error)
	RevokeActiveAuthTokensByEmployee(ctx context.Context, employeeID pgtype.UUID) error
	RevokeActiveAuthTokensByEmployeeAndKind(ctx context.Context, arg db.RevokeActiveAuthTokensByEmployeeAndKindParams) error
	RevokeActiveAuthTokensByEmailAndKind(ctx context.Context, arg db.RevokeActiveAuthTokensByEmailAndKindParams) error
	DeleteExpiredOrUsedAuthTokens(ctx context.Context) (int64, error)
}

func normalizeEmail(raw string) (string, bool) {
	s := strings.ToLower(strings.TrimSpace(raw))
	if s == "" || len(s) > 254 || strings.ContainsAny(s, "\r\n\x00 ") {
		return "", false
	}
	addr, err := mail.ParseAddress(s)
	if err != nil || strings.ToLower(addr.Address) != s {
		return "", false
	}
	at := strings.LastIndex(s, "@")
	if at <= 0 || !strings.Contains(s[at+1:], ".") {
		return "", false
	}
	return s, true
}

// CheckEmailSendRateLimit menegakkan batas kirim email (K7):
// per alamat (default 3/jam + jeda 60 detik) dan per IP (default 10/jam).
func CheckEmailSendRateLimit(
	ctx context.Context,
	limiter RateLimiter,
	email, ip string,
	limitPerEmailHour, cooldownSec, limitPerIPHour int,
) bool {
	if limiter == nil {
		return true
	}
	if limitPerEmailHour <= 0 {
		limitPerEmailHour = 3
	}
	if cooldownSec <= 0 {
		cooldownSec = 60
	}
	if limitPerIPHour <= 0 {
		limitPerIPHour = 10
	}
	if ip != "" {
		okIP, err := limiter.Allow(ctx, "mail:ip:"+ip, limitPerIPHour, time.Hour)
		if err == nil && !okIP {
			return false
		}
	}
	emailHash := hashKeyPart(email)
	okCool, err := limiter.Allow(ctx, "mail:cool:"+emailHash, 1, time.Duration(cooldownSec)*time.Second)
	if err == nil && !okCool {
		return false
	}
	okEmail, err := limiter.Allow(ctx, "mail:email:"+emailHash, limitPerEmailHour, time.Hour)
	if err == nil && !okEmail {
		return false
	}
	return true
}

// Login memverifikasi email + password menggunakan Argon2id dengan proteksi brute-force K4 & K6.
// POST /auth/login.
func (h *Handlers) Login(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if h.hasher == nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan login password belum tersedia."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	// Batas longgar per IP SEBELUM hashing (K4, K6).
	if h.limiter != nil {
		limitIP := h.cfg.LoginIPLimitPerMin
		if limitIP <= 0 {
			limitIP = 30
		}
		allowed, rlErr := h.limiter.Allow(r.Context(), "login_pw:ip:"+clientIP, limitIP, time.Minute)
		if rlErr == nil && !allowed {
			log.Printf("security event=auth_rate_limited method=password scope=ip ip=%s", clientIP)
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: genericLockoutErrorMsg})
			return
		}
	}

	var body struct {
		Email    string `json:"email"`
		Password string `json:"password"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	email, ok := normalizeEmail(body.Email)
	if !ok || body.Password == "" || len(body.Password) > password.MaxLength*4 {
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: genericLoginErrorMsg})
		return
	}

	// Cek penguncian (email+IP) dan perlambatan per-email SEBELUM hashing (K4, K6).
	if h.loginGuard != nil {
		locked, emailDelay, gErr := h.loginGuard.CheckLockout(r.Context(), email, clientIP)
		if gErr == nil && locked {
			log.Printf("security event=auth_login_locked method=password ip=%s", clientIP)
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: genericLockoutErrorMsg})
			return
		}
		if gErr == nil && emailDelay > 0 {
			select {
			case <-time.After(emailDelay):
			case <-r.Context().Done():
				return
			}
		}
	}

	row, err := h.store.GetEmployeeWithStoreByEmail(r.Context(), email)
	if errors.Is(err, pgx.ErrNoRows) || (err == nil && (!row.PasswordHash.Valid || row.PasswordHash.String == "")) {
		// Jalankan dummy Argon2id hash lewat semaphore yang sama agar waktu respons setara (K4, B.5).
		if dErr := h.hasher.VerifyDummy(r.Context(), body.Password); errors.Is(dErr, password.ErrBusy) {
			writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: genericBusyErrorMsg})
			return
		}
		if h.loginGuard != nil {
			_ = h.loginGuard.RecordFailure(r.Context(), email, clientIP)
		}
		log.Printf("security event=auth_login_failed method=password reason=invalid_credentials ip=%s", clientIP)
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: genericLoginErrorMsg})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memproses login."})
		return
	}

	matched, vErr := h.hasher.Verify(r.Context(), body.Password, row.PasswordHash.String)
	if errors.Is(vErr, password.ErrBusy) {
		writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: genericBusyErrorMsg})
		return
	}
	if vErr != nil || !matched {
		if h.loginGuard != nil {
			_ = h.loginGuard.RecordFailure(r.Context(), email, clientIP)
		}
		log.Printf("security event=auth_login_failed method=password reason=invalid_credentials ip=%s", clientIP)
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: genericLoginErrorMsg})
		return
	}

	emp, statusOK := h.validateLoginStatus(w, row, "password", clientIP)
	if !statusOK {
		return
	}

	if h.loginGuard != nil {
		_ = h.loginGuard.ResetFailures(r.Context(), email, clientIP)
	}
	h.completeEmployeeLogin(w, r, emp, "password", clientIP, false)
}

// RegisterEmail memulai pendaftaran toko via email saja (K5) dengan respons generik asinkron (K1, K7).
// POST /auth/register-email.
func (h *Handlers) RegisterEmail(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if !h.isRegistrationOpen(r.Context()) {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "Pendaftaran toko belum dibuka."})
		return
	}

	var body struct {
		Email string `json:"email"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	email, ok := normalizeEmail(body.Email)
	if !ok {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Format email tidak valid."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	// Cek allowlist beta tanpa membocorkan statusnya ke klien.
	if !h.isRegistrationAllowed(r.Context(), email) {
		log.Printf("security event=auth_register_email_skipped reason=not_permitted ip=%s", clientIP)
		writeJSON(w, http.StatusOK, map[string]string{"message": genericRegisterEmailMsg})
		return
	}

	// K7: batas kirim email per alamat & per IP; saat tercapai tetap balas sukses generik.
	if !CheckEmailSendRateLimit(r.Context(), h.limiter, email, clientIP,
		h.cfg.MailLimitPerEmailHour, h.cfg.MailCooldownSec, h.cfg.MailLimitPerIPHour) {
		log.Printf("security event=mail_rate_limited kind=email_verification ip=%s", clientIP)
		writeJSON(w, http.StatusOK, map[string]string{"message": genericRegisterEmailMsg})
		return
	}

	if h.pwStore != nil && h.mailer != nil {
		_, err := h.store.GetEmployeeWithStoreByEmail(r.Context(), email)
		if err == nil {
			// Email sudah terdaftar (owner/cashier/pending/inactive): jangan buat toko, kirim email netral (B.3).
			_ = h.mailer.Enqueue(mailer.BuildAlreadyRegisteredEmail(h.cfg.AppBaseURL, email))
		} else if errors.Is(err, pgx.ErrNoRows) {
			_ = h.pwStore.RevokeActiveAuthTokensByEmailAndKind(r.Context(), db.RevokeActiveAuthTokensByEmailAndKindParams{
				Lower: email,
				Kind:  TokenKindEmailVerification,
			})
			rawTok, tokErr := newToken()
			if tokErr == nil {
				_, insErr := h.pwStore.InsertAuthToken(r.Context(), db.InsertAuthTokenParams{
					StoreID:    pgtype.Int4{},
					EmployeeID: pgtype.UUID{},
					Email:      email,
					Kind:       TokenKindEmailVerification,
					TokenHash:  hashToken(rawTok),
					ExpiresAt:  pgtype.Timestamptz{Time: time.Now().Add(EmailVerificationTTL), Valid: true},
				})
				if insErr == nil {
					_ = h.mailer.Enqueue(mailer.BuildVerificationEmail(h.cfg.AppBaseURL, email, rawTok))
				}
			}
		}
	}

	writeJSON(w, http.StatusOK, map[string]string{"message": genericRegisterEmailMsg})
}

// VerifyEmail memverifikasi token dari fragmen URL (dikirim di body POST) dan menerbitkan pos_reg_token (K3, K5).
// POST /auth/verify-email.
func (h *Handlers) VerifyEmail(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if !h.isRegistrationOpen(r.Context()) {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "Pendaftaran toko belum dibuka."})
		return
	}
	if h.pwStore == nil || h.regTokens == nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan verifikasi belum tersedia."})
		return
	}

	var body struct {
		Token string `json:"token"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<10)).Decode(&body); err != nil || strings.TrimSpace(body.Token) == "" {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Tautan verifikasi tidak valid atau sudah kedaluwarsa."})
		return
	}

	tok, err := h.pwStore.ConsumeAuthToken(r.Context(), db.ConsumeAuthTokenParams{
		TokenHash: hashToken(strings.TrimSpace(body.Token)),
		Kind:      TokenKindEmailVerification,
	})
	if err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Tautan verifikasi tidak valid atau sudah kedaluwarsa."})
		return
	}

	if !h.isRegistrationAllowed(r.Context(), tok.Email) {
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Pendaftaran belum tersedia untuk akun ini."})
		return
	}

	// Cek ulang bila email sudah terdaftar di antara waktu kirim dan verifikasi.
	if _, eErr := h.store.GetEmployeeWithStoreByEmail(r.Context(), tok.Email); eErr == nil {
		writeJSON(w, http.StatusConflict, errorBody{Error: "Email ini sudah terdaftar. Silakan masuk."})
		return
	}

	regToken, tokErr := newToken()
	if tokErr != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyiapkan sesi pendaftaran."})
		return
	}
	if saveErr := h.regTokens.SaveRegToken(r.Context(), hashToken(regToken), RegTokenData{
		Email:      tok.Email,
		AuthMethod: "email",
	}, RegTokenTTL); saveErr != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyimpan sesi pendaftaran."})
		return
	}
	h.setRegCookie(w, regToken)
	writeJSON(w, http.StatusOK, struct {
		Status     string                   `json:"status"`
		AuthMethod string                   `json:"authMethod"`
		Profile    needsRegistrationProfile `json:"profile"`
	}{
		Status:     "needs_registration",
		AuthMethod: "email",
		Profile: needsRegistrationProfile{
			Email: tok.Email,
		},
	})
}

// ForgotPassword mengirim tautan reset password secara asinkron dengan respons generik (K1, K7, B.7).
// POST /auth/forgot-password.
func (h *Handlers) ForgotPassword(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	var body struct {
		Email string `json:"email"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	email, ok := normalizeEmail(body.Email)
	if !ok {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Format email tidak valid."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	if !CheckEmailSendRateLimit(r.Context(), h.limiter, email, clientIP,
		h.cfg.MailLimitPerEmailHour, h.cfg.MailCooldownSec, h.cfg.MailLimitPerIPHour) {
		log.Printf("security event=mail_rate_limited kind=password_reset ip=%s", clientIP)
		writeJSON(w, http.StatusOK, map[string]string{"message": genericForgotMsg})
		return
	}

	if h.pwStore != nil && h.mailer != nil {
		row, err := h.store.GetEmployeeWithStoreByEmail(r.Context(), email)
		if err == nil && row.IsActive && row.Status != "inactive" && !row.DeletedAt.Valid && row.StoreStatus == "active" && !row.StoreDeletedAt.Valid {
			empUUID := pgtype.UUID{Bytes: row.ID, Valid: true}
			_ = h.pwStore.RevokeActiveAuthTokensByEmployeeAndKind(r.Context(), db.RevokeActiveAuthTokensByEmployeeAndKindParams{
				EmployeeID: empUUID,
				Kind:       TokenKindPasswordReset,
			})
			rawTok, tokErr := newToken()
			if tokErr == nil {
				_, insErr := h.pwStore.InsertAuthToken(r.Context(), db.InsertAuthTokenParams{
					StoreID:    pgtype.Int4{Int32: row.StoreID, Valid: true},
					EmployeeID: empUUID,
					Email:      row.Email,
					Kind:       TokenKindPasswordReset,
					TokenHash:  hashToken(rawTok),
					ExpiresAt:  pgtype.Timestamptz{Time: time.Now().Add(PasswordResetTTL), Valid: true},
				})
				if insErr == nil {
					_ = h.mailer.Enqueue(mailer.BuildResetPasswordEmail(h.cfg.AppBaseURL, row.Email, rawTok))
				}
			}
		}
	}

	writeJSON(w, http.StatusOK, map[string]string{"message": genericForgotMsg})
}

// SetPassword mengatur password baru dari token invite (72 jam) atau password_reset (30 menit).
// Mencabut semua sesi lama dan token aktif lain milik akun tersebut (B.7, K10).
// POST /auth/set-password.
func (h *Handlers) SetPassword(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if h.pwStore == nil || h.hasher == nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan password belum tersedia."})
		return
	}

	var body struct {
		Token    string `json:"token"`
		Password string `json:"password"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	rawTok := strings.TrimSpace(body.Token)
	if rawTok == "" {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Tautan tidak valid atau sudah kedaluwarsa."})
		return
	}
	if err := password.Validate(body.Password); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
		return
	}

	hashed, hErr := h.hasher.Hash(r.Context(), body.Password)
	if errors.Is(hErr, password.ErrBusy) {
		writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: genericBusyErrorMsg})
		return
	}
	if hErr != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memproses password."})
		return
	}

	tok, err := h.pwStore.ConsumeAuthTokenAnyKind(r.Context(), hashToken(rawTok))
	if err != nil || !tok.EmployeeID.Valid || !tok.StoreID.Valid {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Tautan tidak valid atau sudah kedaluwarsa."})
		return
	}

	empID := uuid.UUID(tok.EmployeeID.Bytes)
	emp, err := h.pwStore.SetEmployeePassword(r.Context(), db.SetEmployeePasswordParams{
		ID:           empID,
		StoreID:      tok.StoreID.Int32,
		PasswordHash: pgtype.Text{String: hashed, Valid: true},
	})
	if err != nil {
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun tidak aktif atau tidak ditemukan."})
		return
	}

	// Cabut seluruh token aktif lain (K10) dan seluruh sesi lama (B.7).
	_ = h.pwStore.RevokeActiveAuthTokensByEmployee(r.Context(), pgtype.UUID{Bytes: emp.ID, Valid: true})
	_ = h.sessions.DeleteSessionsByEmployee(r.Context(), emp.ID)

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	log.Printf("security event=auth_password_set kind=%s employee_id=%s store_id=%d ip=%s",
		tok.Kind, emp.ID, emp.StoreID, clientIP)

	writeJSON(w, http.StatusOK, map[string]string{
		"message": "Password berhasil disimpan. Silakan masuk.",
	})
}

// ChangePassword mengubah password pengguna yang sedang login (atau membuat password baru untuk akun Google-saja
// dengan re-auth Google yang segar). Mencabut sesi lama di perangkat lain (B.7, K10).
// POST /auth/change-password (dibalik RequireSession + CheckAuthCSRF).
func (h *Handlers) ChangePassword(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}
	if h.pwStore == nil || h.hasher == nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan password belum tersedia."})
		return
	}
	caller, ok := FromContext(r.Context())
	if !ok || caller.StoreID <= 0 {
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Sesi tidak valid, silakan login kembali."})
		return
	}

	var body struct {
		CurrentPassword  string `json:"currentPassword"`
		NewPassword      string `json:"newPassword"`
		GoogleCredential string `json:"googleCredential"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	if err := password.Validate(body.NewPassword); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
		return
	}

	emp, err := h.store.GetEmployee(r.Context(), caller.ID)
	if err != nil {
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Sesi tidak valid, silakan login kembali."})
		return
	}

	if emp.PasswordHash.Valid && emp.PasswordHash.String != "" {
		if body.CurrentPassword == "" {
			writeJSON(w, http.StatusBadRequest, errorBody{Error: "Password saat ini wajib diisi."})
			return
		}
		matched, vErr := h.hasher.Verify(r.Context(), body.CurrentPassword, emp.PasswordHash.String)
		if errors.Is(vErr, password.ErrBusy) {
			writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: genericBusyErrorMsg})
			return
		}
		if vErr != nil || !matched {
			writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Password saat ini salah."})
			return
		}
	} else {
		// Akun Google-saja wajib re-auth Google yang segar untuk membuat password dari pengaturan (B.7).
		if strings.TrimSpace(body.GoogleCredential) == "" || h.verifier == nil {
			writeJSON(w, http.StatusBadRequest, errorBody{Error: "Verifikasi ulang dengan Google diperlukan sebelum membuat password."})
			return
		}
		profile, vErr := h.verifier.Verify(r.Context(), body.GoogleCredential)
		if vErr != nil || !strings.EqualFold(profile.Email, emp.Email) {
			writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Verifikasi Google tidak cocok dengan akun Anda."})
			return
		}
		if profile.Subject != "" && emp.GoogleID.Valid && emp.GoogleID.String != "" && emp.GoogleID.String != profile.Subject {
			writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun Google tidak cocok dengan akun yang sudah terhubung."})
			return
		}
		if profile.Subject != "" && (!emp.GoogleID.Valid || emp.GoogleID.String == "") {
			if updated, gErr := h.store.ActivateEmployeeFromGoogle(r.Context(), db.ActivateEmployeeFromGoogleParams{
				ID:        emp.ID,
				StoreID:   emp.StoreID,
				Name:      profile.Name,
				AvatarUrl: profile.AvatarURL,
				GoogleID:  profile.Subject,
			}); gErr == nil {
				emp = updated
			}
		}
	}

	hashed, hErr := h.hasher.Hash(r.Context(), body.NewPassword)
	if errors.Is(hErr, password.ErrBusy) {
		writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: genericBusyErrorMsg})
		return
	}
	if hErr != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memproses password baru."})
		return
	}

	if _, err := h.pwStore.UpdateEmployeePassword(r.Context(), db.UpdateEmployeePasswordParams{
		ID:           emp.ID,
		StoreID:      emp.StoreID,
		PasswordHash: pgtype.Text{String: hashed, Valid: true},
	}); err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memperbarui password."})
		return
	}

	// Cabut seluruh token aktif dan seluruh sesi lama, lalu terbitkan sesi baru untuk browser saat ini.
	_ = h.pwStore.RevokeActiveAuthTokensByEmployee(r.Context(), pgtype.UUID{Bytes: emp.ID, Valid: true})
	_ = h.sessions.DeleteSessionsByEmployee(r.Context(), emp.ID)
	if err := h.issueSessionCookie(w, r, emp.ID); err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Password diperbarui, silakan masuk kembali."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	log.Printf("security event=auth_password_changed employee_id=%s store_id=%d ip=%s", emp.ID, emp.StoreID, clientIP)

	writeJSON(w, http.StatusOK, map[string]string{
		"message": "Password berhasil diperbarui.",
	})
}

// GenerateAuthToken membuat token 32 byte acak beserta hash SHA-256-nya (digunakan oleh auth dan employee invite).
func GenerateAuthToken() (rawToken string, tokenHash string, err error) {
	raw, err := newToken()
	if err != nil {
		return "", "", err
	}
	return raw, hashToken(raw), nil
}
