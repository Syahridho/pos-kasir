-- name: ListSalesCursor :many
SELECT
    s.id,
    s.receipt_no,
    s.occurred_at AS created_at,
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    s.payment_method,
    s.subtotal_amount,
    s.discount_amount,
    s.discount_name,
    s.total,
    s.status,
    s.void_reason_code,
    s.source,
    s.needs_review,
    s.review_reason,
    s.client_receipt_no,
    (pp.id IS NOT NULL)::boolean AS has_proof,
    COALESCE(pp.id::text, '')::text AS proof_id
FROM sales s
LEFT JOIN employees e ON e.id = s.cashier_id
LEFT JOIN payment_proofs pp ON pp.transaction_id = s.id AND pp.store_id = s.store_id AND pp.deleted_at IS NULL
WHERE s.store_id = sqlc.arg(store_id)
  AND s.status IN ('paid', 'voided')
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
  AND (sqlc.narg(cashier_id)::uuid IS NULL OR s.cashier_id = sqlc.narg(cashier_id)::uuid)
  AND (sqlc.narg(payment_method)::text IS NULL OR s.payment_method = sqlc.narg(payment_method)::text)
  AND (sqlc.narg(status)::text IS NULL OR s.status = sqlc.narg(status)::text)
  AND (sqlc.narg(needs_review)::boolean IS NULL OR s.needs_review = sqlc.narg(needs_review)::boolean)
  AND (sqlc.narg(search)::text IS NULL OR s.receipt_no ILIKE '%' || sqlc.narg(search)::text || '%' OR s.client_receipt_no ILIKE '%' || sqlc.narg(search)::text || '%')
  AND (
      sqlc.narg(cursor_time)::timestamptz IS NULL
      OR (s.occurred_at, s.id) < (sqlc.narg(cursor_time)::timestamptz, sqlc.narg(cursor_id)::uuid)
  )
ORDER BY s.occurred_at DESC, s.id DESC
LIMIT sqlc.arg(max_rows);

-- name: GetReportSummary :one
SELECT
    COALESCE(SUM(CASE WHEN status = 'paid' THEN subtotal_amount ELSE 0 END), 0)::bigint AS gross_subtotal,
    COALESCE(SUM(CASE WHEN status = 'paid' THEN discount_amount ELSE 0 END), 0)::bigint AS total_discount,
    COALESCE(SUM(CASE WHEN status = 'paid' THEN total ELSE 0 END), 0)::bigint AS net_revenue,
    COUNT(*) FILTER (WHERE status = 'paid')::bigint AS paid_count,
    COUNT(*) FILTER (WHERE status = 'voided')::bigint AS voided_count,
    COALESCE(SUM(CASE WHEN status = 'voided' THEN total ELSE 0 END), 0)::bigint AS voided_amount
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status IN ('paid', 'voided')
  AND occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND occurred_at < sqlc.arg(to_ts)::timestamptz;

-- name: GetReportTrendByDay :many
SELECT
    TO_CHAR((occurred_at AT TIME ZONE 'Asia/Jakarta')::date, 'YYYY-MM-DD')::text AS bucket,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(total), 0)::bigint AS net_revenue,
    COALESCE(SUM(discount_amount), 0)::bigint AS total_discount
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status = 'paid'
  AND occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY bucket
ORDER BY bucket ASC;

-- name: GetReportTrendByHour :many
SELECT
    EXTRACT(HOUR FROM (occurred_at AT TIME ZONE 'Asia/Jakarta'))::int AS hour,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(total), 0)::bigint AS net_revenue,
    COALESCE(SUM(discount_amount), 0)::bigint AS total_discount
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status = 'paid'
  AND occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY hour
ORDER BY hour ASC;

-- name: GetReportByPaymentMethod :many
SELECT
    payment_method,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(total), 0)::bigint AS net_revenue
FROM sales
WHERE store_id = sqlc.arg(store_id)
  AND status = 'paid'
  AND occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY payment_method
ORDER BY net_revenue DESC;

-- name: GetReportByCashier :many
SELECT
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    COUNT(*)::bigint AS transaction_count,
    COALESCE(SUM(s.total), 0)::bigint AS net_revenue,
    COALESCE(SUM(s.discount_amount), 0)::bigint AS total_discount
FROM sales s
LEFT JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = sqlc.arg(store_id)
  AND s.status = 'paid'
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY s.cashier_id, e.name, e.email
ORDER BY net_revenue DESC;

-- name: GetReportTopProducts :many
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
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY si.product_id, si.name_snapshot
ORDER BY total_revenue DESC, total_qty DESC
LIMIT sqlc.arg(max_rows);

-- name: GetReportByCategory :many
SELECT
    COALESCE(pc.name, 'Tanpa kategori')::text AS category_name,
    COALESCE(SUM(si.qty), 0)::bigint AS total_qty,
    COALESCE(SUM(si.subtotal), 0)::bigint AS total_revenue
FROM sale_items si
JOIN sales s ON s.id = si.sale_id AND s.store_id = si.store_id
JOIN products p ON p.id = si.product_id AND p.store_id = s.store_id
LEFT JOIN product_categories pc ON pc.id = p.category_id AND pc.store_id = s.store_id
WHERE si.store_id = sqlc.arg(store_id)
  AND s.store_id = sqlc.arg(store_id)
  AND s.status = 'paid'
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
GROUP BY COALESCE(pc.name, 'Tanpa kategori')
ORDER BY total_revenue DESC;

-- name: ExportSalesRows :many
SELECT
    s.id,
    s.receipt_no,
    s.occurred_at AS created_at,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    s.payment_method,
    s.subtotal_amount,
    s.discount_amount,
    s.discount_name,
    s.total,
    s.status,
    s.void_reason_code,
    s.void_note
FROM sales s
LEFT JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = sqlc.arg(store_id)
  AND s.status IN ('paid', 'voided')
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
ORDER BY s.occurred_at DESC, s.id DESC
LIMIT sqlc.arg(max_rows);

-- name: ExportSaleItemRows :many
SELECT
    s.receipt_no,
    s.occurred_at AS created_at,
    s.status,
    si.name_snapshot AS product_name,
    COALESCE(pc.name, 'Tanpa kategori')::text AS category_name,
    si.price_snapshot,
    si.qty,
    si.subtotal
FROM sale_items si
JOIN sales s ON s.id = si.sale_id AND s.store_id = si.store_id
JOIN products p ON p.id = si.product_id AND p.store_id = s.store_id
LEFT JOIN product_categories pc ON pc.id = p.category_id AND pc.store_id = s.store_id
WHERE si.store_id = sqlc.arg(store_id)
  AND s.store_id = sqlc.arg(store_id)
  AND s.status IN ('paid', 'voided')
  AND s.occurred_at >= sqlc.arg(from_ts)::timestamptz
  AND s.occurred_at < sqlc.arg(to_ts)::timestamptz
ORDER BY s.occurred_at DESC, si.id ASC
LIMIT sqlc.arg(max_rows);
