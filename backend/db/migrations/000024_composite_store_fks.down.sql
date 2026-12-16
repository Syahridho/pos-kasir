ALTER TABLE discount_categories
    DROP CONSTRAINT IF EXISTS discount_categories_category_store_fkey,
    DROP CONSTRAINT IF EXISTS discount_categories_discount_store_fkey;

ALTER TABLE discount_products
    DROP CONSTRAINT IF EXISTS discount_products_product_store_fkey,
    DROP CONSTRAINT IF EXISTS discount_products_discount_store_fkey;

ALTER TABLE payments
    DROP CONSTRAINT IF EXISTS payments_sale_store_fkey;

ALTER TABLE sale_items
    DROP CONSTRAINT IF EXISTS sale_items_sale_store_fkey;

ALTER TABLE product_categories
    DROP CONSTRAINT IF EXISTS product_categories_id_store_id_key;

ALTER TABLE products
    DROP CONSTRAINT IF EXISTS products_id_store_id_key;

ALTER TABLE discounts
    DROP CONSTRAINT IF EXISTS discounts_id_store_id_key;

ALTER TABLE sales
    DROP CONSTRAINT IF EXISTS sales_id_store_id_key;
