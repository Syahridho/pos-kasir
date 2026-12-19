package auth

import (
	"context"
	"encoding/json"
	"errors"
	"time"

	"github.com/redis/go-redis/v9"
)

const (
	RegCookieName = "pos_reg_token"
	RegTokenTTL   = 15 * time.Minute
)

// ErrRegTokenInvalid dikembalikan bila token pendaftaran tidak ditemukan, kedaluwarsa, atau sudah dipakai.
var ErrRegTokenInvalid = errors.New("token pendaftaran tidak valid atau sudah kedaluwarsa")

// RegTokenData adalah payload terverifikasi (Google atau verifikasi email) yang disimpan sementara di Redis untuk pendaftaran toko.
type RegTokenData struct {
	Email      string `json:"email"`
	Name       string `json:"name"`
	AvatarURL  string `json:"avatar_url"`
	Subject    string `json:"subject,omitempty"`     // Google sub ID saat daftar dengan Google
	AuthMethod string `json:"auth_method,omitempty"` // "google" atau "email"
}

// RegTokenStore menyimpan dan mengonsumsi token pendaftaran sekali pakai secara atomik.
type RegTokenStore interface {
	SaveRegToken(ctx context.Context, tokenHash string, data RegTokenData, ttl time.Duration) error
	ConsumeRegToken(ctx context.Context, tokenHash string) (RegTokenData, error)
}

type RedisRegTokenStore struct {
	client *redis.Client
}

func NewRedisRegTokenStore(client *redis.Client) *RedisRegTokenStore {
	return &RedisRegTokenStore{client: client}
}

func regTokenKey(tokenHash string) string {
	// Prefix berbeda total dari pos:session: sehingga pos_reg_token tidak pernah bisa dipakai sebagai sesi.
	return "pos:reg:" + tokenHash
}

var consumeRegTokenScript = redis.NewScript(`
local v = redis.call('GET', KEYS[1])
if v then
    redis.call('DEL', KEYS[1])
end
return v
`)

func (r *RedisRegTokenStore) SaveRegToken(ctx context.Context, tokenHash string, data RegTokenData, ttl time.Duration) error {
	raw, err := json.Marshal(data)
	if err != nil {
		return err
	}
	return r.client.Set(ctx, regTokenKey(tokenHash), string(raw), ttl).Err()
}

func (r *RedisRegTokenStore) ConsumeRegToken(ctx context.Context, tokenHash string) (RegTokenData, error) {
	res, err := consumeRegTokenScript.Run(ctx, r.client, []string{regTokenKey(tokenHash)}).Result()
	if errors.Is(err, redis.Nil) || res == nil {
		return RegTokenData{}, ErrRegTokenInvalid
	}
	if err != nil {
		return RegTokenData{}, err
	}
	raw, ok := res.(string)
	if !ok || raw == "" {
		return RegTokenData{}, ErrRegTokenInvalid
	}
	var data RegTokenData
	if err := json.Unmarshal([]byte(raw), &data); err != nil {
		return RegTokenData{}, ErrRegTokenInvalid
	}
	return data, nil
}
