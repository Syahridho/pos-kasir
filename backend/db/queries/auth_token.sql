-- name: InsertAuthToken :one
INSERT INTO auth_tokens (store_id, employee_id, email, kind, token_hash, expires_at)
VALUES ($1, $2, lower(sqlc.arg(email)), $3, $4, $5)
RETURNING *;

-- name: ConsumeAuthToken :one
UPDATE auth_tokens
SET used_at = now()
WHERE token_hash = $1
  AND kind = $2
  AND used_at IS NULL
  AND expires_at > now()
RETURNING *;

-- name: ConsumeAuthTokenAnyKind :one
UPDATE auth_tokens
SET used_at = now()
WHERE token_hash = $1
  AND kind IN ('invite', 'password_reset')
  AND used_at IS NULL
  AND expires_at > now()
RETURNING *;

-- name: RevokeActiveAuthTokensByEmployee :exec
UPDATE auth_tokens
SET used_at = now()
WHERE employee_id = $1
  AND used_at IS NULL;

-- name: RevokeActiveAuthTokensByEmployeeAndKind :exec
UPDATE auth_tokens
SET used_at = now()
WHERE employee_id = $1
  AND kind = $2
  AND used_at IS NULL;

-- name: RevokeActiveAuthTokensByEmailAndKind :exec
UPDATE auth_tokens
SET used_at = now()
WHERE lower(email) = lower($1)
  AND kind = $2
  AND used_at IS NULL;

-- name: DeleteExpiredOrUsedAuthTokens :execrows
DELETE FROM auth_tokens
WHERE expires_at < now() - interval '1 day'
   OR (used_at IS NOT NULL AND used_at < now() - interval '1 day');
