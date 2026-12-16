-- name: GetOpenShiftByCashier :one
SELECT
    s.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir')::text AS cashier_name
FROM shifts s
JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = $1
  AND s.cashier_id = $2
  AND s.status = 'open'
LIMIT 1;

-- name: GetShiftByID :one
SELECT
    s.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir')::text AS cashier_name
FROM shifts s
JOIN employees e ON e.id = s.cashier_id
WHERE s.id = $1
  AND s.store_id = $2;

-- name: GetShiftByIDForUpdate :one
SELECT
    s.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir')::text AS cashier_name
FROM shifts s
JOIN employees e ON e.id = s.cashier_id
WHERE s.id = $1
  AND s.store_id = $2
FOR UPDATE OF s;

-- name: InsertShift :one
INSERT INTO shifts (store_id, cashier_id, opening_cash, note_open, status)
VALUES ($1, $2, $3, $4, 'open')
RETURNING *;

-- name: CloseShift :one
UPDATE shifts
SET status = 'closed',
    closed_at = now(),
    closing_cash = $2,
    expected_cash = $3,
    difference = $4,
    note_close = $5
WHERE id = $1
  AND store_id = $6
  AND status = 'open'
RETURNING *;

-- name: InsertCashMovement :one
INSERT INTO cash_movements (store_id, shift_id, type, amount, reason, created_by)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;

-- name: ListCashMovementsByShift :many
SELECT
    cm.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir')::text AS created_by_name
FROM cash_movements cm
JOIN employees e ON e.id = cm.created_by
WHERE cm.shift_id = $1
  AND cm.store_id = $2
ORDER BY cm.created_at ASC;

-- name: GetShiftFinancialTotals :one
SELECT
    COALESCE((
        SELECT SUM(s.total)
        FROM sales s
        JOIN payments p ON p.sale_id = s.id AND p.store_id = s.store_id
        WHERE s.shift_id = $1
          AND s.store_id = $2
          AND s.payment_method = 'cash'
          AND s.status IN ('paid', 'voided')
    ), 0)::bigint AS cash_sales_total,
    COALESCE((
        SELECT SUM(s.total)
        FROM sales s
        WHERE s.shift_id = $1
          AND s.store_id = $2
          AND s.payment_method <> 'cash'
          AND s.status = 'paid'
    ), 0)::bigint AS non_cash_sales_total,
    COALESCE((
        SELECT SUM(s.refund_amount)
        FROM sales s
        WHERE s.shift_id = $1
          AND s.store_id = $2
          AND s.status = 'voided'
          AND s.refund_method = 'cash'
    ), 0)::bigint AS cash_refund_total,
    COALESCE((
        SELECT COUNT(*)
        FROM sales s
        WHERE s.shift_id = $1
          AND s.store_id = $2
          AND s.status = 'paid'
    ), 0)::bigint AS paid_sales_count,
    COALESCE((
        SELECT SUM(cm.amount)
        FROM cash_movements cm
        WHERE cm.shift_id = $1
          AND cm.store_id = $2
          AND cm.type = 'in'
    ), 0)::bigint AS cash_in_total,
    COALESCE((
        SELECT SUM(cm.amount)
        FROM cash_movements cm
        WHERE cm.shift_id = $1
          AND cm.store_id = $2
          AND cm.type = 'out'
    ), 0)::bigint AS cash_out_total;

-- name: ListShifts :many
SELECT
    s.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir')::text AS cashier_name
FROM shifts s
JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = sqlc.arg(store_id)
  AND (sqlc.narg(from_time)::timestamptz IS NULL OR s.opened_at >= sqlc.narg(from_time)::timestamptz)
  AND (sqlc.narg(to_time)::timestamptz IS NULL OR s.opened_at < sqlc.narg(to_time)::timestamptz)
  AND (sqlc.narg(cashier_id)::uuid IS NULL OR s.cashier_id = sqlc.narg(cashier_id)::uuid)
  AND (sqlc.narg(status_filter)::text IS NULL OR s.status = sqlc.narg(status_filter)::text)
ORDER BY s.opened_at DESC
LIMIT sqlc.arg(limit_rows);

-- name: ListShiftSales :many
SELECT
    s.id,
    s.receipt_no,
    s.occurred_at,
    s.payment_method,
    s.total,
    s.status,
    s.refund_amount,
    s.refund_method
FROM sales s
WHERE s.shift_id = $1
  AND s.store_id = $2
ORDER BY s.occurred_at DESC;

-- name: GetStoreOpenShiftsTotals :one
SELECT
    COALESCE(SUM(s.opening_cash), 0)::bigint AS opening_cash_total,
    COUNT(*)::bigint AS open_shift_count,
    COALESCE((
        SELECT SUM(sa.total)
        FROM sales sa
        JOIN payments p ON p.sale_id = sa.id AND p.store_id = sa.store_id
        JOIN shifts sh ON sh.id = sa.shift_id AND sh.store_id = sa.store_id
        WHERE sh.store_id = $1
          AND sh.status = 'open'
          AND sa.payment_method = 'cash'
          AND sa.status IN ('paid', 'voided')
    ), 0)::bigint AS cash_sales_total,
    COALESCE((
        SELECT SUM(sa.refund_amount)
        FROM sales sa
        JOIN shifts sh ON sh.id = sa.shift_id AND sh.store_id = sa.store_id
        WHERE sh.store_id = $1
          AND sh.status = 'open'
          AND sa.status = 'voided'
          AND sa.refund_method = 'cash'
    ), 0)::bigint AS cash_refund_total,
    COALESCE((
        SELECT SUM(cm.amount)
        FROM cash_movements cm
        JOIN shifts sh ON sh.id = cm.shift_id AND sh.store_id = cm.store_id
        WHERE sh.store_id = $1
          AND sh.status = 'open'
          AND cm.type = 'in'
    ), 0)::bigint AS cash_in_total,
    COALESCE((
        SELECT SUM(cm.amount)
        FROM cash_movements cm
        JOIN shifts sh ON sh.id = cm.shift_id AND sh.store_id = cm.store_id
        WHERE sh.store_id = $1
          AND sh.status = 'open'
          AND cm.type = 'out'
    ), 0)::bigint AS cash_out_total
FROM shifts s
WHERE s.store_id = $1
  AND s.status = 'open';
