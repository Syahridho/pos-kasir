-- name: GetProduct :one
SELECT * FROM products WHERE id = $1 AND is_active = true;

-- name: InsertSale :exec
INSERT INTO sales (id, receipt_no, total) VALUES ($1, $2, $3);

-- name: InsertSaleItem :exec
INSERT INTO sale_items (sale_id, product_id, name_snapshot, price_snapshot, qty, subtotal)
VALUES ($1, $2, $3, $4, $5, $6);

-- name: InsertPayment :exec
INSERT INTO payments (sale_id, amount, cash_received, change_amount)
VALUES ($1, $2, $3, $4);

-- name: GetSaleResult :one
SELECT s.id, s.receipt_no, s.total, p.cash_received, p.change_amount
FROM sales s
JOIN payments p ON p.sale_id = s.id
WHERE s.id = $1;