ALTER TABLE discounts
    ADD COLUMN show_in_pos BOOLEAN NOT NULL DEFAULT true;

-- Kode kupon wajib jika trigger = 'coupon' dan show_in_pos = false (kupon rahasia).
ALTER TABLE discounts
    ADD CONSTRAINT discounts_coupon_code_required_when_hidden
    CHECK (
        trigger <> 'coupon'
        OR show_in_pos = true
        OR (coupon_code IS NOT NULL AND btrim(coupon_code) <> '')
    );
