package auth

import (
	"errors"
	"fmt"
	"strings"

	"github.com/syahridho/pos/internal/mailer"
)

// ValidateProductionConfig memastikan konfigurasi berbahaya langsung menggagalkan
// startup di mode produksi (APP_ENV=production).
func ValidateProductionConfig(appEnv string, cfg Config) error {
	env := strings.ToLower(strings.TrimSpace(appEnv))
	if env != "production" && env != "prod" {
		return nil
	}

	if !cfg.CookieSecure {
		if cfg.RegistrationEnabled {
			return errors.New("konfigurasi tidak aman: COOKIE_SECURE=false dilarang saat REGISTRATION_ENABLED=true di mode produksi")
		}
		return errors.New("konfigurasi tidak aman: COOKIE_SECURE harus true di mode produksi (HTTPS)")
	}

	if len(cfg.AllowedOrigins) == 0 {
		return errors.New("konfigurasi tidak aman: ALLOWED_ORIGINS wajib diisi di mode produksi")
	}

	for _, origin := range cfg.AllowedOrigins {
		o := strings.TrimSpace(origin)
		if o == "" {
			continue
		}
		if o == "*" {
			return errors.New("konfigurasi tidak aman: ALLOWED_ORIGINS tidak boleh wildcard (*) di mode produksi")
		}
		if !strings.HasPrefix(strings.ToLower(o), "https://") {
			return fmt.Errorf("konfigurasi tidak aman: ALLOWED_ORIGINS %q wajib memakai https:// di mode produksi", o)
		}
	}

	// K8: Jika fitur email/password aktif di produksi, SMTP dan APP_BASE_URL (https) wajib diisi.
	if err := mailer.ValidateProductionSMTP(appEnv, cfg.PasswordAuthEnabled, cfg.SMTP); err != nil {
		return err
	}

	return nil
}
