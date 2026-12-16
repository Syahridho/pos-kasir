package paymentproof

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"path/filepath"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"google.golang.org/protobuf/types/known/emptypb"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
	"github.com/syahridho/pos/internal/db"
)

const (
	uploadRateLimit        = 20
	uploadRateWindow       = time.Minute
	orphanRetention        = 24 * time.Hour
	deletedFileGrace       = 7 * 24 * time.Hour
	cleanupBatchSize int32 = 100
)

// TokenStore mengelola token URL sementara di Redis yang terikat ke (store_id, proof_id).
type TokenStore interface {
	SaveToken(ctx context.Context, token string, storeID int32, proofID uuid.UUID, ttl time.Duration) error
	ResolveToken(ctx context.Context, token string) (int32, uuid.UUID, error)
}

type RedisTokenStore struct {
	client *redis.Client
}

func NewRedisTokenStore(client *redis.Client) *RedisTokenStore {
	return &RedisTokenStore{client: client}
}

func proofTokenKey(token string) string {
	return "proof:token:" + token
}

func (r *RedisTokenStore) SaveToken(ctx context.Context, token string, storeID int32, proofID uuid.UUID, ttl time.Duration) error {
	val := fmt.Sprintf("%d:%s", storeID, proofID.String())
	return r.client.Set(ctx, proofTokenKey(token), val, ttl).Err()
}

func (r *RedisTokenStore) ResolveToken(ctx context.Context, token string) (int32, uuid.UUID, error) {
	raw, err := r.client.Get(ctx, proofTokenKey(token)).Result()
	if err != nil {
		return 0, uuid.Nil, err
	}
	parts := strings.SplitN(raw, ":", 2)
	if len(parts) != 2 {
		return 0, uuid.Nil, errors.New("token bukti tidak valid")
	}
	var storeID int32
	if _, err := fmt.Sscanf(parts[0], "%d", &storeID); err != nil || storeID <= 0 {
		return 0, uuid.Nil, errors.New("store_id token bukti tidak valid")
	}
	id, err := uuid.Parse(parts[1])
	if err != nil {
		return 0, uuid.Nil, err
	}
	return storeID, id, nil
}

// EventPublisher menyiarkan perubahan status bukti transaksi ke live sales monitor.
type EventPublisher interface {
	PublishSale(ctx context.Context, storeID int32, ev *posv1.SaleEvent) error
}

type Config struct {
	MaxBytes      int64
	URLTTL        time.Duration
	PublicBaseURL string
}

type Service struct {
	pool    *pgxpool.Pool
	q       *db.Queries
	storage ProofStorage
	tokens  TokenStore
	rl      auth.RateLimiter
	pub     EventPublisher
	cfg     Config
	now     func() time.Time
}

func NewService(
	pool *pgxpool.Pool,
	q *db.Queries,
	storage ProofStorage,
	tokens TokenStore,
	rl auth.RateLimiter,
	pub EventPublisher,
	cfg Config,
) *Service {
	if cfg.MaxBytes <= 0 {
		cfg.MaxBytes = 1 << 20
	}
	if cfg.URLTTL <= 0 {
		cfg.URLTTL = 5 * time.Minute
	}
	return &Service{
		pool:    pool,
		q:       q,
		storage: storage,
		tokens:  tokens,
		rl:      rl,
		pub:     pub,
		cfg:     cfg,
		now:     time.Now,
	}
}

