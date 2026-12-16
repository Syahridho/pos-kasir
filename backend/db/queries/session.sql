-- name: CreateSession :exec
INSERT INTO sessions (token_hash, employee_id, expires_at)
VALUES ($1, $2, $3);

-- name: GetSessionEmployee :one
SELECT s.id AS session_id, s.last_seen_at,
       e.id, e.store_id, e.name, e.email, e.phone, e.role, e.is_active, e.created_at
FROM sessions s
JOIN employees e ON e.id = s.employee_id
JOIN stores st ON st.id = e.store_id
WHERE s.token_hash = $1
  AND s.expires_at > now()
  AND e.is_active
  AND e.deleted_at IS NULL
  AND st.status = 'active'
  AND st.deleted_at IS NULL;

-- name: TouchSession :exec
UPDATE sessions SET last_seen_at = now() WHERE id = $1;

-- name: DeleteSessionByHash :exec
DELETE FROM sessions WHERE token_hash = $1;

-- name: DeleteSessionsByEmployee :exec
DELETE FROM sessions WHERE employee_id = $1;

-- name: DeleteExpiredSessions :exec
DELETE FROM sessions WHERE expires_at <= now();
