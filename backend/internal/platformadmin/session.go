package platformadmin

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"log"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/redis/go-redis/v9"

	"github.com/syahridho/pos/internal/db"
	"github.com/syahridho/pos/internal/password"
)

const (
	AdminCookieName = "pos_admin_session"
	DefaultAdminTTL = 8 * time.Hour
)

// AdminSessionManager mengelola sesi Platform Admin dengan prefix Redis terpisah total dari sesi kasir.
type AdminSessionManager interface {
	SaveAdminSession(ctx context.Context, tokenHash string, adminID uuid.UUID, ttl time.Duration) error
	GetAdminSessionID(ctx context.Context, tokenHash string) (uuid.UUID, error)
	DeleteAdminSession(ctx context.Context, tokenHash string) error
}

type RedisAdminSessionManager struct {
	client *redis.Client
}

func NewRedisAdminSessionManager(client *redis.Client) *RedisAdminSessionManager {
	return &RedisAdminSessionManager{client: client}
}

func adminSessionKey(tokenHash string) string {
	return "pos:admin_session:" + tokenHash
}

func (m *RedisAdminSessionManager) SaveAdminSession(ctx context.Context, tokenHash string, adminID uuid.UUID, ttl time.Duration) error {
	return m.client.Set(ctx, adminSessionKey(tokenHash), adminID.String(), ttl).Err()
}

func (m *RedisAdminSessionManager) GetAdminSessionID(ctx context.Context, tokenHash string) (uuid.UUID, error) {
	val, err := m.client.Get(ctx, adminSessionKey(tokenHash)).Result()
	if err != nil {
		return uuid.Nil, err
	}
	return uuid.Parse(val)
}

func (m *RedisAdminSessionManager) DeleteAdminSession(ctx context.Context, tokenHash string) error {
	return m.client.Del(ctx, adminSessionKey(tokenHash)).Err()
}

type BootstrapStore interface {
	GetPlatformAdminByEmail(ctx context.Context, email string) (db.PlatformAdmin, error)
	UpsertBootstrapPlatformAdmin(ctx context.Context, arg db.UpsertBootstrapPlatformAdminParams) (db.PlatformAdmin, error)
}

// BootstrapPlatformAdmin menyiapkan akun Platform Admin dari environment variable
// (PLATFORM_ADMIN_EMAIL + PLATFORM_ADMIN_PASSWORD). Jika kosong, dilewati tanpa error.
func BootstrapPlatformAdmin(
	ctx context.Context,
	store BootstrapStore,
	hasher *password.Hasher,
	rawEmail, rawPassword, rawName string,
) error {
	email := strings.ToLower(strings.TrimSpace(rawEmail))
	if email == "" && rawPassword == "" {
		return nil
	}
	if email == "" || rawPassword == "" {
		return errors.New("PLATFORM_ADMIN_EMAIL dan PLATFORM_ADMIN_PASSWORD harus diisi keduanya")
	}
	if err := password.Validate(rawPassword); err != nil {
		return fmt.Errorf("PLATFORM_ADMIN_PASSWORD tidak memenuhi syarat: %w", err)
	}
	name := strings.TrimSpace(rawName)
	if name == "" {
		name = "Admin Platform"
	}

	// Jika sudah ada dengan password yang sama, jangan hash ulang agar startup cepat.
	if existing, err := store.GetPlatformAdminByEmail(ctx, email); err == nil {
		if ok, _ := hasher.Verify(ctx, rawPassword, existing.PasswordHash); ok && existing.IsActive && existing.Name == name {
			return nil
		}
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return err
	}

	hashed, err := hasher.Hash(ctx, rawPassword)
	if err != nil {
		return err
	}
	if _, err := store.UpsertBootstrapPlatformAdmin(ctx, db.UpsertBootstrapPlatformAdminParams{
		Column1:      email,
		Name:         name,
		PasswordHash: hashed,
	}); err != nil {
		return err
	}
	log.Printf("platform_admin: akun admin bootstrap siap (%s)", email)
	return nil
}

func newAdminToken() (string, error) {
	b := make([]byte, 32)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return base64.RawURLEncoding.EncodeToString(b), nil
}

func hashAdminToken(tok string) string {
	sum := sha256.Sum256([]byte(tok))
	return hex.EncodeToString(sum[:])
}
