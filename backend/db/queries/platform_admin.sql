-- name: GetPlatformAdminByEmail :one
SELECT * FROM platform_admins
WHERE lower(email) = lower(sqlc.arg(email)::text);

-- name: GetPlatformAdminByID :one
SELECT * FROM platform_admins
WHERE id = $1 AND is_active = true;

-- name: UpsertBootstrapPlatformAdmin :one
INSERT INTO platform_admins (email, name, password_hash, is_active)
VALUES (lower($1::text), $2, $3, true)
ON CONFLICT (lower(email)) DO UPDATE
SET name = EXCLUDED.name,
    password_hash = EXCLUDED.password_hash,
    is_active = true,
    updated_at = now()
RETURNING *;

-- name: GetPlatformSettings :one
SELECT * FROM platform_settings
WHERE id = 1;

-- name: UpdatePlatformSettings :one
UPDATE platform_settings
SET registration_enabled = $1,
    registration_allowlist = $2,
    updated_by = $3,
    updated_at = now()
WHERE id = 1
RETURNING *;

-- name: InsertPlatformAuditLog :one
INSERT INTO platform_audit_logs (admin_id, action, target_store_id, reason, metadata_json, ip)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;

-- name: ListPlatformAuditLogs :many
SELECT
    l.id,
    l.admin_id,
    a.email AS admin_email,
    a.name AS admin_name,
    l.action,
    l.target_store_id,
    COALESCE(s.name, '') AS target_store_name,
    l.reason,
    l.metadata_json,
    l.ip,
    l.created_at
FROM platform_audit_logs l
JOIN platform_admins a ON a.id = l.admin_id
LEFT JOIN stores s ON s.id = l.target_store_id
ORDER BY l.created_at DESC
LIMIT $1 OFFSET $2;

-- name: AdminGetPlatformOverview :one
SELECT
    (SELECT count(*) FROM stores WHERE deleted_at IS NULL)::bigint AS total_stores,
    (SELECT count(*) FROM stores WHERE deleted_at IS NULL AND status = 'active')::bigint AS active_stores,
    (SELECT count(*) FROM stores WHERE deleted_at IS NULL AND status <> 'active')::bigint AS suspended_stores,
    (SELECT count(*) FROM stores WHERE deleted_at IS NULL AND created_at >= now() - interval '7 days')::bigint AS new_stores_7d,
    (SELECT count(*) FROM employees WHERE deleted_at IS NULL)::bigint AS total_employees,
    (SELECT count(*) FROM products WHERE archived_at IS NULL)::bigint AS total_products,
    (SELECT count(*) FROM sales WHERE status = 'paid' AND created_at >= date_trunc('day', now() AT TIME ZONE 'Asia/Jakarta') AT TIME ZONE 'Asia/Jakarta')::bigint AS today_sales_count,
    (SELECT COALESCE(sum(total), 0) FROM sales WHERE status = 'paid' AND created_at >= date_trunc('day', now() AT TIME ZONE 'Asia/Jakarta') AT TIME ZONE 'Asia/Jakarta')::bigint AS today_revenue,
    (SELECT count(*) FROM sales WHERE status = 'paid' AND created_at >= now() - interval '30 days')::bigint AS month_sales_count,
    (SELECT COALESCE(sum(total), 0) FROM sales WHERE status = 'paid' AND created_at >= now() - interval '30 days')::bigint AS month_revenue;

-- name: AdminListStores :many
SELECT
    s.id,
    s.name,
    s.status,
    s.suspended_at,
    s.suspended_reason,
    s.created_at,
    COALESCE(o.name, '') AS owner_name,
    COALESCE(o.email, '') AS owner_email,
    (SELECT count(*) FROM employees e WHERE e.store_id = s.id AND e.deleted_at IS NULL)::bigint AS employee_count,
    (SELECT count(*) FROM products p WHERE p.store_id = s.id AND p.archived_at IS NULL)::bigint AS product_count,
    (SELECT count(*) FROM sales sl WHERE sl.store_id = s.id AND sl.status = 'paid' AND sl.created_at >= now() - interval '30 days')::bigint AS sales_count_30d,
    (SELECT COALESCE(sum(sl.total), 0) FROM sales sl WHERE sl.store_id = s.id AND sl.status = 'paid' AND sl.created_at >= now() - interval '30 days')::bigint AS revenue_30d,
    (SELECT max(sl.created_at) FROM sales sl WHERE sl.store_id = s.id) AS last_sale_at
FROM stores s
LEFT JOIN employees o ON o.id = s.owner_employee_id
WHERE s.deleted_at IS NULL
  AND (sqlc.arg(status_filter)::text = '' OR s.status = sqlc.arg(status_filter)::text)
  AND (
    sqlc.arg(search)::text = ''
    OR s.name ILIKE '%' || sqlc.arg(search)::text || '%'
    OR COALESCE(o.email, '') ILIKE '%' || sqlc.arg(search)::text || '%'
    OR COALESCE(o.name, '') ILIKE '%' || sqlc.arg(search)::text || '%'
  )
ORDER BY s.created_at DESC
LIMIT $1 OFFSET $2;

-- name: AdminGetStoreDetail :one
SELECT
    s.id,
    s.name,
    s.status,
    s.suspended_at,
    s.suspended_reason,
    s.created_at,
    COALESCE(o.name, '') AS owner_name,
    COALESCE(o.email, '') AS owner_email,
    COALESCE(ss.phone, '') AS phone,
    COALESCE(ss.address, '') AS address,
    COALESCE(ss.stock_feature_enabled, false) AS stock_feature_enabled,
    (SELECT count(*) FROM employees e WHERE e.store_id = s.id AND e.deleted_at IS NULL)::bigint AS employee_count,
    (SELECT count(*) FROM products p WHERE p.store_id = s.id AND p.archived_at IS NULL)::bigint AS product_count,
    (SELECT count(*) FROM sales sl WHERE sl.store_id = s.id AND sl.status = 'paid')::bigint AS total_sales_count,
    (SELECT COALESCE(sum(sl.total), 0) FROM sales sl WHERE sl.store_id = s.id AND sl.status = 'paid')::bigint AS total_revenue,
    (SELECT count(*) FROM shifts sh WHERE sh.store_id = s.id AND sh.status = 'open')::bigint AS open_shifts_count,
    (SELECT max(sl.created_at) FROM sales sl WHERE sl.store_id = s.id) AS last_sale_at
FROM stores s
LEFT JOIN employees o ON o.id = s.owner_employee_id
LEFT JOIN store_settings ss ON ss.store_id = s.id
WHERE s.id = $1 AND s.deleted_at IS NULL;

-- name: AdminListStoreEmployees :many
SELECT id, store_id, name, email, role, status, is_active, created_at
FROM employees
WHERE store_id = $1 AND deleted_at IS NULL
ORDER BY CASE WHEN role = 'owner' THEN 0 ELSE 1 END, created_at ASC;

-- name: AdminListStoreEmployeeIDs :many
SELECT id FROM employees
WHERE store_id = $1 AND deleted_at IS NULL;

-- name: AdminSuspendStore :one
UPDATE stores
SET status = 'suspended',
    suspended_at = now(),
    suspended_reason = $2,
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;

-- name: AdminActivateStore :one
UPDATE stores
SET status = 'active',
    suspended_at = NULL,
    suspended_reason = '',
    updated_at = now()
WHERE id = $1 AND deleted_at IS NULL
RETURNING *;
