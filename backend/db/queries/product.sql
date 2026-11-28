-- name: CreateProduct :one
INSERT INTO products (name, price, image_url)
VALUES ($1, $2, $3)
RETURNING *;

-- name: ListProducts :many
SELECT * FROM products
WHERE is_active = true
ORDER BY name;