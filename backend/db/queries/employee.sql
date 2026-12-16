-- name: CountEmployees :one
SELECT count(*) FROM employees WHERE deleted_at IS NULL;

-- name: CountStores :one
SELECT count(*) FROM stores WHERE deleted_at IS NULL;

-- name: CreateInitialStore :one
INSERT INTO stores (name, status)
VALUES ($1, 'active')
RETURNING id;

-- name: SetStoreOwner :exec
UPDATE stores
SET owner_employee_id = $2,
    updated_at = now()
WHERE id = $1;

-- name: GetFirstActiveStoreID :one
SELECT id
FROM stores
WHERE status = 'active' AND deleted_at IS NULL
ORDER BY id ASC
LIMIT 1;

-- name: ListActiveStoreIDs :many
SELECT id
FROM stores
WHERE status = 'active' AND deleted_at IS NULL
ORDER BY id ASC;

-- name: GetEmployee :one
SELECT e.*
FROM employees e
JOIN stores s ON s.id = e.store_id
WHERE e.id = $1
  AND e.deleted_at IS NULL
  AND s.status = 'active'
  AND s.deleted_at IS NULL;

-- name: GetEmployeeByIDInStore :one
SELECT *
FROM employees
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL;

-- name: GetEmployeeByEmail :one
SELECT * FROM employees WHERE lower(email) = lower($1) AND deleted_at IS NULL;

-- name: GetEmployeeWithStoreByEmail :one
SELECT e.*, s.status AS store_status, s.deleted_at AS store_deleted_at
FROM employees e
JOIN stores s ON s.id = e.store_id
WHERE lower(e.email) = lower($1)
  AND e.deleted_at IS NULL;

-- name: CreateStoreOwner :one
INSERT INTO employees (store_id, name, email, avatar_url, role, status, is_active, password_hash, password_updated_at)
VALUES (
    $1,
    $2,
    lower(sqlc.arg(email)),
    $3,
    'owner',
    'active',
    true,
    sqlc.narg(password_hash),
    CASE WHEN sqlc.narg(password_hash)::text IS NOT NULL THEN now() ELSE NULL END
)
RETURNING *;

-- name: SetEmployeePassword :one
UPDATE employees
SET password_hash = $3,
    password_updated_at = now(),
    status = CASE WHEN status = 'pending' THEN 'active' ELSE status END,
    is_active = CASE WHEN status = 'pending' THEN true ELSE is_active END
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL
  AND status <> 'inactive'
RETURNING *;

-- name: UpdateEmployeePassword :one
UPDATE employees
SET password_hash = $3,
    password_updated_at = now()
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL
  AND status = 'active'
  AND is_active = true
RETURNING *;

-- name: ListEmployees :many
SELECT *
FROM employees
WHERE store_id = $1 AND deleted_at IS NULL
ORDER BY created_at DESC, name;

-- name: CreateEmployee :one
INSERT INTO employees (store_id, name, email, phone, role, status, is_active, invited_by)
VALUES ($1, $2, lower(sqlc.arg(email)), $3, $4, $5, $6, $7)
RETURNING *;

-- name: CreateOwner :exec
INSERT INTO employees (store_id, name, email, role, status, is_active)
VALUES ($1, $2, lower(sqlc.arg(email)), 'owner', 'active', true)
ON CONFLICT DO NOTHING;

-- name: ActivateEmployeeFromGoogle :one
UPDATE employees
SET name = CASE WHEN btrim(name) = '' THEN $3 ELSE name END,
    avatar_url = CASE WHEN sqlc.arg(avatar_url)::text <> '' THEN sqlc.arg(avatar_url)::text ELSE avatar_url END,
    status = 'active',
    is_active = true
WHERE id = $1 AND store_id = $2 AND deleted_at IS NULL AND status <> 'inactive'
RETURNING *;

-- name: UpdateEmployee :one
UPDATE employees AS e
SET name = $2,
    phone = $3,
    role = $4,
    is_active = $5,
    status = CASE WHEN $5 THEN 'active' ELSE 'inactive' END
WHERE e.id = $1
  AND e.store_id = $6
  AND e.deleted_at IS NULL
  AND (
    NOT (e.role = 'owner' AND e.is_active)
    OR ($4 = 'owner' AND $5)
    OR (SELECT count(*) FROM employees o WHERE o.store_id = e.store_id AND o.role = 'owner' AND o.is_active AND o.deleted_at IS NULL) > 1
  )
RETURNING *;

-- name: RemoveEmployee :one
UPDATE employees AS e
SET is_active = false,
    status = 'inactive',
    deleted_at = now()
WHERE e.id = $1
  AND e.store_id = $3
  AND e.deleted_at IS NULL
  AND e.id <> $2
  AND (
    NOT (e.role = 'owner' AND e.is_active)
    OR (SELECT count(*) FROM employees o WHERE o.store_id = e.store_id AND o.role = 'owner' AND o.is_active AND o.deleted_at IS NULL) > 1
  )
RETURNING *;
