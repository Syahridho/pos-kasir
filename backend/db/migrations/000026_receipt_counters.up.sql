-- Counter atomik nomor struk online per (store_id, tanggal WIB).
CREATE TABLE receipt_counters (
    store_id INT  NOT NULL REFERENCES stores(id),
    day_key  DATE NOT NULL,
    last_seq INT  NOT NULL DEFAULT 0,
    PRIMARY KEY (store_id, day_key)
);
