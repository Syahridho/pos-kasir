DROP INDEX IF EXISTS sales_shift_id_idx;
ALTER TABLE sales DROP COLUMN IF EXISTS shift_id;

DROP TABLE IF EXISTS cash_movements;
DROP TABLE IF EXISTS shifts;
