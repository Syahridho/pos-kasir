package main

import (
	"context"
	"log"
	"net/http"
	"os"

	connectcors "connectrpc.com/cors"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/rs/cors"
	"golang.org/x/net/http2"
	"golang.org/x/net/http2/h2c"

	"github.com/syahridho/pos/gen/pos/v1/posv1connect"
	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/product"
	"github.com/syahridho/pos/internal/sale"
	"github.com/syahridho/pos/internal/upload"
)

const uploadDir = "uploads"

func main() {
	ctx := context.Background()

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

	mux := http.NewServeMux()
	path, handler := posv1connect.NewProductServiceHandler(product.NewService(queries))
	mux.Handle(path, handler)

	path, handler = posv1connect.NewSaleServiceHandler(sale.NewService(pool, queries))
	mux.Handle(path, handler)

	mux.Handle("POST /upload", upload.NewHandler(uploadDir))
	mux.Handle("/uploads/", http.StripPrefix("/uploads/", http.FileServer(http.Dir(uploadDir))))

	log.Println("server jalan di :8080")
	log.Fatal(http.ListenAndServe(":8080", h2c.NewHandler(withCORS(mux), &http2.Server{})))
}

func withCORS(h http.Handler) http.Handler {
	c := cors.New(cors.Options{
		AllowedOrigins: []string{"http://localhost:5173", "http://127.0.0.1:5173"},
		AllowedMethods: []string{http.MethodGet, http.MethodPost, http.MethodOptions},
		AllowedHeaders: connectcors.AllowedHeaders(),
		ExposedHeaders: connectcors.ExposedHeaders(),
		MaxAge:         7200,
	})
	return c.Handler(h)
}