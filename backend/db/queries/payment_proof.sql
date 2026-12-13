-- name: GetPaymentProofByClientRef :one
SELECT * FROM payment_proofs
WHERE store_id = $1 AND client_ref = $2;

-- name: GetActivePaymentProofByTx :one
SELECT * FROM payment_proofs
WHERE store_id = $1 AND transaction_id = $2 AND deleted_at IS NULL;

-- name: GetPaymentProofBySha256OnTx :one
SELECT * FROM payment_proofs
WHERE store_id = $1 AND transaction_id = $2 AND sha256 = $3 AND deleted_at IS NULL;

-- name: GetPaymentProofByID :one
SELECT * FROM payment_proofs
WHERE id = $1;

-- name: InsertPaymentProof :one
INSERT INTO payment_proofs (
    id, store_id, transaction_id, client_ref, storage_path,
    mime_type, size_bytes, sha256, uploaded_by
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;

-- name: SoftDeletePaymentProof :one
UPDATE payment_proofs
SET deleted_at = now(),
    deleted_by = $2
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: LinkPendingProofToTransaction :one
UPDATE payment_proofs
SET transaction_id = $2
WHERE id = $1
  AND store_id = $3
  AND uploaded_by = $4
  AND transaction_id IS NULL
  AND deleted_at IS NULL
RETURNING *;

-- name: ListOrphanPendingProofs :many
SELECT * FROM payment_proofs
WHERE transaction_id IS NULL
  AND deleted_at IS NULL
  AND uploaded_at < $1
ORDER BY uploaded_at ASC
LIMIT $2;

-- name: ListPurgeableDeletedProofs :many
SELECT * FROM payment_proofs
WHERE deleted_at IS NOT NULL
  AND deleted_at < $1
  AND storage_path <> ''
ORDER BY deleted_at ASC
LIMIT $2;

-- name: MarkPaymentProofStoragePurged :exec
UPDATE payment_proofs
SET storage_path = ''
WHERE id = $1;

-- name: DeleteOrphanPaymentProofRow :exec
DELETE FROM payment_proofs
WHERE id = $1 AND transaction_id IS NULL;

-- name: GetQrisProofPolicy :one
SELECT qris_proof_enabled
FROM store_settings
WHERE id = 1;

-- name: UpdateQrisProofPolicy :one
INSERT INTO store_settings (id, qris_proof_enabled, updated_at)
VALUES (1, $1, now())
ON CONFLICT (id) DO UPDATE
SET qris_proof_enabled = EXCLUDED.qris_proof_enabled,
    updated_at = now()
RETURNING qris_proof_enabled;

-- name: GetSaleWithShiftForProof :one
SELECT
    s.id,
    s.receipt_no,
    s.payment_method,
    s.status,
    s.cashier_id,
    s.shift_id,
    COALESCE(sh.status, '') AS shift_status
FROM sales s
LEFT JOIN shifts sh ON sh.id = s.shift_id
WHERE s.id = $1;
