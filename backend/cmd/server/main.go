package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"strings"
	"syscall"
	"time"

	"connectrpc.com/connect"
	connectcors "connectrpc.com/cors"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"github.com/rs/cors"
	"golang.org/x/net/http2"
	"golang.org/x/net/http2/h2c"

	"github.com/syahridho/pos/gen/pos/v1/posv1connect"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/discount"
	"github.com/syahridho/pos/internal/employee"
	"github.com/syahridho/pos/internal/envcfg"
	"github.com/syahridho/pos/internal/mailer"
	"github.com/syahridho/pos/internal/password"
	"github.com/syahridho/pos/internal/paymentproof"
	"github.com/syahridho/pos/internal/platformadmin"
	"github.com/syahridho/pos/internal/product"
	"github.com/syahridho/pos/internal/report"
	"github.com/syahridho/pos/internal/sale"
	"github.com/syahridho/pos/internal/salesmonitor"
	"github.com/syahridho/pos/internal/shift"
	"github.com/syahridho/pos/internal/upload"
	"github.com/syahridho/pos/internal/workschedule"
)

const uploadDir = "uploads"

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	// Untuk lokal tanpa Docker: baca ../.env di root proyek (env proses tetap menang).
	if wd, err := os.Getwd(); err == nil {
		if _, loadErr := envcfg.LoadRootEnv(wd); loadErr != nil {
			log.Printf("peringatan memuat .env root: %v", loadErr)
		}
	}

	if err := envcfg.ValidateRequiredEnv(os.Getenv); err != nil {
		log.Fatal(err)
	}

	clientID := strings.TrimSpace(os.Getenv("GOOGLE_CLIENT_ID"))
	origins := envList("ALLOWED_ORIGINS", nil)
	trustedProxies, err := auth.ParseTrustedProxies(envList("TRUSTED_PROXIES", nil))
	if err != nil {
		log.Fatal(err)
	}
	appEnv := envString("APP_ENV", "development")
	appBaseURL := envString("APP_BASE_URL", "http://localhost:5173")
	smtpCfg := mailer.SMTPConfig{
		Host:           strings.TrimSpace(os.Getenv("SMTP_HOST")),
		Port:           int(envInt64("SMTP_PORT", 587)),
		Username:       strings.TrimSpace(os.Getenv("SMTP_USER")),
		Password:       os.Getenv("SMTP_PASS"),
		From:           strings.TrimSpace(os.Getenv("SMTP_FROM")),
		AppBaseURL:     appBaseURL,
		AppEnv:         appEnv,
		ConnectTimeout: 10 * time.Second,
		TotalTimeout:   10 * time.Second,
	}
	authCfg := auth.Config{
		ClientID:              clientID,
		SessionTTL:            envHours("SESSION_TTL_HOURS", 24),
		CookieSecure:          envBool("COOKIE_SECURE", false),
		AllowedOrigins:        origins,
		RegistrationEnabled:   envBool("REGISTRATION_ENABLED", false),
		RegistrationAllowlist: auth.ParseEmailAllowlist(envList("REGISTRATION_ALLOWLIST", nil)),
		TrustedProxies:        trustedProxies,
		LoginLimitPerMin:      int(envInt64("LOGIN_RATE_LIMIT_PER_MIN", 10)),
		LoginIPLimitPerMin:    int(envInt64("LOGIN_IP_RATE_LIMIT_PER_MIN", 30)),
		RegisterLimitPerHour:  int(envInt64("REGISTER_RATE_LIMIT_PER_HOUR", 5)),
		RegisterLimitPerEmail: int(envInt64("REGISTER_RATE_LIMIT_PER_EMAIL", 3)),
		ForgotLimitPerHour:    int(envInt64("FORGOT_RATE_LIMIT_PER_HOUR", 5)),
		MailLimitPerEmailHour: int(envInt64("MAIL_RATE_LIMIT_PER_EMAIL_HOUR", 3)),
		MailCooldownSec:       int(envInt64("MAIL_COOLDOWN_SECONDS", 60)),
		MailLimitPerIPHour:    int(envInt64("MAIL_RATE_LIMIT_PER_IP_HOUR", 10)),
		HashConcurrency:       int(envInt64("AUTH_HASH_CONCURRENCY", password.DefaultConcurrency)),
		AppBaseURL:            appBaseURL,
		PasswordAuthEnabled:   true,
		SMTP:                  smtpCfg,
	}
	if err := auth.ValidateProductionConfig(appEnv, authCfg); err != nil {
		log.Fatal(err)
	}

	dsn := strings.TrimSpace(os.Getenv("DATABASE_URL"))

	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		log.Fatal(err)
	}
	defer pool.Close()

	if err := pool.Ping(ctx); err != nil {
		log.Fatal("database tidak terhubung: ", err)
	}

	queries := db.New(pool)

	if err := auth.BootstrapOwner(ctx, queries, os.Getenv("OWNER_EMAIL")); err != nil {
		log.Fatal("gagal menyiapkan owner: ", err)
	}

	redisAddr := strings.TrimSpace(os.Getenv("REDIS_ADDR"))
	redisClient := redis.NewClient(&redis.Options{
		Addr:         redisAddr,
		Password:     os.Getenv("REDIS_PASSWORD"),
		PoolSize:     int(envInt64("REDIS_POOL_SIZE", 20)),
		ReadTimeout:  envDuration("REDIS_READ_TIMEOUT", 3*time.Second),
		WriteTimeout: envDuration("REDIS_WRITE_TIMEOUT", 3*time.Second),
	})
	defer redisClient.Close()
	if err := redisClient.Ping(ctx).Err(); err != nil {
		log.Fatal("redis tidak terhubung: ", err)
	}

	sessions := auth.NewRedisSessionManager(redisClient)
	adminSessions := platformadmin.NewRedisAdminSessionManager(redisClient)
	rateLimiter := auth.NewRedisRateLimiter(redisClient)
	loginGuard := auth.NewRedisLoginGuard(redisClient)
	pwHasher := password.NewHasher(authCfg.HashConcurrency, password.DefaultParams())
	if err := platformadmin.BootstrapPlatformAdmin(
		ctx,
		queries,
		pwHasher,
		os.Getenv("PLATFORM_ADMIN_EMAIL"),
		os.Getenv("PLATFORM_ADMIN_PASSWORD"),
		os.Getenv("PLATFORM_ADMIN_NAME"),
	); err != nil {
		log.Fatal("gagal menyiapkan platform admin: ", err)
	}
	regPolicy := platformadmin.NewDBRegistrationPolicyProvider(
		queries,
		authCfg.RegistrationEnabled,
		authCfg.RegistrationAllowlist,
	)
	var baseMailer mailer.Mailer = mailer.NoopMailer{}
	if smtpCfg.Host != "" {
		baseMailer = mailer.NewSMTPMailer(smtpCfg)
	}
	asyncMailer := mailer.NewAsyncMailer(baseMailer, 2, 64, 15*time.Second)
	defer asyncMailer.Close()

	// K10: Pembersihan harian token kedaluwarsa/terpakai di auth_tokens.
	go func() {
		if _, err := queries.DeleteExpiredOrUsedAuthTokens(ctx); err != nil {
			log.Printf("peringatan cleanup auth_tokens awal: %v", err)
		}
		ticker := time.NewTicker(24 * time.Hour)
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				if _, err := queries.DeleteExpiredOrUsedAuthTokens(ctx); err != nil {
					log.Printf("peringatan cleanup auth_tokens harian: %v", err)
				}
			}
		}
	}()

	salesBus := salesmonitor.NewRedisBus(redisClient)
	if removed, err := salesBus.CleanupLegacyGlobalKeys(ctx); err != nil {
		log.Printf("peringatan cleanup key redis lama: %v", err)
	} else if removed > 0 {
		log.Printf("cleanup redis: menghapus %d key ringkasan lama tanpa store_id", removed)
	}
	googleVerifier := auth.NewGoogleVerifier(clientID)
	pinRateLimiter := auth.NewRedisPinRateLimiter(redisClient)
	authHandlers := auth.NewHandlers(
		authCfg,
		queries,
		sessions,
		googleVerifier,
		auth.WithRegTokenStore(auth.NewRedisRegTokenStore(redisClient)),
		auth.WithStoreRegistrar(auth.NewPGStoreRegistrar(pool, queries)),
		auth.WithRateLimiter(rateLimiter),
		auth.WithPasswordStore(queries),
		auth.WithPasswordHasher(pwHasher),
		auth.WithMailer(asyncMailer),
		auth.WithLoginGuard(loginGuard),
		auth.WithRegistrationPolicy(regPolicy),
	)

	adminHandlers := platformadmin.NewHandlers(
		platformadmin.Config{
			SessionTTL:     platformadmin.DefaultAdminTTL,
			CookieSecure:   authCfg.CookieSecure,
			TrustedProxies: trustedProxies,
			UploadDir:      uploadDir,
			SMTPConfigured: smtpCfg.Host != "",
			FallbackRegOn:  authCfg.RegistrationEnabled,
			FallbackAllow:  strings.TrimSpace(os.Getenv("REGISTRATION_ALLOWLIST")),
		},
		queries,
		adminSessions,
		sessions,
		pwHasher,
		loginGuard,
		platformadmin.HealthChecker{
			PingDB:    func(c context.Context) error { return pool.Ping(c) },
			PingRedis: func(c context.Context) error { return redisClient.Ping(c).Err() },
			RedisMemInfo: func(c context.Context) string {
				info, err := redisClient.Info(c, "memory").Result()
				if err != nil {
					return ""
				}
				for _, line := range strings.Split(info, "\n") {
					if strings.HasPrefix(line, "used_memory_human:") {
						return strings.TrimSpace(strings.TrimPrefix(line, "used_memory_human:"))
					}
				}
				return ""
			},
		},
	)

	proofDir := envString("PROOF_STORAGE_DIR", "uploads/proofs")
	proofMaxBytes := envInt64("PROOF_MAX_BYTES", 1<<20)
	proofURLTTL := envDuration("PROOF_URL_TTL", 5*time.Minute)
	publicBaseURL := envString("PUBLIC_BASE_URL", "")
	proofStorage, err := paymentproof.NewLocalProofStorage(proofDir)
	if err != nil {
		log.Fatal("gagal menyiapkan penyimpanan bukti pembayaran: ", err)
	}
	proofTokens := paymentproof.NewRedisTokenStore(redisClient)
	proofSvc := paymentproof.NewService(pool, queries, proofStorage, proofTokens, rateLimiter, salesBus, paymentproof.Config{
		MaxBytes:      proofMaxBytes,
		URLTTL:        proofURLTTL,
		PublicBaseURL: publicBaseURL,
	})
	proofSvc.StartCleanupWorker(ctx)

	// Endpoint publik: healthcheck, login, dan file gambar. Preflight CORS ditangani withCORS.
	open := http.NewServeMux()
	open.HandleFunc("GET /healthz", newHealthHandler(
		func(c context.Context) error { return pool.Ping(c) },
		func(c context.Context) error { return redisClient.Ping(c).Err() },
	))
	open.HandleFunc("GET /auth/registration-status", authHandlers.RegistrationStatus)
	open.Handle("POST /auth/google", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.Google)))
	open.Handle("POST /auth/login", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.Login)))
	open.Handle("POST /auth/register-email", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.RegisterEmail)))
	open.Handle("POST /auth/verify-email", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.VerifyEmail)))
	open.Handle("POST /auth/forgot-password", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.ForgotPassword)))
	open.Handle("POST /auth/set-password", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.SetPassword)))
	open.Handle("POST /auth/register-store", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.RegisterStore)))
	open.Handle("GET /auth/me", auth.RequireSession(queries, sessions, http.HandlerFunc(authHandlers.Me)))

	// Platform Admin API (terpisah total dari sesi karyawan toko; memakai cookie pos_admin_session).
	open.Handle("POST /api/admin/auth/login", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.Login)))
	open.Handle("POST /api/admin/auth/logout", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.Logout)))
	adminMux := http.NewServeMux()
	adminMux.HandleFunc("GET /api/admin/auth/me", adminHandlers.Me)
	adminMux.HandleFunc("GET /api/admin/overview", adminHandlers.Overview)
	adminMux.HandleFunc("GET /api/admin/stores", adminHandlers.ListStores)
	adminMux.HandleFunc("GET /api/admin/stores/{id}", adminHandlers.GetStoreDetail)
	adminMux.Handle("POST /api/admin/stores/{id}/suspend", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.SuspendStore)))
	adminMux.Handle("POST /api/admin/stores/{id}/activate", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.ActivateStore)))
	adminMux.Handle("POST /api/admin/stores/{id}/revoke-sessions", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.RevokeStoreSessions)))
	adminMux.HandleFunc("GET /api/admin/settings/registration", adminHandlers.GetRegistrationSettings)
	adminMux.Handle("PUT /api/admin/settings/registration", auth.CheckAuthCSRF(origins, http.HandlerFunc(adminHandlers.UpdateRegistrationSettings)))
	adminMux.HandleFunc("GET /api/admin/audit-logs", adminHandlers.ListAuditLogs)
	adminMux.HandleFunc("GET /api/admin/system-health", adminHandlers.SystemHealth)
	open.Handle("/api/admin/", adminHandlers.RequireAdmin(adminMux))
	// Gambar produk publik (lama /uploads/<uuid>.ext dan baru /uploads/{store_id}/<uuid>.ext).
	// Folder sensitif (/uploads/attachments/ dan /uploads/proofs/) diblokir dari handler publik.
	open.Handle("/uploads/", upload.NewPublicProductImageHandler(uploadDir))
	open.Handle("/uploads/attachments/", auth.RequireSession(queries, sessions, auth.RequirePinVerifiedHTTP(upload.NewAttachmentServeHandler(uploadDir, queries))))
	open.Handle("/proofs/", paymentproof.NewHTTPHandler(queries, proofStorage, proofTokens))

	// Semua RPC dan POST /upload wajib sesi valid + RBAC interceptor.
	interceptors := connect.WithInterceptors(auth.NewRBACInterceptor())
	protected := http.NewServeMux()
	path, handler := posv1connect.NewProductServiceHandler(product.NewService(queries, product.WithPool(pool)), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewSaleServiceHandler(sale.NewService(pool, queries, sale.WithPublisher(salesBus), sale.WithRateLimiter(rateLimiter)), interceptors)
	protected.Handle(path, handler)
	empSvc := employee.NewService(
		queries,
		sessions,
		rateLimiter,
		employee.WithInviteMail(employee.InviteMailConfig{
			Mailer:                asyncMailer,
			TokenStore:            queries,
			AppBaseURL:            appBaseURL,
			TrustedProxies:        trustedProxies,
			MailLimitPerEmailHour: authCfg.MailLimitPerEmailHour,
			MailCooldownSec:       authCfg.MailCooldownSec,
			MailLimitPerIPHour:    authCfg.MailLimitPerIPHour,
		}),
		employee.WithPinConfig(employee.PinConfig{
			Store:       queries,
			Hasher:      pwHasher,
			PinLimiter:  pinRateLimiter,
			PinSessions: sessions,
			Verifier:    googleVerifier,
		}),
		employee.WithPasswordResetConfig(employee.PasswordResetConfig{
			Store:  queries,
			Hasher: pwHasher,
		}),
	)
	path, handler = posv1connect.NewEmployeeServiceHandler(empSvc, interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewSalesMonitorServiceHandler(salesmonitor.NewService(queries, salesBus), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewDiscountServiceHandler(discount.NewService(queries, pool), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewReportServiceHandler(report.NewService(queries), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewShiftServiceHandler(shift.NewService(pool, queries), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewWorkScheduleServiceHandler(workschedule.NewService(pool, queries), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewPaymentProofServiceHandler(proofSvc, interceptors, connect.WithReadMaxBytes(2<<20))
	protected.Handle(path, handler)
	protected.Handle("POST /upload", auth.RequirePinVerifiedHTTP(upload.NewHandler(uploadDir)))
	protected.Handle("POST /work/upload-attachment", auth.RequirePinVerifiedHTTP(upload.NewAttachmentHandler(uploadDir)))
	protected.Handle("/auth/logout", auth.CheckAuthCSRF(origins, http.HandlerFunc(authHandlers.Logout)))
	protected.Handle("POST /auth/change-password", auth.CheckAuthCSRF(origins, auth.RequirePinVerifiedHTTP(http.HandlerFunc(authHandlers.ChangePassword))))
	protected.Handle("POST /auth/employees/{id}/resend-invite", auth.CheckAuthCSRF(origins, auth.RequirePinVerifiedHTTP(http.HandlerFunc(empSvc.ResendInviteHandler))))

	open.Handle("/", auth.RequireSession(queries, sessions, protected))

	root := withSecurityHeaders(
		authCfg.CookieSecure,
		withCORS(
			origins,
			auth.CheckOrigin(
				origins,
				withMaxBodyBytes(
					defaultMaxBodyBytes,
					uploadMaxBodyBytes,
					withWriteDeadline(30*time.Second, open),
				),
			),
		),
	)

	port := envString("PORT", "8080")
	srv := &http.Server{
		Addr:              ":" + port,
		Handler:           h2c.NewHandler(root, &http2.Server{}),
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		// WriteTimeout di level server dibiarkan 0 agar stream pantau penjualan tidak terputus;
		// route non-stream dibatasi oleh withWriteDeadline(30s).
		WriteTimeout: 0,
		IdleTimeout:  120 * time.Second,
	}

	sigCtx, stop := signal.NotifyContext(ctx, os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		log.Printf("server jalan di :%s", port)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("server berhenti dengan error: %v", err)
		}
	}()

	<-sigCtx.Done()
	log.Println("menerima sinyal berhenti, menutup server dengan aman...")
	shutdownCtx, shutdownCancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer shutdownCancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		log.Printf("error saat shutdown server: %v", err)
	}
}

func withCORS(origins []string, h http.Handler) http.Handler {
	c := cors.New(cors.Options{
		AllowedOrigins:   origins,
		AllowCredentials: true,
		AllowedMethods:   []string{http.MethodGet, http.MethodPost, http.MethodOptions},
		AllowedHeaders:   append(connectcors.AllowedHeaders(), "Content-Type"),
		ExposedHeaders:   connectcors.ExposedHeaders(),
		MaxAge:           7200,
	})
	return c.Handler(h)
}

func envHours(key string, fallback int) time.Duration {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return time.Duration(fallback) * time.Hour
	}
	n, err := strconv.Atoi(v)
	if err != nil || n <= 0 {
		log.Fatalf("%s harus angka jam > 0, dapat %q", key, v)
	}
	return time.Duration(n) * time.Hour
}

func envBool(key string, fallback bool) bool {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return fallback
	}
	b, err := strconv.ParseBool(v)
	if err != nil {
		log.Fatalf("%s harus true/false, dapat %q", key, v)
	}
	return b
}

func envList(key string, fallback []string) []string {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return fallback
	}
	var out []string
	for _, part := range strings.Split(v, ",") {
		if p := strings.TrimSpace(part); p != "" {
			out = append(out, p)
		}
	}
	if len(out) == 0 {
		return fallback
	}
	return out
}

func envString(key, fallback string) string {
	if v := strings.TrimSpace(os.Getenv(key)); v != "" {
		return v
	}
	return fallback
}

func envInt64(key string, fallback int64) int64 {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return fallback
	}
	n, err := strconv.ParseInt(v, 10, 64)
	if err != nil || n <= 0 {
		log.Fatalf("%s harus angka > 0, dapat %q", key, v)
	}
	return n
}

func envDuration(key string, fallback time.Duration) time.Duration {
	v := strings.TrimSpace(os.Getenv(key))
	if v == "" {
		return fallback
	}
	d, err := time.ParseDuration(v)
	if err != nil || d <= 0 {
		log.Fatalf("%s harus durasi valid (mis. 5m), dapat %q", key, v)
	}
	return d
}
