package main

import (
	"context"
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
	"github.com/joho/godotenv"
	"github.com/redis/go-redis/v9"
	"github.com/rs/cors"
	"golang.org/x/net/http2"
	"golang.org/x/net/http2/h2c"

	"github.com/syahridho/pos/gen/pos/v1/posv1connect"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/discount"
	"github.com/syahridho/pos/internal/employee"
	"github.com/syahridho/pos/internal/paymentproof"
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

	// Untuk dev: backend/.env. Di production, isi environment langsung.
	_ = godotenv.Load(".env")

	clientID := os.Getenv("GOOGLE_CLIENT_ID")
	if clientID == "" {
		log.Fatal("GOOGLE_CLIENT_ID wajib diisi (client ID Google Identity Services).")
	}
	origins := envList("ALLOWED_ORIGINS", []string{"http://localhost:5173", "http://127.0.0.1:5173"})
	authCfg := auth.Config{
		ClientID:       clientID,
		SessionTTL:     envHours("SESSION_TTL_HOURS", 24),
		CookieSecure:   envBool("COOKIE_SECURE", false),
		AllowedOrigins: origins,
	}

	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://pos:pos123@localhost:5432/pos?sslmode=disable"
	}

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

	redisAddr := os.Getenv("REDIS_ADDR")
	if redisAddr == "" {
		redisAddr = "localhost:6379"
	}
	redisClient := redis.NewClient(&redis.Options{Addr: redisAddr})
	defer redisClient.Close()
	if err := redisClient.Ping(ctx).Err(); err != nil {
		log.Fatal("redis tidak terhubung: ", err)
	}

	sessions := auth.NewRedisSessionManager(redisClient)
	rateLimiter := auth.NewRedisRateLimiter(redisClient)
	salesBus := salesmonitor.NewRedisBus(redisClient)
	authHandlers := auth.NewHandlers(authCfg, queries, sessions, auth.NewGoogleVerifier(clientID))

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
	open.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.Header().Set("Cache-Control", "no-store")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte(`{"status":"ok"}`))
	})
	open.Handle("POST /auth/google", auth.LimitLogins(10, time.Minute, http.HandlerFunc(authHandlers.Google)))
	open.Handle("/uploads/", http.StripPrefix("/uploads/", http.FileServer(http.Dir(uploadDir))))
	open.Handle("/proofs/", paymentproof.NewHTTPHandler(queries, proofStorage, proofTokens))

	// Semua RPC dan POST /upload wajib sesi valid + RBAC interceptor.
	interceptors := connect.WithInterceptors(auth.NewRBACInterceptor())
	protected := http.NewServeMux()
	path, handler := posv1connect.NewProductServiceHandler(product.NewService(queries, product.WithPool(pool)), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewSaleServiceHandler(sale.NewService(pool, queries, sale.WithPublisher(salesBus), sale.WithRateLimiter(rateLimiter)), interceptors)
	protected.Handle(path, handler)
	path, handler = posv1connect.NewEmployeeServiceHandler(employee.NewService(queries, sessions, rateLimiter), interceptors)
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
	protected.Handle("POST /upload", upload.NewHandler(uploadDir))
	protected.Handle("POST /work/upload-attachment", upload.NewAttachmentHandler(uploadDir))
	protected.Handle("/auth/logout", http.HandlerFunc(authHandlers.Logout))

	open.Handle("/", auth.RequireSession(queries, sessions, protected))

	root := withCORS(origins, auth.CheckOrigin(origins, open))

	log.Println("server jalan di :8080")
	log.Fatal(http.ListenAndServe(":8080", h2c.NewHandler(root, &http2.Server{})))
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
