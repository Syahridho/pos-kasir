-- name: GetSaleByClientSaleID :one
SELECT id, receipt_no, total, needs_review, review_reason
FROM sales
WHERE store_id = $1 AND client_sale_id = $2;

-- name: InsertOfflineSale :exec
INSERT INTO sales (
    store_id, id, receipt_no, total, cashier_id, payment_method, status,
    subtotal_amount, discount_amount, discount_id, discount_name, coupon_code,
    client_sale_id, device_id, client_receipt_no, occurred_at, source,
    needs_review, review_reason, shift_id
)
VALUES (
    $1, $2, $3, $4, $5, $6, 'paid',
    $7, 0, NULL, '', '',
    $8, $9, $10, $11, 'offline',
    $12, $13, $14
);

-- name: MarkSaleReviewed :one
UPDATE sales
SET needs_review = false,
    reviewed_by = $2,
    reviewed_at = now()
WHERE id = $1 AND store_id = $3
RETURNING id, needs_review, reviewed_at;

-- name: SetProductStockZero :one
UPDATE products
SET stock_quantity = 0,
    updated_at = now()
WHERE id = $1 AND store_id = $2
RETURNING *;

-- name: GetProductAnyStatusForUpdate :one
SELECT * FROM products WHERE id = $1 AND store_id = $2 FOR UPDATE;
