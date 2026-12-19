package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

func TestLoginCreatedPasswordEnforcesMustChangeAndPin(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakePinSessionManager()
	hasher := fastTestHasher()

	initialPw := "KasirBaru88"
	pwHash, err := hasher.Hash(context.Background(), initialPw)
	if err != nil {
		t.Fatalf("hash initial pw: %v", err)
	}
	pinHash, err := hasher.Hash(context.Background(), "248159")
	if err != nil {
		t.Fatalf("hash pin: %v", err)
	}

	empID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID:                 empID,
		StoreID:            1,
		Name:               "Kasir Baru",
		Email:              "kasir.baru@toko.id",
		Role:               "cashier",
		IsActive:           true,
		Status:             "active",
		PasswordHash:       pgtype.Text{String: pwHash, Valid: true},
		PinHash:            pgtype.Text{String: pinHash, Valid: true},
		InviteMethod:       "email",
		MustChangePassword: true,
		StoreStatus:        "active",
	})

	h := NewHandlers(Config{
		ClientID:   "client-id",
		SessionTTL: time.Hour,
	}, store, sessions, nil, WithPasswordStore(store), WithPasswordHasher(hasher))

	// 1. Login dengan password yang dibuat owner berhasil, menandai mustChangePassword=true dan PIN tetap pin_pending.
	body, _ := json.Marshal(map[string]string{
		"email":    "kasir.baru@toko.id",
		"password": initialPw,
	})
	rec := httptest.NewRecorder()
	h.Login(rec, httptest.NewRequest(http.MethodPost, "/auth/login", bytes.NewReader(body)))
	if rec.Code != http.StatusOK {
		t.Fatalf("login status = %d, body = %s", rec.Code, rec.Body.String())
	}
	var loginResp employeeResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &loginResp); err != nil {
		t.Fatalf("decode loginResp: %v", err)
	}
	if !loginResp.MustChangePassword {
		t.Fatalf("mustChangePassword harus true saat login pertama")
	}
	if loginResp.PinVerified {
		t.Fatalf("PIN harus tetap belum terverifikasi (pinVerified=false)")
	}

	// 2. Karyawan mengganti password lewat ChangePassword -> mustChangePassword menjadi false.
	empRec, _ := store.GetEmployee(context.Background(), empID)
	pwChangeBody, _ := json.Marshal(map[string]string{
		"currentPassword": initialPw,
		"newPassword":     "PasswordPermanen2026",
	})
	reqCh := httptest.NewRequest(http.MethodPost, "/auth/change-password", bytes.NewReader(pwChangeBody))
	reqCh = reqCh.WithContext(WithEmployee(reqCh.Context(), empRec))
	recCh := httptest.NewRecorder()
	h.ChangePassword(recCh, reqCh)
	if recCh.Code != http.StatusOK {
		t.Fatalf("change-password status = %d, body = %s", recCh.Code, recCh.Body.String())
	}

	afterEmp, _ := store.GetEmployee(context.Background(), empID)
	if afterEmp.MustChangePassword {
		t.Fatalf("mustChangePassword harus menjadi false setelah ChangePassword berhasil")
	}
}
