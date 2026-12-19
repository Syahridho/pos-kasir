package auth

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/redis/go-redis/v9"
)

const (
	PinMaxAttempts  = 5
	PinLockDuration = 15 * time.Minute
)

// PinSessionManager menyimpan status verifikasi PIN per sesi di Redis
// agar reload halaman atau refresh tidak pernah bisa melewati verifikasi PIN.
type PinSessionManager interface {
	MarkSessionPinPending(ctx context.Context, tokenHash string, ttl time.Duration) error
	IsSessionPinPending(ctx context.Context, tokenHash string) (bool, error)
	MarkSessionPinVerified(ctx context.Context, tokenHash string) error
}

func pinPendingKey(tokenHash string) string {
	return "pos:session_pin_pending:" + tokenHash
}

func (m *RedisSessionManager) MarkSessionPinPending(ctx context.Context, tokenHash string, ttl time.Duration) error {
	return m.client.Set(ctx, pinPendingKey(tokenHash), "1", ttl).Err()
}

func (m *RedisSessionManager) IsSessionPinPending(ctx context.Context, tokenHash string) (bool, error) {
	n, err := m.client.Exists(ctx, pinPendingKey(tokenHash)).Result()
	if err != nil {
		return false, err
	}
	return n > 0, nil
}

func (m *RedisSessionManager) MarkSessionPinVerified(ctx context.Context, tokenHash string) error {
	return m.client.Del(ctx, pinPendingKey(tokenHash)).Err()
}

// PinRateLimiter membatasi percobaan verifikasi PIN per user (5x salah -> kunci 15 menit).
type PinRateLimiter interface {
	CheckPinLock(ctx context.Context, employeeID uuid.UUID) (locked bool, remaining time.Duration, err error)
	RecordPinFailure(ctx context.Context, employeeID uuid.UUID) (attempts int64, locked bool, err error)
	ResetPinFailures(ctx context.Context, employeeID uuid.UUID) error
}

type RedisPinRateLimiter struct {
	client *redis.Client
}

func NewRedisPinRateLimiter(client *redis.Client) *RedisPinRateLimiter {
	return &RedisPinRateLimiter{client: client}
}

func pinFailKey(employeeID uuid.UUID) string {
	return fmt.Sprintf("pos:pin:fail:%s", employeeID.String())
}

func pinLockKey(employeeID uuid.UUID) string {
	return fmt.Sprintf("pos:pin:lock:%s", employeeID.String())
}

func (l *RedisPinRateLimiter) CheckPinLock(ctx context.Context, employeeID uuid.UUID) (bool, time.Duration, error) {
	if l == nil || l.client == nil {
		return false, 0, nil
	}
	ttl, err := l.client.TTL(ctx, pinLockKey(employeeID)).Result()
	if err != nil {
		return false, 0, err
	}
	if ttl > 0 {
		return true, ttl, nil
	}
	return false, 0, nil
}

func (l *RedisPinRateLimiter) RecordPinFailure(ctx context.Context, employeeID uuid.UUID) (int64, bool, error) {
	if l == nil || l.client == nil {
		return 0, false, nil
	}
	fKey := pinFailKey(employeeID)
	count, err := l.client.Incr(ctx, fKey).Result()
	if err != nil {
		return 0, false, err
	}
	_ = l.client.Expire(ctx, fKey, PinLockDuration).Err()
	if count >= PinMaxAttempts {
		_ = l.client.Set(ctx, pinLockKey(employeeID), "1", PinLockDuration).Err()
		_ = l.client.Del(ctx, fKey).Err()
		return count, true, nil
	}
	return count, false, nil
}

func (l *RedisPinRateLimiter) ResetPinFailures(ctx context.Context, employeeID uuid.UUID) error {
	if l == nil || l.client == nil {
		return nil
	}
	return l.client.Del(ctx, pinFailKey(employeeID), pinLockKey(employeeID)).Err()
}
