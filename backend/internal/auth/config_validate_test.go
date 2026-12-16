package auth

import (
	"strings"
	"testing"
)

func TestValidateProductionConfig(t *testing.T) {
	// Mode development tidak diblokir walau CookieSecure=false.
	if err := ValidateProductionConfig("development", Config{
		CookieSecure:        false,
		RegistrationEnabled: true,
		AllowedOrigins:      []string{"http://localhost:5173"},
	}); err != nil {
		t.Fatalf("development seharusnya lolos, dapat: %v", err)
	}

	// Mode produksi dengan COOKIE_SECURE=false & REGISTRATION_ENABLED=true wajib gagal.
	err := ValidateProductionConfig("production", Config{
		CookieSecure:        false,
		RegistrationEnabled: true,
		AllowedOrigins:      []string{"https://kasir.example.com"},
	})
	if err == nil || !strings.Contains(err.Error(), "COOKIE_SECURE=false") {
		t.Fatalf("seharusnya menolak COOKIE_SECURE=false di produksi, dapat: %v", err)
	}

	// Mode produksi dengan ALLOWED_ORIGINS kosong atau http:// wajib gagal.
	if err := ValidateProductionConfig("production", Config{
		CookieSecure:   true,
		AllowedOrigins: nil,
	}); err == nil {
		t.Fatal("seharusnya menolak ALLOWED_ORIGINS kosong di produksi")
	}
	if err := ValidateProductionConfig("production", Config{
		CookieSecure:   true,
		AllowedOrigins: []string{"http://kasir.example.com"},
	}); err == nil {
		t.Fatal("seharusnya menolak origin http:// di produksi")
	}

	// Mode produksi valid -> lolos.
	if err := ValidateProductionConfig("production", Config{
		CookieSecure:        true,
		RegistrationEnabled: false,
		AllowedOrigins:      []string{"https://kasir.example.com"},
	}); err != nil {
		t.Fatalf("konfigurasi produksi valid seharusnya lolos, dapat: %v", err)
	}
}
