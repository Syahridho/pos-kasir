-- name: ListDiscounts :many
SELECT * FROM discounts
WHERE store_id = $1 AND deleted_at IS NULL
ORDER BY created_at DESC;

-- name: ListActiveDiscounts :many
SELECT * FROM discounts
WHERE store_id = $1 AND deleted_at IS NULL AND is_active = true
ORDER BY created_at DESC;

-- name: GetDiscount :one
SELECT * FROM discounts
WHERE id = $1 AND store_id = $2 AND deleted_at IS NULL;

-- name: GetDiscountByCoupon :one
SELECT * FROM discounts
WHERE store_id = $1 AND upper(coupon_code) = upper($2) AND deleted_at IS NULL;

-- name: CreateDiscount :one
INSERT INTO discounts (
    store_id, name, description, is_active, type, value,
    max_discount_amount, min_purchase_amount, scope, trigger,
    coupon_code, show_in_pos, usage_limit, starts_at, ends_at,
    days_of_week, time_start, time_end, created_by
)
VALUES (
    $1, $2, $3, $4, $5, $6,
    $7, $8, $9, $10,
    $11, $12, $13, $14, $15,
    $16, $17, $18, $19
)
RETURNING *;

-- name: UpdateDiscount :one
UPDATE discounts
SET name = $2,
    description = $3,
    is_active = $4,
    type = $5,
    value = $6,
    max_discount_amount = $7,
    min_purchase_amount = $8,
    scope = $9,
    trigger = $10,
    coupon_code = $11,
    show_in_pos = $12,
    usage_limit = $13,
    starts_at = $14,
    ends_at = $15,
    days_of_week = $16,
    time_start = $17,
    time_end = $18,
    updated_at = now()
WHERE id = $1 AND store_id = $19 AND deleted_at IS NULL
RETURNING *;

-- name: SetDiscountActive :one
UPDATE discounts
SET is_active = $2,
    updated_at = now()
WHERE id = $1 AND store_id = $3 AND deleted_at IS NULL
RETURNING *;

-- name: SoftDeleteDiscount :one
UPDATE discounts
SET deleted_at = now(),
    is_active = false,
    updated_at = now()
WHERE id = $1 AND store_id = $2 AND deleted_at IS NULL
RETURNING *;

-- name: IncrementDiscountUsage :one
UPDATE discounts
SET used_count = used_count + 1,
    updated_at = now()
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL
  AND (usage_limit IS NULL OR used_count < usage_limit)
RETURNING *;

-- name: ListDiscountCategoryIDs :many
SELECT category_id FROM discount_categories WHERE discount_id = $1 AND store_id = $2;

-- name: ListAllDiscountCategories :many
SELECT dc.discount_id, dc.category_id, dc.store_id
FROM discount_categories dc
JOIN discounts d ON d.id = dc.discount_id
WHERE dc.store_id = $1 AND d.store_id = $1 AND d.deleted_at IS NULL;

-- name: ClearDiscountCategories :exec
DELETE FROM discount_categories WHERE discount_id = $1 AND store_id = $2;

-- name: AddDiscountCategory :exec
INSERT INTO discount_categories (store_id, discount_id, category_id)
VALUES ($1, $2, $3)
ON CONFLICT DO NOTHING;

-- name: ListDiscountProductIDs :many
SELECT product_id FROM discount_products WHERE discount_id = $1 AND store_id = $2;

-- name: ListAllDiscountProducts :many
SELECT dp.discount_id, dp.product_id, dp.store_id
FROM discount_products dp
JOIN discounts d ON d.id = dp.discount_id
WHERE dp.store_id = $1 AND d.store_id = $1 AND d.deleted_at IS NULL;

-- name: ClearDiscountProducts :exec
DELETE FROM discount_products WHERE discount_id = $1 AND store_id = $2;

-- name: AddDiscountProduct :exec
INSERT INTO discount_products (store_id, discount_id, product_id)
VALUES ($1, $2, $3)
ON CONFLICT DO NOTHING;

-- name: ListDiscountUsageAudit :many
SELECT
    s.discount_id,
    s.discount_name,
    COALESCE(s.cashier_id, '00000000-0000-0000-0000-000000000000'::uuid) AS cashier_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Kasir') AS cashier_name,
    COUNT(*)::bigint AS usage_count,
    COALESCE(SUM(s.discount_amount), 0)::bigint AS total_discount_amount
FROM sales s
LEFT JOIN employees e ON e.id = s.cashier_id
WHERE s.store_id = $1
  AND s.status = 'paid'
  AND s.discount_id IS NOT NULL
GROUP BY s.discount_id, s.discount_name, s.cashier_id, e.name, e.email
ORDER BY usage_count DESC, total_discount_amount DESC;

-- name: DecrementDiscountUsage :one
UPDATE discounts
SET used_count = GREATEST(0, used_count - 1),
    updated_at = now()
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL
RETURNING *;
