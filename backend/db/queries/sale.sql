-- name: GetProduct :one
SELECT * FROM products WHERE id = $1 AND store_id = $2 AND is_active = true;

-- name: InsertSale :exec
INSERT INTO sales (
    store_id, id, receipt_no, total, cashier_id, payment_method,
    subtotal_amount, discount_amount, discount_id, discount_name, coupon_code, shift_id
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12);

-- name: InsertSaleItem :exec
INSERT INTO sale_items (store_id, sale_id, product_id, name_snapshot, price_snapshot, qty, subtotal)
VALUES ($1, $2, $3, $4, $5, $6, $7);

-- name: InsertPayment :exec
INSERT INTO payments (store_id, sale_id, method, amount, cash_received, change_amount, payment_reference)
VALUES ($1, $2, $3, $4, $5, $6, $7);

-- name: GetSaleResult :one
SELECT s.id, s.receipt_no, s.total, s.payment_method,
       s.subtotal_amount, s.discount_amount, s.discount_name, s.coupon_code,
       p.cash_received, p.change_amount,
       COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
       COALESCE(e.name, '') AS cashier_name
FROM sales s
JOIN payments p ON p.sale_id = s.id AND p.store_id = s.store_id
LEFT JOIN employees e ON e.id = s.cashier_id
WHERE s.id = $1 AND s.store_id = $2;

-- name: GetTodaySalesTotals :one
SELECT
    COALESCE(SUM(total), 0)::bigint AS total_revenue,
    COALESCE(SUM(discount_amount), 0)::bigint AS total_discount,
    COUNT(*)::bigint AS transaction_count
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status = 'paid'
  AND occurred_at >= sqlc.arg(day_start)::timestamptz
  AND occurred_at < sqlc.arg(day_end)::timestamptz;

-- name: GetTodayTopProducts :many
SELECT
    si.product_id,
    si.name_snapshot AS product_name,
    COALESCE(SUM(si.qty), 0)::bigint AS total_qty,
    COALESCE(SUM(si.subtotal), 0)::bigint AS total_revenue
FROM sale_items si
JOIN sales s ON s.id = si.sale_id AND s.store_id = si.store_id
WHERE si.store_id = sqlc.arg(store_id)
  AND s.store_id = sqlc.arg(store_id)
  AND s.status = 'paid'
  AND s.occurred_at >= sqlc.arg(day_start)::timestamptz
  AND s.occurred_at < sqlc.arg(day_end)::timestamptz
GROUP BY si.product_id, si.name_snapshot
ORDER BY total_qty DESC, total_revenue DESC
LIMIT 5;

-- name: GetTodaySalesByCashier :many
SELECT
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(s.total), 0)::bigint AS total_revenue
FROM sales s
LEFT JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = sqlc.arg(store_id)
  AND s.status = 'paid'
  AND s.occurred_at >= sqlc.arg(day_start)::timestamptz
  AND s.occurred_at < sqlc.arg(day_end)::timestamptz
GROUP BY s.cashier_id, e.name, e.email
ORDER BY total_revenue DESC;

-- name: GetTodayHourlySales :many
SELECT
    EXTRACT(HOUR FROM (occurred_at AT TIME ZONE 'Asia/Jakarta'))::int AS hour,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(total), 0)::bigint AS total_revenue
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status = 'paid'
  AND occurred_at >= sqlc.arg(day_start)::timestamptz
  AND occurred_at < sqlc.arg(day_end)::timestamptz
GROUP BY hour
ORDER BY hour ASC;

-- name: ListRecentSales :many
SELECT
    s.id,
    s.receipt_no,
    s.total,
    s.subtotal_amount,
    s.discount_amount,
    s.discount_name,
    s.coupon_code,
    s.payment_method,
    s.created_at,
    p.cash_received,
    p.change_amount,
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    (pp.id IS NOT NULL)::boolean AS has_proof,
    COALESCE(pp.id::text, '')::text AS proof_id
FROM sales s
JOIN payments p ON p.sale_id = s.id AND p.store_id = s.store_id
LEFT JOIN employees e ON e.id = s.cashier_id
LEFT JOIN payment_proofs pp ON pp.transaction_id = s.id AND pp.store_id = s.store_id AND pp.deleted_at IS NULL
WHERE s.store_id = sqlc.arg(store_id)
  AND s.status = 'paid'
  AND s.created_at > sqlc.arg(since_time)::timestamptz
