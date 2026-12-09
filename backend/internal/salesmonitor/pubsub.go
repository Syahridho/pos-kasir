package salesmonitor

import (
	"context"
	"fmt"
	"log"
	"sync"
	"time"

	"github.com/google/uuid"
	"github.com/redis/go-redis/v9"
	"google.golang.org/protobuf/encoding/protojson"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
)

const (
	salesChannel    = "pos:sales:live"
	summaryCacheTTL = 15 * time.Second
)

// Broker adalah antarmuka Pub/Sub + cache ringkasan agar mudah diuji.
type Broker interface {
	PublishSale(ctx context.Context, ev *posv1.SaleEvent) error
	SubscribeSales(ctx context.Context) (<-chan *posv1.SaleEvent, func(), error)
	GetSummaryCache(ctx context.Context, dateKey string) (*posv1.GetTodaySummaryResponse, bool)
	SetSummaryCache(ctx context.Context, dateKey string, res *posv1.GetTodaySummaryResponse)
}

type RedisBus struct {
	client *redis.Client
}

func NewRedisBus(client *redis.Client) *RedisBus {
	return &RedisBus{client: client}
}

func summaryKey(dateKey string) string {
	return fmt.Sprintf("pos:sales:summary:%s", dateKey)
}

func (b *RedisBus) PublishSale(ctx context.Context, ev *posv1.SaleEvent) error {
	raw, err := protojson.Marshal(ev)
	if err != nil {
		return err
	}
	if err := b.client.Publish(ctx, salesChannel, string(raw)).Err(); err != nil {
		return err
	}
	// Invalidasi cache ringkasan hari ini di zona Asia/Jakarta.
	dateKey := time.Now().In(wibZone).Format("2006-01-02")
	_ = b.client.Del(ctx, summaryKey(dateKey)).Err()
	return nil
}

func (b *RedisBus) SubscribeSales(ctx context.Context) (<-chan *posv1.SaleEvent, func(), error) {
	pubsub := b.client.Subscribe(ctx, salesChannel)
	if _, err := pubsub.Receive(ctx); err != nil {
		_ = pubsub.Close()
		return nil, func() {}, err
	}

	out := make(chan *posv1.SaleEvent, 32)
	done := make(chan struct{})
	var once sync.Once
	cleanup := func() {
		once.Do(func() {
			close(done)
			_ = pubsub.Close()
		})
	}

	go func() {
		defer close(out)
		defer cleanup()
		ch := pubsub.Channel()
		for {
			select {
			case <-ctx.Done():
				return
			case <-done:
				return
			case msg, ok := <-ch:
				if !ok {
					return
				}
				ev := &posv1.SaleEvent{}
				if err := protojson.Unmarshal([]byte(msg.Payload), ev); err != nil {
					log.Println("gagal decode event penjualan:", err)
					continue
				}
				select {
				case out <- ev:
				case <-ctx.Done():
					return
				case <-done:
					return
				}
			}
		}
	}()

	return out, cleanup, nil
}

func (b *RedisBus) GetSummaryCache(ctx context.Context, dateKey string) (*posv1.GetTodaySummaryResponse, bool) {
	raw, err := b.client.Get(ctx, summaryKey(dateKey)).Result()
	if err != nil {
		return nil, false
	}
	res := &posv1.GetTodaySummaryResponse{}
	if err := protojson.Unmarshal([]byte(raw), res); err != nil {
		return nil, false
	}
	return res, true
}

func (b *RedisBus) SetSummaryCache(ctx context.Context, dateKey string, res *posv1.GetTodaySummaryResponse) {
	raw, err := protojson.Marshal(res)
	if err != nil {
		return
	}
	_ = b.client.Set(ctx, summaryKey(dateKey), string(raw), summaryCacheTTL).Err()
}

// StreamTracker membatasi jumlah stream aktif per owner (mis. maks 3 tab).
type StreamTracker struct {
	mu     sync.Mutex
	max    int
	counts map[uuid.UUID]int
}

func NewStreamTracker(maxPerOwner int) *StreamTracker {
	return &StreamTracker{
		max:    maxPerOwner,
		counts: map[uuid.UUID]int{},
	}
}

func (t *StreamTracker) Acquire(ownerID uuid.UUID) (func(), bool) {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.counts[ownerID] >= t.max {
		return nil, false
	}
	t.counts[ownerID]++
	var once sync.Once
	return func() {
		once.Do(func() {
			t.mu.Lock()
			defer t.mu.Unlock()
			if t.counts[ownerID] <= 1 {
				delete(t.counts, ownerID)
			} else {
				t.counts[ownerID]--
			}
		})
	}, true
}