func (s *Service) UploadPaymentProof(
	ctx context.Context,
	req *connect.Request[posv1.UploadPaymentProofRequest],
) (*connect.Response[posv1.UploadPaymentProofResponse], error) {
	emp, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	if s.rl != nil {
		allowed, rlErr := s.rl.Allow(ctx, "proof_upload:"+emp.ID.String(), uploadRateLimit, uploadRateWindow)
		if rlErr != nil {
			log.Printf("rate limit proof upload error user=%s: %v", emp.ID, rlErr)
		} else if !allowed {
			return nil, connect.NewError(connect.CodeResourceExhausted, errors.New("Terlalu banyak unggahan, coba sebentar lagi"))
		}
	}

	clientRef, err := uuid.Parse(strings.TrimSpace(req.Msg.ClientRef))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("client_ref bukan UUID valid"))
	}

	var txID pgtype.UUID
	var txUUID uuid.UUID
	if rawTx := strings.TrimSpace(req.Msg.TransactionId); rawTx != "" {
		parsed, pErr := uuid.Parse(rawTx)
		if pErr != nil {
			return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("transaction_id bukan UUID valid"))
		}
		txUUID = parsed
		txID = pgtype.UUID{Bytes: parsed, Valid: true}
	}

	// Idempotency berdasarkan (store_id, client_ref).
	existingByRef, err := s.q.GetPaymentProofByClientRef(ctx, db.GetPaymentProofByClientRefParams{
		StoreID:   storeID,
		ClientRef: clientRef,
	})
	if err == nil {
		return connect.NewResponse(&posv1.UploadPaymentProofResponse{
			ProofId:   existingByRef.ID.String(),
			SizeBytes: existingByRef.SizeBytes,
			MimeType:  existingByRef.MimeType,
		}), nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	mimeType, ext, err := ValidateAndInspectImage(req.Msg.Data, s.cfg.MaxBytes)
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, err)
	}

	sum := sha256.Sum256(req.Msg.Data)
	shaHex := hex.EncodeToString(sum[:])

	var replacedOld bool
	if txID.Valid {
		saleRow, sErr := s.q.GetSaleWithShiftForProof(ctx, db.GetSaleWithShiftForProofParams{
			ID:      txUUID,
			StoreID: storeID,
		})
		if errors.Is(sErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeNotFound, errors.New("transaksi tidak ditemukan"))
		}
		if sErr != nil {
			return nil, connect.NewError(connect.CodeInternal, sErr)
		}
		if saleRow.PaymentMethod != "qris" {
			return nil, connect.NewError(connect.CodeFailedPrecondition, errors.New("bukti transfer hanya untuk transaksi QRIS"))
		}
		if emp.Role != "owner" {
			if !saleRow.CashierID.Valid || uuid.UUID(saleRow.CashierID.Bytes) != emp.ID {
				return nil, connect.NewError(connect.CodePermissionDenied, errors.New("hanya pemilik atau kasir pemilik transaksi yang dapat mengubah bukti"))
			}
			if saleRow.ShiftStatus != "open" {
				return nil, connect.NewError(connect.CodePermissionDenied, errors.New("kasir hanya dapat mengubah bukti pada shift yang masih aktif"))
			}
		}

		// Idempotency SHA-256 pada transaksi yang sama.
		dupSha, shaErr := s.q.GetPaymentProofBySha256OnTx(ctx, db.GetPaymentProofBySha256OnTxParams{
			StoreID:       storeID,
			TransactionID: txID,
			Sha256:        shaHex,
		})
		if shaErr == nil {
			return connect.NewResponse(&posv1.UploadPaymentProofResponse{
				ProofId:   dupSha.ID.String(),
				SizeBytes: dupSha.SizeBytes,
				MimeType:  dupSha.MimeType,
			}), nil
		}
		if !errors.Is(shaErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeInternal, shaErr)
		}
	}

	proofID := uuid.New()
	now := s.now().UTC()
	relPath := filepath.ToSlash(filepath.Join(
		fmt.Sprintf("%d", storeID),
		now.Format("2006"),
		now.Format("01"),
		proofID.String()+ext,
	))

	if err := s.storage.Put(ctx, relPath, req.Msg.Data); err != nil {
		return nil, connect.NewError(connect.CodeInternal, errors.New("gagal menyimpan file bukti"))
	}

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		if delErr := s.storage.Delete(ctx, relPath); delErr != nil {
			log.Printf("gagal membersihkan file bukti proof=%s: %v", proofID, delErr)
		}
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx := s.q.WithTx(tx)

	if txID.Valid {
		activeOld, oldErr := qtx.GetActivePaymentProofByTx(ctx, db.GetActivePaymentProofByTxParams{
			StoreID:       storeID,
			TransactionID: txID,
		})
		if oldErr == nil {
			if _, softErr := qtx.SoftDeletePaymentProof(ctx, db.SoftDeletePaymentProofParams{
				ID:        activeOld.ID,
				StoreID:   storeID,
				DeletedBy: pgtype.UUID{Bytes: emp.ID, Valid: true},
			}); softErr != nil {
				return nil, connect.NewError(connect.CodeInternal, softErr)
			}
			replacedOld = true
		} else if !errors.Is(oldErr, pgx.ErrNoRows) {
			return nil, connect.NewError(connect.CodeInternal, oldErr)
		}
	}

	inserted, err := qtx.InsertPaymentProof(ctx, db.InsertPaymentProofParams{
		ID:            proofID,
		StoreID:       storeID,
		TransactionID: txID,
		ClientRef:     clientRef,
		StoragePath:   relPath,
		MimeType:      mimeType,
		SizeBytes:     int64(len(req.Msg.Data)),
		Sha256:        shaHex,
		UploadedBy:    emp.ID,
	})
	if err != nil {
		if delErr := s.storage.Delete(ctx, relPath); delErr != nil {
			log.Printf("gagal membersihkan file bukti setelah insert gagal proof=%s: %v", proofID, delErr)
		}
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	action := "payment_proof_upload"
	if replacedOld {
		action = "payment_proof_replace"
	}
	afterJSON, _ := json.Marshal(map[string]any{
		"transaction_id": txUUID.String(),
		"mime_type":      inserted.MimeType,
		"size_bytes":     inserted.SizeBytes,
	})
	_, _ = qtx.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    storeID,
		ActorID:    emp.ID,
		ActorRole:  emp.Role,
		Action:     action,
		EntityType: "payment_proof",
		EntityID:   inserted.ID,
		AfterData:  afterJSON,
	})

	if err := tx.Commit(ctx); err != nil {
		if delErr := s.storage.Delete(ctx, relPath); delErr != nil {
			log.Printf("gagal membersihkan file bukti setelah commit gagal proof=%s: %v", proofID, delErr)
		}
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	log.Printf("payment proof uploaded proof_id=%s user_id=%s replaced=%v", inserted.ID, emp.ID, replacedOld)

	if txID.Valid && s.pub != nil {
		_ = s.pub.PublishSale(ctx, storeID, &posv1.SaleEvent{
			Id:        txUUID.String(),
			EventType: "proof_updated",
			HasProof:  true,
			ProofId:   inserted.ID.String(),
		})
	}

	return connect.NewResponse(&posv1.UploadPaymentProofResponse{
		ProofId:   inserted.ID.String(),
		SizeBytes: inserted.SizeBytes,
		MimeType:  inserted.MimeType,
	}), nil
}

