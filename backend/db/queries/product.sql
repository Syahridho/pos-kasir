-- name: CreateProduct :one
INSERT INTO products (name, price)
VALUES ($1, $2)
RETURNING *;

-- name: ListProducts :many
SELECT * FROM products
WHERE is_active = true
ORDER BY name;