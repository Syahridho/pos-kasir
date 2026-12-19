package auth

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"strings"
	"time"

	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

// ErrEmailAlreadyRegistered dikembalikan bila unique index email aktif di DB menolak pendaftaran.
var ErrEmailAlreadyRegistered = errors.New("Email ini sudah terdaftar")

// RegisterStoreInput adalah parameter yang sudah tervalidasi untuk pembuatan toko baru.
type RegisterStoreInput struct {
	StoreName    string
	OwnerName    string
	Email        string
	Phone        string // opsional: nomor telepon toko di store_settings
	AvatarURL    string
	GoogleID     string // opsional: terisi saat daftar lewat Google
	PasswordHash string // opsional: terisi saat daftar lewat jalur email+password (K5)
	IP           string
	UserAgent    string
}

// StoreRegistrar membuat toko baru beserta seluruh seed awal dalam SATU transaksi DB.
type StoreRegistrar interface {
	RegisterStore(ctx context.Context, in RegisterStoreInput) (db.Employee, error)
}

type PGStoreRegistrar struct {
	pool *pgxpool.Pool
	q    *db.Queries
}

func NewPGStoreRegistrar(pool *pgxpool.Pool, q *db.Queries) *PGStoreRegistrar {
	return &PGStoreRegistrar{pool: pool, q: q}
}

func (r *PGStoreRegistrar) RegisterStore(ctx context.Context, in RegisterStoreInput) (db.Employee, error) {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return db.Employee{}, err
	}
	defer tx.Rollback(ctx)
	qtx := r.q.WithTx(tx)

	// 1. Buat toko baru.
	storeID, err := qtx.CreateInitialStore(ctx, in.StoreName)
	if err != nil {
		return db.Employee{}, err
	}

	// 2. Buat store_settings default aman.
	if _, err := qtx.UpdateStoreReceiptSettings(ctx, db.UpdateStoreReceiptSettingsParams{
		StoreID:    storeID,
		StoreName:  in.StoreName,
		Address:    "",
		Phone:      in.Phone,
		FooterText: "Terima kasih atas kunjungan Anda",
	}); err != nil {
		return db.Employee{}, err
	}

	// 3. Seed 3 kategori default (Makanan, Minuman, Camilan) dan tandai categories_seeded.
	if err := qtx.SeedDefaultProductCategories(ctx, storeID); err != nil {
		return db.Employee{}, err
	}
	if err := qtx.MarkCategoriesSeeded(ctx, storeID); err != nil {
		return db.Employee{}, err
	}

	// 4. Inisialisasi work_schedule_settings (default semua nonaktif).
	if _, err := qtx.UpsertWorkScheduleSettings(ctx, db.UpsertWorkScheduleSettingsParams{
		StoreID:         storeID,
		ScheduleEnabled: false,
		HolidayEnabled:  false,
		SwapEnabled:     false,
		LeaveEnabled:    false,
	}); err != nil {
		return db.Employee{}, err
	}

	// 5. Buat karyawan owner aktif (ditegakkan unique index email aktif di DB).
	var pwHash pgtype.Text
	if in.PasswordHash != "" {
		pwHash = pgtype.Text{String: in.PasswordHash, Valid: true}
	}
	var googleID pgtype.Text
	if in.GoogleID != "" {
		googleID = pgtype.Text{String: in.GoogleID, Valid: true}
	}
	emp, err := qtx.CreateStoreOwner(ctx, db.CreateStoreOwnerParams{
		StoreID:      storeID,
		Name:         in.OwnerName,
		Email:        in.Email,
		AvatarUrl:    in.AvatarURL,
		PasswordHash: pwHash,
		GoogleID:     googleID,
	})
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			return db.Employee{}, ErrEmailAlreadyRegistered
		}
		return db.Employee{}, err
	}

	// 6. Tautkan owner_employee_id pada stores.
	if err := qtx.SetStoreOwner(ctx, db.SetStoreOwnerParams{
		ID:              storeID,
		OwnerEmployeeID: pgtype.UUID{Bytes: emp.ID, Valid: true},
	}); err != nil {
		return db.Employee{}, err
	}

	// 7. Catat audit log "toko dibuat".
	afterJSON, _ := json.Marshal(map[string]any{
		"store_id":   storeID,
		"store_name": in.StoreName,
		"owner_name": in.OwnerName,
	})
	if _, err := qtx.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    storeID,
		ActorID:    emp.ID,
		ActorRole:  "owner",
		Action:     "store_created",
		EntityType: "store",
		EntityID:   emp.ID,
		AfterData:  afterJSON,
		Ip:         in.IP,
		UserAgent:  in.UserAgent,
	}); err != nil {
		return db.Employee{}, err
	}

	if err := tx.Commit(ctx); err != nil {
		return db.Employee{}, err
	}
	return emp, nil
}