func (s *Service) GetPaymentProofURL(
	ctx context.Context,
	req *connect.Request[posv1.GetPaymentProofURLRequest],
) (*connect.Response[posv1.GetPaymentProofURLResponse], error) {
	emp, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	proofID, err := uuid.Parse(strings.TrimSpace(req.Msg.ProofId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("proof_id bukan UUID valid"))
	}

	proof, err := s.q.GetPaymentProofByID(ctx, db.GetPaymentProofByIDParams{
		ID:      proofID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) || proof.DeletedAt.Valid {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("bukti pembayaran tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	buf := make([]byte, 32)
	if _, err := rand.Read(buf); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	token := base64.RawURLEncoding.EncodeToString(buf)
	if err := s.tokens.SaveToken(ctx, token, storeID, proof.ID, s.cfg.URLTTL); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	expiresAt := s.now().Add(s.cfg.URLTTL).UTC().Format(time.RFC3339)
	base := strings.TrimRight(strings.TrimSpace(s.cfg.PublicBaseURL), "/")
	url := base + "/proofs/" + token

	log.Printf("payment proof url issued proof_id=%s user_id=%s", proof.ID, emp.ID)

	return connect.NewResponse(&posv1.GetPaymentProofURLResponse{
		Url:       url,
		ExpiresAt: expiresAt,
	}), nil
}

func (s *Service) DeletePaymentProof(
	ctx context.Context,
	req *connect.Request[posv1.DeletePaymentProofRequest],
) (*connect.Response[emptypb.Empty], error) {
	emp, ok := auth.FromContext(ctx)
	if !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}
	storeID, err := auth.StoreIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	proofID, err := uuid.Parse(strings.TrimSpace(req.Msg.ProofId))
	if err != nil {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("proof_id bukan UUID valid"))
	}

	proof, err := s.q.GetPaymentProofByID(ctx, db.GetPaymentProofByIDParams{
		ID:      proofID,
		StoreID: storeID,
	})
	if errors.Is(err, pgx.ErrNoRows) || proof.DeletedAt.Valid {
		return nil, connect.NewError(connect.CodeNotFound, errors.New("bukti pembayaran tidak ditemukan"))
	}
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	if emp.Role != "owner" {
		if proof.UploadedBy != emp.ID {
			return nil, connect.NewError(connect.CodePermissionDenied, errors.New("hanya pemilik yang dapat menghapus bukti milik orang lain"))
		}
		if proof.TransactionID.Valid {
			saleRow, sErr := s.q.GetSaleWithShiftForProof(ctx, db.GetSaleWithShiftForProofParams{
				ID:      uuid.UUID(proof.TransactionID.Bytes),
				StoreID: storeID,
			})
			if sErr != nil {
				return nil, connect.NewError(connect.CodeInternal, sErr)
			}
			if saleRow.ShiftStatus != "open" {
				return nil, connect.NewError(connect.CodePermissionDenied, errors.New("kasir hanya dapat menghapus bukti pada shift yang masih aktif"))
			}
		}
	}

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	defer tx.Rollback(ctx)
	qtx := s.q.WithTx(tx)

	if _, err := qtx.SoftDeletePaymentProof(ctx, db.SoftDeletePaymentProofParams{
		ID:        proof.ID,
		StoreID:   storeID,
		DeletedBy: pgtype.UUID{Bytes: emp.ID, Valid: true},
	}); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	beforeJSON, _ := json.Marshal(map[string]any{
		"mime_type":  proof.MimeType,
		"size_bytes": proof.SizeBytes,
	})
	_, _ = qtx.InsertAuditLog(ctx, db.InsertAuditLogParams{
		StoreID:    storeID,
		ActorID:    emp.ID,
		ActorRole:  emp.Role,
		Action:     "payment_proof_delete",
		EntityType: "payment_proof",
		EntityID:   proof.ID,
		BeforeData: beforeJSON,
	})

	if err := tx.Commit(ctx); err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	log.Printf("payment proof deleted proof_id=%s user_id=%s", proof.ID, emp.ID)

	if proof.TransactionID.Valid && s.pub != nil {
		_ = s.pub.PublishSale(ctx, storeID, &posv1.SaleEvent{
			Id:        uuid.UUID(proof.TransactionID.Bytes).String(),
			EventType: "proof_updated",
			HasProof:  false,
			ProofId:   "",
		})
	}

	return connect.NewResponse(&emptypb.Empty{}), nil
}

// StartCleanupWorker menjalankan pembersihan berkala bukti pending yatim (>24 jam)
// dan file fisik bukti yang sudah di-soft-delete (>7 hari).
func (s *Service) StartCleanupWorker(ctx context.Context) {
	ticker := time.NewTicker(time.Hour)
	go func() {
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				s.CleanupOnce(ctx)
			}
		}
	}()
}

