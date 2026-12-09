-- name: CountEmployees :one
SELECT count(*) FROM employees WHERE deleted_at IS NULL;

-- name: GetEmployee :one
SELECT * FROM employees WHERE id = $1 AND deleted_at IS NULL;

-- name: GetEmployeeByEmail :one
SELECT * FROM employees WHERE lower(email) = lower($1) AND deleted_at IS NULL;

-- name: ListEmployees :many
SELECT * FROM employees WHERE deleted_at IS NULL ORDER BY created_at DESC, name;

-- name: CreateEmployee :one
INSERT INTO employees (name, email, phone, role, status, is_active, invited_by)
VALUES ($1, lower(sqlc.arg(email)), $2, $3, $4, $5, $6)
RETURNING *;

-- name: CreateOwner :exec
INSERT INTO employees (name, email, role, status, is_active)
VALUES ($1, lower(sqlc.arg(email)), 'owner', 'active', true)
ON CONFLICT DO NOTHING;

-- name: ActivateEmployeeFromGoogle :one
UPDATE employees
SET name = CASE WHEN btrim(name) = '' THEN $2 ELSE name END,
    avatar_url = CASE WHEN sqlc.arg(avatar_url)::text <> '' THEN sqlc.arg(avatar_url)::text ELSE avatar_url END,
    status = 'active',
    is_active = true
WHERE id = $1 AND deleted_at IS NULL AND status <> 'inactive'
RETURNING *;

-- name: UpdateEmployee :one
UPDATE employees AS e
SET name = $2,
    phone = $3,
    role = $4,
    is_active = $5,
    status = CASE WHEN $5 THEN 'active' ELSE 'inactive' END
WHERE e.id = $1
  AND e.deleted_at IS NULL
  AND (
    NOT (e.role = 'owner' AND e.is_active)
    OR ($4 = 'owner' AND $5)
    OR (SELECT count(*) FROM employees o WHERE o.role = 'owner' AND o.is_active AND o.deleted_at IS NULL) > 1
  )
RETURNING *;

-- name: RemoveEmployee :one
UPDATE employees AS e
SET is_active = false,
    status = 'inactive',
    deleted_at = now()
WHERE e.id = $1
  AND e.deleted_at IS NULL
  AND e.id <> $2
  AND (
    NOT (e.role = 'owner' AND e.is_active)
    OR (SELECT count(*) FROM employees o WHERE o.role = 'owner' AND o.is_active AND o.deleted_at IS NULL) > 1
  )
RETURNING *;
