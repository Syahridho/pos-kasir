package auth

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"strings"
	"time"

	"github.com/redis/go-redis/v9"
)

const (
	lockoutThreshold = 5
)

// LoginGuard mengimplementasikan perlindungan brute-force login password (K6):
// - penguncian progresif per kombinasi (email + IP) setelah 5 gagal berturut-turut,
// - perlambatan ringan per email saja (tanpa mengunci total akun korban).
type LoginGuard interface {
	CheckLockout(ctx context.Context, email, ip string) (locked bool, emailDelay time.Duration, err error)
	RecordFailure(ctx context.Context, email, ip string) error
	ResetFailures(ctx context.Context, email, ip string) error
}

type RedisLoginGuard struct {
	client *redis.Client
}

func NewRedisLoginGuard(client *redis.Client) *RedisLoginGuard {
	return &RedisLoginGuard{client: client}
}

func hashKeyPart(s string) string {
	sum := sha256.Sum256([]byte(strings.ToLower(strings.TrimSpace(s))))
	return hex.EncodeToString(sum[:16])
}

func pairFailKey(email, ip string) string {
	return fmt.Sprintf("pos:login:fail:%s:%s", hashKeyPart(email), hashKeyPart(ip))
}

func pairLockKey(email, ip string) string {
	return fmt.Sprintf("pos:login:lock:%s:%s", hashKeyPart(email), hashKeyPart(ip))
}

func emailFailKey(email string) string {
	return fmt.Sprintf("pos:login:efail:%s", hashKeyPart(email))
}

func lockoutDurationForCount(failures int64) time.Duration {
	switch {
	case failures < lockoutThreshold:
		return 0
	case failures == 5:
		return 2 * time.Minute
	case failures == 6:
		return 5 * time.Minute
	case failures == 7:
		return 15 * time.Minute
	default:
		return 30 * time.Minute
	}
}

func emailSlowdownForCount(failures int64) time.Duration {
	switch {
	case failures < lockoutThreshold:
		return 0
	case failures < 10:
		return 250 * time.Millisecond
	default:
		return 500 * time.Millisecond
	}
}

func (g *RedisLoginGuard) CheckLockout(ctx context.Context, email, ip string) (bool, time.Duration, error) {
	if g == nil || g.client == nil {
		return false, 0, nil
	}
	exists, err := g.client.Exists(ctx, pairLockKey(email, ip)).Result()
	if err != nil {
		return false, 0, err
	}
	if exists > 0 {
		return true, 0, nil
	}
	efails, err := g.client.Get(ctx, emailFailKey(email)).Int64()
	if err != nil && err != redis.Nil {
		return false, 0, err
	}
	return false, emailSlowdownForCount(efails), nil
}

func (g *RedisLoginGuard) RecordFailure(ctx context.Context, email, ip string) error {
	if g == nil || g.client == nil {
		return nil
	}
	pKey := pairFailKey(email, ip)
	count, err := g.client.Incr(ctx, pKey).Result()
	if err != nil {
		return err
	}
	_ = g.client.Expire(ctx, pKey, 30*time.Minute).Err()
	if dur := lockoutDurationForCount(count); dur > 0 {
		_ = g.client.Set(ctx, pairLockKey(email, ip), "1", dur).Err()
	}

	eKey := emailFailKey(email)
	if _, err := g.client.Incr(ctx, eKey).Result(); err == nil {
		_ = g.client.Expire(ctx, eKey, 15*time.Minute).Err()
	}
	return nil
}

func (g *RedisLoginGuard) ResetFailures(ctx context.Context, email, ip string) error {
	if g == nil || g.client == nil {
		return nil
	}
	return g.client.Del(ctx, pairFailKey(email, ip), pairLockKey(email, ip)).Err()
}