// CleanupOnce membersihkan bukti pending >24 jam dan file soft-deleted >7 hari per toko aktif.
func (s *Service) CleanupOnce(ctx context.Context) {
	storeIDs, err := s.q.ListActiveStoreIDs(ctx)
	if err != nil {
		log.Printf("cleanup payment proof gagal mengambil daftar toko: %v", err)
		return
	}

	orphanCutoff := pgtype.Timestamptz{Time: s.now().Add(-orphanRetention), Valid: true}
	purgeCutoff := pgtype.Timestamptz{Time: s.now().Add(-deletedFileGrace), Valid: true}

	for _, storeID := range storeIDs {
		orphans, err := s.q.ListOrphanPendingProofs(ctx, db.ListOrphanPendingProofsParams{
			StoreID:    storeID,
			UploadedAt: orphanCutoff,
			Limit:      cleanupBatchSize,
		})
		if err == nil {
			for _, p := range orphans {
				if err := s.storage.Delete(ctx, p.StoragePath); err != nil {
					log.Printf("cleanup orphan file gagal store_id=%d proof_id=%s: %v", storeID, p.ID, err)
					continue
				}
				_ = s.q.DeleteOrphanPaymentProofRow(ctx, db.DeleteOrphanPaymentProofRowParams{
					ID:      p.ID,
					StoreID: storeID,
				})
			}
		}

		deleted, err := s.q.ListPurgeableDeletedProofs(ctx, db.ListPurgeableDeletedProofsParams{
			StoreID:   storeID,
			DeletedAt: purgeCutoff,
			Limit:     cleanupBatchSize,
		})
		if err == nil {
			for _, p := range deleted {
				if err := s.storage.Delete(ctx, p.StoragePath); err != nil {
					log.Printf("cleanup deleted file gagal store_id=%d proof_id=%s: %v", storeID, p.ID, err)
					continue
				}
				_ = s.q.MarkPaymentProofStoragePurged(ctx, db.MarkPaymentProofStoragePurgedParams{
					ID:      p.ID,
					StoreID: storeID,
				})
			}
		}
	}
}
