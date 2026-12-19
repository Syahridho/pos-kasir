package auth

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/syahridho/pos/internal/db"
)

func TestLoginMethodsLinkingAndSecurity(t *testing.T) {
	store := newMemPasswordStore()
	sessions := newFakePinSessionManager()
	hasher := fastTestHasher()
	pwHash, err := hasher.Hash(context.Background(), "kasir-rahasia-10")
	if err != nil {
		t.Fatalf("hash pw: %v", err)
	}
	pinHash, err := hasher.Hash(context.Background(), "248159")
	if err != nil {
		t.Fatalf("hash pin: %v", err)
	}

	empID := uuid.New()
	store.addEmp(db.GetEmployeeWithStoreByEmailRow{
		ID:           empID,
		StoreID:      1,
		Name:         "Kasir Email",
		Email:        "kasir@toko.id",
		Role:         "cashier",
		IsActive:     true,
		Status:       "active",
		PasswordHash: pgtype.Text{String: pwHash, Valid: true},
		PinHash:      pgtype.Text{String: pinHash, Valid: true},
		InviteMethod: "email",
		StoreStatus:  "active",
	})

	h := NewHandlers(Config{
		ClientID:   "client-id",
		SessionTTL: time.Hour,
	}, store, sessions, &fakeVerifier{
		profiles: map[string]GoogleProfile{
			"google-verified": {
				Subject:   "google-sub-12345",
				Email:     "kasir@toko.id",
				Name:      "Kasir Google",
				AvatarURL: "https://example.com/p.png",
			},
			"google-attacker-sub": {
				Subject: "google-sub-attacker",
				Email:   "kasir@toko.id",
				Name:    "Attacker",
			},
		},
	}, WithPasswordStore(store), WithPasswordHasher(hasher))

	// 1. Login dengan email+password -> hanya ["email"], pinVerified=false, tidak bocor data sensitif.
	pwBody, _ := json.Marshal(map[string]string{
		"email":    "kasir@toko.id",
		"password": "kasir-rahasia-10",
	})
	rec1 := httptest.NewRecorder()
	h.Login(rec1, httptest.NewRequest(http.MethodPost, "/auth/login", bytes.NewReader(pwBody)))
	if rec1.Code != http.StatusOK {
		t.Fatalf("login email status = %d, body = %s", rec1.Code, rec1.Body.String())
	}
	raw1 := rec1.Body.String()
	for _, forbidden := range []string{"passwordHash", "password_hash", "pinHash", "pin_hash", "googleId", "google_id", "google-sub-"} {
		if strings.Contains(raw1, forbidden) {
			t.Fatalf("respons login membocorkan field sensitif %q: %s", forbidden, raw1)
		}
	}
	var resp1 employeeResponse
	if err := json.Unmarshal(rec1.Body.Bytes(), &resp1); err != nil {
		t.Fatalf("decode resp1: %v", err)
	}
	if len(resp1.LoginMethods) != 1 || resp1.LoginMethods[0] != "email" {
		t.Fatalf("LoginMethods email-only = %v, mau [email]", resp1.LoginMethods)
	}
	if resp1.PinVerified {
		t.Fatalf("PIN seharusnya masih pin_pending setelah login email")
	}

	// 2. Karyawan yang sama login pakai Google (email terverifikasi) -> menautkan akun yang sama.
	gBody, _ := json.Marshal(map[string]string{"credential": "google-verified"})
	rec2 := httptest.NewRecorder()
	h.Google(rec2, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(gBody)))
	if rec2.Code != http.StatusOK {
		t.Fatalf("login google link status = %d, body = %s", rec2.Code, rec2.Body.String())
	}
	raw2 := rec2.Body.String()
	for _, forbidden := range []string{"passwordHash", "password_hash", "googleId", "google_id", "google-sub-12345"} {
		if strings.Contains(raw2, forbidden) {
			t.Fatalf("respons google link membocorkan field sensitif %q: %s", forbidden, raw2)
		}
	}
	var resp2 employeeResponse
	if err := json.Unmarshal(rec2.Body.Bytes(), &resp2); err != nil {
		t.Fatalf("decode resp2: %v", err)
	}
	if resp2.ID != empID.String() {
		t.Fatalf("ID berubah = %s, harusnya menautkan ke akun sama %s", resp2.ID, empID)
	}
	if len(resp2.LoginMethods) != 2 || resp2.LoginMethods[0] != "email" || resp2.LoginMethods[1] != "google" {
		t.Fatalf("LoginMethods terhubung keduanya = %v, mau [email google]", resp2.LoginMethods)
	}
	if resp2.PinVerified {
		t.Fatalf("PIN harus tetap berlaku saat login Google pada akun terhubung")
	}

	// 3. Google sub berbeda untuk email yang sama harus ditolak 403.
	attBody, _ := json.Marshal(map[string]string{"credential": "google-attacker-sub"})
	recAtt := httptest.NewRecorder()
	h.Google(recAtt, httptest.NewRequest(http.MethodPost, "/auth/google", bytes.NewReader(attBody)))
	if recAtt.Code != http.StatusForbidden {
		t.Fatalf("sub Google berbeda harusnya 403, dapat %d (%s)", recAtt.Code, recAtt.Body.String())
	}

	// 4. Token Google tidak terverifikasi ditolak oleh profileFromClaims.
	if _, err := profileFromClaims(map[string]any{
		"sub":            "sub-x",
		"email":          "kasir@toko.id",
		"email_verified": false,
	}); err == nil {
		t.Fatalf("email Google yang belum terverifikasi harus ditolak")
	}
}
