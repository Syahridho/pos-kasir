-- name: CreateProduct :one
INSERT INTO products (store_id, name, price, image_url, category_id)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: ListProducts :many
SELECT * FROM products
WHERE store_id = $1 AND archived_at IS NULL AND is_active = true
ORDER BY name;

-- name: ListProductsAdmin :many
SELECT * FROM products
WHERE store_id = sqlc.arg(store_id)::int
  AND (
    (sqlc.arg(include_archived)::boolean = true)
    OR archived_at IS NULL
  )
  AND (sqlc.narg(search)::text IS NULL OR name ILIKE '%' || sqlc.narg(search)::text || '%')
  AND (sqlc.narg(category_id)::uuid IS NULL OR category_id = sqlc.narg(category_id)::uuid)
ORDER BY archived_at IS NOT NULL ASC, name ASC;

-- name: GetProductAnyStatus :one
SELECT * FROM products
WHERE id = $1 AND store_id = $2;

-- name: UpdateProductOptimistic :one
UPDATE products
SET name = $2,
    price = $3,
    category_id = $4,
    image_url = $5,
    updated_at = now(),
    updated_by = $6
WHERE id = $1
  AND store_id = $8
  AND updated_at = $7
RETURNING *;

-- name: ArchiveProduct :one
UPDATE products
SET is_active = false,
    archived_at = now(),
    archived_by = $2,
    updated_at = now(),
    updated_by = $2
WHERE id = $1 AND store_id = $3 AND archived_at IS NULL
RETURNING *;

-- name: RestoreProduct :one
UPDATE products
SET is_active = true,
    archived_at = NULL,
    archived_by = NULL,
    updated_at = now(),
    updated_by = $2
WHERE id = $1 AND store_id = $3 AND archived_at IS NOT NULL
RETURNING *;

-- name: GetCategoriesSeeded :one
SELECT categories_seeded FROM store_settings WHERE store_id = $1;

-- name: MarkCategoriesSeeded :exec
UPDATE store_settings SET categories_seeded = true WHERE store_id = $1;

-- name: CountProductCategories :one
SELECT COUNT(*)::int FROM product_categories WHERE store_id = $1;

-- name: MaxCategorySortOrder :one
SELECT COALESCE(MAX(sort_order), 0)::int FROM product_categories WHERE store_id = $1;

-- name: CountActiveProductsByCategory :many
SELECT
    COALESCE(category_id, '00000000-0000-0000-0000-000000000000'::uuid) AS category_id,
    COUNT(*)::int AS product_count
FROM products
WHERE store_id = $1 AND archived_at IS NULL
GROUP BY category_id;

-- name: CreateProductCategory :one
INSERT INTO product_categories (store_id, name, sort_order)
VALUES ($1, $2, $3)
RETURNING *;

-- name: UpdateProductCategoryName :one
UPDATE product_categories
SET name = $2
WHERE id = $1 AND store_id = $3
RETURNING *;

-- name: UpdateProductCategorySortOrder :exec
UPDATE product_categories
SET sort_order = $2
WHERE id = $1 AND store_id = $3;

-- name: CountProductsInCategory :one
SELECT COUNT(*)::int FROM products
WHERE category_id = $1 AND store_id = $2 AND archived_at IS NULL;

-- name: ListDiscountsUsingCategory :many
SELECT dc.discount_id
FROM discount_categories dc
JOIN discounts d ON d.id = dc.discount_id
WHERE dc.category_id = $1
  AND dc.store_id = $2
  AND d.store_id = $2
  AND d.deleted_at IS NULL;

-- name: DeleteDiscountCategoriesByCategory :many
DELETE FROM discount_categories
WHERE category_id = $1 AND store_id = $2
RETURNING discount_id;

-- name: DeactivateEmptyCategoryDiscounts :many
UPDATE discounts
SET is_active = false,
    updated_at = now()
WHERE id = ANY(sqlc.arg(discount_ids)::uuid[])
  AND store_id = sqlc.arg(store_id)::int
  AND scope = 'categories'
  AND is_active = true
  AND NOT EXISTS (
      SELECT 1 FROM discount_categories dc
      WHERE dc.discount_id = discounts.id AND dc.store_id = discounts.store_id
  )
RETURNING id;

-- name: DeleteProductCategory :one
DELETE FROM product_categories
WHERE id = $1 AND store_id = $2
RETURNING *;

-- name: ListProductCategories :many
SELECT * FROM product_categories
WHERE store_id = $1
ORDER BY sort_order ASC, name ASC;

-- name: GetProductCategory :one
SELECT * FROM product_categories
WHERE id = $1 AND store_id = $2;

-- name: SeedDefaultProductCategories :exec
INSERT INTO product_categories (store_id, name, sort_order)
VALUES
    ($1, 'Makanan', 1),
    ($1, 'Minuman', 2),
    ($1, 'Camilan', 3)
ON CONFLICT DO NOTHING;

-- name: GetProductForUpdate :one
SELECT * FROM products
WHERE id = $1 AND store_id = $2 AND is_active = true
FOR UPDATE;

-- name: UpdateProductStockDelta :one
UPDATE products
SET stock_quantity = stock_quantity + sqlc.arg(delta)::int,
    updated_at = now()
WHERE id = $1
  AND store_id = $2
  AND stock_quantity + sqlc.arg(delta)::int >= 0
RETURNING *;

-- name: SetProductStockAbsolute :one
UPDATE products
SET stock_quantity = $2,
    updated_at = now()
WHERE id = $1 AND store_id = $3 AND is_active = true
RETURNING *;

-- name: UpdateProductStockSettings :one
UPDATE products
SET track_stock = $2,
    low_stock_threshold = $3,
    updated_at = now()
WHERE id = $1 AND store_id = $4 AND is_active = true
RETURNING *;

-- name: InsertStockMovement :one
INSERT INTO stock_movements (
    store_id, product_id, type, quantity_delta, quantity_after, note, reference_id, created_by
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;

-- name: ListStockMovements :many
SELECT
    sm.id,
    sm.product_id,
    sm.type,
    sm.quantity_delta,
    sm.quantity_after,
    sm.note,
    sm.reference_id,
    sm.created_at,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Sistem') AS created_by_name
FROM stock_movements sm
LEFT JOIN employees e ON e.id = sm.created_by
WHERE sm.product_id = $1
  AND sm.store_id = $2
  AND (sqlc.narg(before_time)::timestamptz IS NULL OR sm.created_at < sqlc.narg(before_time)::timestamptz)
ORDER BY sm.created_at DESC, sm.id DESC
LIMIT sqlc.arg(max_rows);
