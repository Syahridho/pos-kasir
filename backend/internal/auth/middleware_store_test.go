package auth

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/syahridho/pos/internal/db"
)

func TestStoreIDFromContext(t *testing.T) {
	t.Run("tanpa sesi mengembalikan Unauthenticated", func(t *testing.T) {
		var cerr *connect.Error
		if _, err := StoreIDFromContext(context.Background()); !errors.As(err, &cerr) || cerr.Code() != connect.CodeUnauthenticated {
			t.Fatalf("harap Unauthenticated, dapat %v", err)
		}
	})

	t.Run("store_id 0 mengembalikan Unauthenticated", func(t *testing.T) {
		ctx := WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 0, Role: "owner"})
		var cerr *connect.Error
		if _, err := StoreIDFromContext(ctx); !errors.As(err, &cerr) || cerr.Code() != connect.CodeUnauthenticated {
			t.Fatalf("harap Unauthenticated untuk store_id=0, dapat %v", err)
		}
	})

	t.Run("store_id valid dikembalikan", func(t *testing.T) {
		ctx := WithEmployee(context.Background(), db.Employee{ID: uuid.New(), StoreID: 7, Role: "owner"})
		id, err := StoreIDFromContext(ctx)
		if err != nil || id != 7 {
			t.Fatalf("harap store_id=7, dapat id=%d err=%v", id, err)
		}
	})
}

func TestRequireSessionRejectsMissingStoreIDOrInactiveStore(t *testing.T) {
	empID := uuid.New()
	store := &fakeStore{
		byID: map[uuid.UUID]db.Employee{
			empID: {ID: empID, StoreID: 0, Role: "owner", Status: "active", IsActive: true},
		},
	}
	sessions := newFakeSessionManager()
	token := "tok-store-zero"
	_ = sessions.SaveSession(context.Background(), hashToken(token), empID, time.Hour)

	called := false
	mw := RequireSession(store, sessions, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		called = true
		w.WriteHeader(http.StatusOK)
	}))

	req := httptest.NewRequest(http.MethodPost, "/pos.v1.ProductService/ListProducts", nil)
	req.AddCookie(&http.Cookie{Name: CookieName, Value: token})
	rec := httptest.NewRecorder()
	mw.ServeHTTP(rec, req)

	if called || rec.Code != http.StatusUnauthorized {
		t.Fatalf("harap ditolak 401 saat store_id=0, dapat code=%d called=%v", rec.Code, called)
	}

	// Simulasi toko suspended -> GetEmployee mengembalikan pgx.ErrNoRows (karena JOIN stores status='active').
	delete(store.byID, empID)
	rec2 := httptest.NewRecorder()
	mw.ServeHTTP(rec2, req)
	if called || rec2.Code != http.StatusUnauthorized {
		t.Fatalf("harap ditolak 401 saat toko tidak aktif (%v), dapat code=%d", pgx.ErrNoRows, rec2.Code)
	}
}
