-- Composite unique keys pada tabel induk agar FK gabungan (id, store_id) dapat ditegakkan di level DB
ALTER TABLE sales
    ADD CONSTRAINT sales_id_store_id_key UNIQUE (id, store_id);

ALTER TABLE discounts
    ADD CONSTRAINT discounts_id_store_id_key UNIQUE (id, store_id);

ALTER TABLE products
    ADD CONSTRAINT products_id_store_id_key UNIQUE (id, store_id);

ALTER TABLE product_categories
    ADD CONSTRAINT product_categories_id_store_id_key UNIQUE (id, store_id);

-- FK gabungan untuk mencegah relasi lintas toko antara induk dan anak
ALTER TABLE sale_items
    ADD CONSTRAINT sale_items_sale_store_fkey
    FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id);

ALTER TABLE payments
    ADD CONSTRAINT payments_sale_store_fkey
    FOREIGN KEY (sale_id, store_id) REFERENCES sales (id, store_id);

ALTER TABLE discount_products
    ADD CONSTRAINT discount_products_discount_store_fkey
    FOREIGN KEY (discount_id, store_id) REFERENCES discounts (id, store_id) ON DELETE CASCADE,
    ADD CONSTRAINT discount_products_product_store_fkey
    FOREIGN KEY (product_id, store_id) REFERENCES products (id, store_id) ON DELETE CASCADE;

ALTER TABLE discount_categories
    ADD CONSTRAINT discount_categories_discount_store_fkey
    FOREIGN KEY (discount_id, store_id) REFERENCES discounts (id, store_id) ON DELETE CASCADE,
    ADD CONSTRAINT discount_categories_category_store_fkey
    FOREIGN KEY (category_id, store_id) REFERENCES product_categories (id, store_id) ON DELETE CASCADE;
