package auth

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/redis/go-redis/v9"
)

// SessionManager mengelola sesi login di Redis agar dapat dicabut langsung per karyawan.
type SessionManager interface {
	SaveSession(ctx context.Context, tokenHash string, employeeID uuid.UUID, ttl time.Duration) error
	GetSessionEmployeeID(ctx context.Context, tokenHash string) (uuid.UUID, error)
	DeleteSession(ctx context.Context, tokenHash string) error
	DeleteSessionsByEmployee(ctx context.Context, employeeID uuid.UUID) error
}

// RateLimiter membatasi frekuensi aksi sensitif per kunci dalam satu jendela waktu.
type RateLimiter interface {
	Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error)
}

type RedisSessionManager struct {
	client *redis.Client
}

func NewRedisSessionManager(client *redis.Client) *RedisSessionManager {
	return &RedisSessionManager{client: client}
}

func sessionKey(tokenHash string) string {
	return "pos:session:" + tokenHash
}

func employeeSessionsKey(employeeID uuid.UUID) string {
	return "pos:emp_sessions:" + employeeID.String()
}

func (m *RedisSessionManager) SaveSession(ctx context.Context, tokenHash string, employeeID uuid.UUID, ttl time.Duration) error {
	pipe := m.client.TxPipeline()
	pipe.Set(ctx, sessionKey(tokenHash), employeeID.String(), ttl)
	empKey := employeeSessionsKey(employeeID)
	pipe.SAdd(ctx, empKey, tokenHash)
	pipe.Expire(ctx, empKey, ttl)
	_, err := pipe.Exec(ctx)
	return err
}

func (m *RedisSessionManager) GetSessionEmployeeID(ctx context.Context, tokenHash string) (uuid.UUID, error) {
	val, err := m.client.Get(ctx, sessionKey(tokenHash)).Result()
	if err != nil {
		return uuid.Nil, err
	}
	return uuid.Parse(val)
}

func (m *RedisSessionManager) DeleteSession(ctx context.Context, tokenHash string) error {
	empIDStr, err := m.client.Get(ctx, sessionKey(tokenHash)).Result()
	if err != nil && !errors.Is(err, redis.Nil) {
		return err
	}
	pipe := m.client.TxPipeline()
	pipe.Del(ctx, sessionKey(tokenHash))
	pipe.Del(ctx, pinPendingKey(tokenHash))
	if empID, parseErr := uuid.Parse(empIDStr); parseErr == nil {
		pipe.SRem(ctx, employeeSessionsKey(empID), tokenHash)
	}
	_, err = pipe.Exec(ctx)
	return err
}

func (m *RedisSessionManager) DeleteSessionsByEmployee(ctx context.Context, employeeID uuid.UUID) error {
	empKey := employeeSessionsKey(employeeID)
	hashes, err := m.client.SMembers(ctx, empKey).Result()
	if err != nil && !errors.Is(err, redis.Nil) {
		return err
	}
	pipe := m.client.TxPipeline()
	for _, h := range hashes {
		pipe.Del(ctx, sessionKey(h))
		pipe.Del(ctx, pinPendingKey(h))
	}
	pipe.Del(ctx, empKey)
	_, err = pipe.Exec(ctx)
	return err
}

type RedisRateLimiter struct {
	client *redis.Client
}

func NewRedisRateLimiter(client *redis.Client) *RedisRateLimiter {
	return &RedisRateLimiter{client: client}
}

func (l *RedisRateLimiter) Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error) {
	fullKey := fmt.Sprintf("pos:rl:%s", key)
	count, err := l.client.Incr(ctx, fullKey).Result()
	if err != nil {
		return false, err
	}
	if count == 1 {
		_ = l.client.Expire(ctx, fullKey, window).Err()
	}
	return count <= int64(limit), nil
}

func (l *RedisRateLimiter) IsLocked(ctx context.Context, key string, limit int) (bool, error) {
	fullKey := fmt.Sprintf("pos:rl:%s", key)
	n, err := l.client.Get(ctx, fullKey).Int()
	if err == redis.Nil {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return n >= limit, nil
}

func (l *RedisRateLimiter) IncrementAttempt(ctx context.Context, key string, limit int, window time.Duration) (int, bool, error) {
	fullKey := fmt.Sprintf("pos:rl:%s", key)
	count, err := l.client.Incr(ctx, fullKey).Result()
	if err != nil {
		return 0, false, err
	}
	if count == 1 {
		_ = l.client.Expire(ctx, fullKey, window).Err()
	}
	rem := limit - int(count)
	if rem < 0 {
		rem = 0
	}
	return rem, int(count) >= limit, nil
}

func (l *RedisRateLimiter) ResetAttempts(ctx context.Context, key string) error {
	fullKey := fmt.Sprintf("pos:rl:%s", key)
	return l.client.Del(ctx, fullKey).Err()
}
