package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/db"
)

const (
	CookieName = "pos_session"
)

type Config struct {
	ClientID       string
	SessionTTL     time.Duration
	CookieSecure   bool
	AllowedOrigins []string
}

// Store adalah bagian query yang dipakai autentikasi. *db.Queries memenuhinya.
type Store interface {
	GetEmployee(ctx context.Context, id uuid.UUID) (db.Employee, error)
	GetEmployeeByEmail(ctx context.Context, email string) (db.Employee, error)
	ActivateEmployeeFromGoogle(ctx context.Context, arg db.ActivateEmployeeFromGoogleParams) (db.Employee, error)
}

type Handlers struct {
	cfg      Config
	store    Store
	sessions SessionManager
	verifier TokenVerifier
}

func NewHandlers(cfg Config, store Store, sessions SessionManager, verifier TokenVerifier) *Handlers {
	return &Handlers{cfg: cfg, store: store, sessions: sessions, verifier: verifier}
}

type employeeResponse struct {
	ID        string `json:"id"`
	Name      string `json:"name"`
	Email     string `json:"email"`
	Phone     string `json:"phone"`
	Role      string `json:"role"`
	Status    string `json:"status"`
	AvatarURL string `json:"avatarUrl"`
}

// Google menukar ID token Google menjadi sesi cookie yang disimpan di Redis. POST /auth/google.
func (h *Handlers) Google(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}

	var body struct {
		Credential string `json:"credential"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&body); err != nil {
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}

	profile, err := h.verifier.Verify(r.Context(), body.Credential)
	if err != nil {
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Token Google tidak valid."})
		return
	}

	emp, err := h.store.GetEmployeeByEmail(r.Context(), profile.Email)
	if errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun belum terdaftar, hubungi pemilik toko"})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memuat data karyawan."})
		return
	}
	if !emp.IsActive || emp.Status == "inactive" || emp.DeletedAt.Valid {
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun Anda telah dinonaktifkan, hubungi pemilik toko"})
		return
	}

	// Saat login pertama kali (atau memperbarui foto), ubah status pending -> active dan isi profil Google.
	if emp.Status == "pending" || (profile.AvatarURL != "" && emp.AvatarUrl != profile.AvatarURL) || (emp.Name == "" && profile.Name != "") {
		activated, actErr := h.store.ActivateEmployeeFromGoogle(r.Context(), db.ActivateEmployeeFromGoogleParams{
			ID:        emp.ID,
			Name:      profile.Name,
			AvatarUrl: profile.AvatarURL,
		})
		if actErr != nil {
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal mengaktifkan akun karyawan."})
			return
		}
		emp = activated
	}

	token, err := newToken()
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal membuat sesi."})
		return
	}
	expires := time.Now().Add(h.cfg.SessionTTL)
	if err := h.sessions.SaveSession(r.Context(), hashToken(token), emp.ID, h.cfg.SessionTTL); err != nil {
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal menyimpan sesi."})
		return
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

	writeJSON(w, http.StatusOK, employeeResponse{
		ID:        emp.ID.String(),
		Name:      emp.Name,
		Email:     emp.Email,
		Phone:     emp.Phone,
		Role:      emp.Role,
		Status:    emp.Status,
		AvatarURL: emp.AvatarUrl,
	})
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