// RegisterStore membuat toko baru dari token pendaftaran sekali pakai di cookie pos_reg_token.
// POST /auth/register-store.
func (h *Handlers) RegisterStore(w http.ResponseWriter, r *http.Request) {
	if !h.isRegistrationOpen(r.Context()) {
		writeJSON(w, http.StatusNotFound, errorBody{Error: "Pendaftaran toko belum diaktifkan."})
		return
	}
	if r.Method != http.MethodPost {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "Hanya metode POST yang didukung."})
		return
	}

	clientIP := ClientIP(r, h.cfg.TrustedProxies)
	if h.limiter != nil {
		limitIP := h.cfg.RegisterLimitPerHour
		if limitIP <= 0 {
			limitIP = 5
		}
		allowed, rlErr := h.limiter.Allow(r.Context(), "register:ip:"+clientIP, limitIP, time.Hour)
		if rlErr == nil && !allowed {
			log.Printf("security event=auth_rate_limited endpoint=register_store scope=ip ip=%s", clientIP)
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: "Terlalu banyak pendaftaran dari jaringan ini. Coba lagi nanti."})
			return
		}
	}

	c, err := r.Cookie(RegCookieName)
	if err != nil || c.Value == "" || h.regTokens == nil {
		log.Printf("security event=auth_reg_token_rejected reason=missing ip=%s", clientIP)
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Sesi pendaftaran tidak ditemukan. Silakan ulangi login Google."})
		return
	}

	regData, err := h.regTokens.ConsumeRegToken(r.Context(), hashToken(c.Value))
	if err != nil {
		h.clearRegCookie(w)
		log.Printf("security event=auth_reg_token_rejected reason=invalid_or_used ip=%s", clientIP)
		writeJSON(w, http.StatusUnauthorized, errorBody{Error: "Sesi pendaftaran tidak valid atau sudah kedaluwarsa. Silakan ulangi login Google."})
		return
	}

	if !h.isRegistrationAllowed(r.Context(), regData.Email) {
		h.clearRegCookie(w)
		log.Printf("security event=auth_register_rejected reason=not_permitted ip=%s", clientIP)
		writeJSON(w, http.StatusForbidden, errorBody{Error: "Akun belum terdaftar, hubungi pemilik toko"})
		return
	}

	if h.limiter != nil {
		limitEmail := h.cfg.RegisterLimitPerEmail
		if limitEmail <= 0 {
			limitEmail = 3
		}
		allowed, rlErr := h.limiter.Allow(r.Context(), "register:email:"+regData.Email, limitEmail, time.Hour)
		if rlErr == nil && !allowed {
			h.clearRegCookie(w)
			log.Printf("security event=auth_rate_limited endpoint=register_store scope=email ip=%s", clientIP)
			writeJSON(w, http.StatusTooManyRequests, errorBody{Error: "Terlalu banyak percobaan pendaftaran untuk akun ini. Coba lagi nanti."})
			return
		}
	}

	var rawFields map[string]json.RawMessage
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 16<<10)).Decode(&rawFields); err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}
	// Tolak jika klien mencoba mengirim role atau store_id/storeId (hanya ditentukan server).
	for k := range rawFields {
		lk := strings.ToLower(strings.TrimSpace(k))
		if lk == "role" || lk == "store_id" || lk == "storeid" {
			h.clearRegCookie(w)
			log.Printf("security event=auth_register_rejected reason=forbidden_client_field field=%q ip=%s", lk, clientIP)
			writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
			return
		}
	}
	var body struct {
		StoreName string `json:"storeName"`
		OwnerName string `json:"ownerName"`
		Phone     string `json:"phone"`
		Password  string `json:"password"`
	}
	rawJSON, _ := json.Marshal(rawFields)
	if err := json.Unmarshal(rawJSON, &body); err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusBadRequest, errorBody{Error: "Permintaan tidak valid."})
		return
	}

	storeName, err := ValidateStoreName(body.StoreName)
	if err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
		return
	}
	ownerNameRaw := body.OwnerName
	if ownerNameRaw == "" {
		ownerNameRaw = regData.Name
	}
	ownerName, err := ValidateDisplayName(ownerNameRaw, "Nama pemilik")
	if err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
		return
	}
	phone, err := ValidateOptionalPhone(body.Phone)
	if err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
		return
	}

	// K5: Jika pendaftaran lewat verifikasi email, wajib sertakan password valid dan hash di sini.
	// Jalur Google di /daftar tetap tanpa password.
	var passwordHash string
	if regData.AuthMethod == "email" {
		if err := password.Validate(body.Password); err != nil {
			h.clearRegCookie(w)
			writeJSON(w, http.StatusBadRequest, errorBody{Error: err.Error()})
			return
		}
		if h.hasher == nil {
			h.clearRegCookie(w)
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan password belum tersedia."})
			return
		}
		hashed, hErr := h.hasher.Hash(r.Context(), body.Password)
		if errors.Is(hErr, password.ErrBusy) {
			h.clearRegCookie(w)
			writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: "Layanan sedang sibuk. Coba lagi sebentar."})
			return
		}
		if hErr != nil {
			h.clearRegCookie(w)
			writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal memproses password."})
			return
		}
		passwordHash = hashed
	}

	if h.registrar == nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Layanan pendaftaran belum tersedia."})
		return
	}

	emp, err := h.registrar.RegisterStore(r.Context(), RegisterStoreInput{
		StoreName:    storeName,
		OwnerName:    ownerName,
		Email:        regData.Email, // selalu dari token terverifikasi, bukan body request
		Phone:        phone,
		AvatarURL:    regData.AvatarURL,
		GoogleID:     regData.Subject,
		PasswordHash: passwordHash,
		IP:           clientIP,
		UserAgent:    r.UserAgent(),
	})
	if errors.Is(err, ErrEmailAlreadyRegistered) {
		h.clearRegCookie(w)
		log.Printf("security event=auth_register_conflict ip=%s", clientIP)
		writeJSON(w, http.StatusConflict, errorBody{Error: "Email ini sudah terdaftar"})
		return
	}
	if err != nil {
		h.clearRegCookie(w)
		log.Printf("security event=auth_register_failed ip=%s err=%v", clientIP, err)
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Gagal membuat toko. Silakan coba lagi."})
		return
	}

	if err := h.issueSessionCookie(w, r, emp.ID); err != nil {
		h.clearRegCookie(w)
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "Toko berhasil dibuat, tetapi gagal membuat sesi. Silakan login kembali."})
		return
	}
	h.clearRegCookie(w)

	log.Printf("security event=auth_store_created store_id=%d employee_id=%s ip=%s", emp.StoreID, emp.ID, clientIP)

	writeJSON(w, http.StatusCreated, toEmployeeResponse(emp))
}

func (h *Handlers) clearRegCookie(w http.ResponseWriter) {
	http.SetCookie(w, &http.Cookie{
		Name:     RegCookieName,
		Value:    "",
		Path:     "/auth",
		HttpOnly: true,
		SameSite: http.SameSiteStrictMode,
		Secure:   h.cfg.CookieSecure,
		MaxAge:   -1,
	})
}