ORDER BY s.created_at DESC
LIMIT sqlc.arg(max_rows);

-- name: ListSaleItemsBySaleIDs :many
SELECT sale_id, product_id, name_snapshot, price_snapshot, qty, subtotal
FROM sale_items
WHERE store_id = sqlc.arg(store_id)
  AND sale_id = ANY(sqlc.arg(sale_ids)::uuid[])
ORDER BY id ASC;

-- name: GetReceiptSale :one
SELECT
    s.id,
    s.receipt_no,
    s.total,
    s.subtotal_amount,
    s.discount_amount,
    s.discount_name,
    s.coupon_code,
    s.payment_method,
    s.status,
    s.voided_at,
    s.void_reason_code,
    s.void_note,
    s.refund_amount,
    s.refund_method,
    s.source,
    s.needs_review,
    s.review_reason,
    s.client_receipt_no,
    s.occurred_at AS created_at,
    p.cash_received,
    p.change_amount,
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    COALESCE(NULLIF(btrim(ve.name), ''), ve.email, '') AS voided_by_name,
    (pp.id IS NOT NULL)::boolean AS has_proof,
    COALESCE(pp.id::text, '')::text AS proof_id
FROM sales s
JOIN payments p ON p.sale_id = s.id AND p.store_id = s.store_id
LEFT JOIN employees e ON e.id = s.cashier_id
LEFT JOIN employees ve ON ve.id = s.voided_by
LEFT JOIN payment_proofs pp ON pp.transaction_id = s.id AND pp.store_id = s.store_id AND pp.deleted_at IS NULL
WHERE s.id = $1 AND s.store_id = $2;

-- name: GetStoreReceiptSettings :one
SELECT store_name, address, phone, footer_text
FROM store_settings
WHERE store_id = $1;

-- name: UpdateStoreReceiptSettings :one
INSERT INTO store_settings (store_id, store_name, address, phone, footer_text, updated_at)
VALUES ($1, $2, $3, $4, $5, now())
ON CONFLICT (store_id) DO UPDATE
SET store_name = EXCLUDED.store_name,
    address = EXCLUDED.address,
    phone = EXCLUDED.phone,
    footer_text = EXCLUDED.footer_text,
    updated_at = now()
RETURNING store_name, address, phone, footer_text;

-- name: GetStoreQrisPayload :one
SELECT qris_static_payload
FROM store_settings
WHERE store_id = $1;

-- name: UpdateStoreQrisPayload :one
INSERT INTO store_settings (store_id, qris_static_payload, updated_at)
VALUES ($1, $2, now())
ON CONFLICT (store_id) DO UPDATE
SET qris_static_payload = EXCLUDED.qris_static_payload,
    updated_at = now()
RETURNING qris_static_payload;

-- name: InsertSaleWithStatus :exec
INSERT INTO sales (
    store_id, id, receipt_no, total, cashier_id, payment_method, status,
    subtotal_amount, discount_amount, discount_id, discount_name, coupon_code, shift_id
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13);

-- name: InsertPaymentWithStatus :exec
INSERT INTO payments (store_id, sale_id, method, amount, cash_received, change_amount, status, payment_reference)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8);

-- name: ConfirmQrisSale :one
UPDATE sales
SET status = 'paid'
WHERE id = $1 AND store_id = $2 AND payment_method = 'qris'
RETURNING id, receipt_no, total, subtotal_amount, discount_amount, discount_id, discount_name, coupon_code, cashier_id, created_at;

-- name: ConfirmQrisPaymentRow :exec
UPDATE payments
SET status = 'paid',
    paid_at = now()
WHERE sale_id = $1 AND store_id = $2;

-- name: GetStockFeatureSetting :one
SELECT stock_feature_enabled
FROM store_settings
WHERE store_id = $1;

-- name: UpdateStockFeatureSetting :one
INSERT INTO store_settings (store_id, stock_feature_enabled, updated_at)
VALUES ($1, $2, now())
ON CONFLICT (store_id) DO UPDATE
SET stock_feature_enabled = EXCLUDED.stock_feature_enabled,
    updated_at = now()
RETURNING stock_feature_enabled;

-- name: NextReceiptSeq :one
INSERT INTO receipt_counters (store_id, day_key, last_seq)
VALUES ($1, $2, 1)
ON CONFLICT (store_id, day_key) DO UPDATE
SET last_seq = receipt_counters.last_seq + 1
RETURNING last_seq;
