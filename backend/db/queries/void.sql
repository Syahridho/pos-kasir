-- name: GetSaleForUpdate :one
SELECT * FROM sales WHERE id = $1 AND store_id = $2 FOR UPDATE;

-- name: MarkSaleVoided :one
UPDATE sales
SET status = 'voided',
    voided_at = $2,
    voided_by = $3,
    authorized_by = $4,
    void_reason_code = $5,
    void_note = $6,
    refund_amount = $7,
    refund_method = $8
WHERE id = $1 AND store_id = $9
RETURNING *;

-- name: ListSaleStockMovements :many
SELECT product_id, quantity_delta
FROM stock_movements
WHERE reference_id = $1
  AND store_id = $2
  AND type = 'sale';

-- name: InsertAuditLog :one
INSERT INTO audit_logs (
    store_id, actor_id, actor_role, action,
    entity_type, entity_id, before_data, after_data, ip, user_agent
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
RETURNING id;

-- name: GetVoidSettings :one
SELECT
    COALESCE(void_pin_hash, '')::text AS void_pin_hash,
    employee_void_window_minutes
FROM store_settings
WHERE store_id = $1;

-- name: UpdateVoidPinHash :exec
INSERT INTO store_settings (store_id, void_pin_hash, updated_at)
VALUES ($1, $2, now())
ON CONFLICT (store_id) DO UPDATE
SET void_pin_hash = EXCLUDED.void_pin_hash,
    updated_at = now();

-- name: UpdateVoidWindowMinutes :one
INSERT INTO store_settings (store_id, employee_void_window_minutes, updated_at)
VALUES ($1, $2, now())
ON CONFLICT (store_id) DO UPDATE
SET employee_void_window_minutes = EXCLUDED.employee_void_window_minutes,
    updated_at = now()
RETURNING employee_void_window_minutes;

-- name: GetStoreOwnerID :one
SELECT id
FROM employees
WHERE store_id = $1
  AND role = 'owner'
  AND status = 'active'
  AND deleted_at IS NULL
ORDER BY created_at ASC
LIMIT 1;
