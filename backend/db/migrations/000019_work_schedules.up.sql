CREATE TABLE work_schedule_settings (
    store_id         INT PRIMARY KEY DEFAULT 1,
    schedule_enabled BOOLEAN NOT NULL DEFAULT false,
    holiday_enabled  BOOLEAN NOT NULL DEFAULT false,
    swap_enabled     BOOLEAN NOT NULL DEFAULT false,
    leave_enabled    BOOLEAN NOT NULL DEFAULT false,
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO work_schedule_settings (store_id)
VALUES (1)
ON CONFLICT (store_id) DO NOTHING;

CREATE TABLE work_shift_templates (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id   INT NOT NULL DEFAULT 1,
    name       TEXT NOT NULL,
    start_time TIME NOT NULL,
    end_time   TIME NOT NULL,
    color      TEXT NOT NULL DEFAULT '#3b82f6',
    is_active  BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX work_shift_templates_store_idx
    ON work_shift_templates (store_id, is_active, start_time);

CREATE TABLE leave_requests (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id       INT NOT NULL DEFAULT 1,
    employee_id    UUID NOT NULL REFERENCES employees(id),
    type           TEXT NOT NULL CHECK (type IN ('cuti', 'izin', 'sakit')),
    start_date     DATE NOT NULL,
    end_date       DATE NOT NULL CHECK (end_date >= start_date),
    reason         TEXT NOT NULL DEFAULT '',
    attachment_url TEXT NOT NULL DEFAULT '',
    status         TEXT NOT NULL DEFAULT 'menunggu' CHECK (status IN ('menunggu', 'disetujui', 'ditolak', 'dibatalkan')),
    created_by     UUID NOT NULL REFERENCES employees(id),
    reviewed_by    UUID REFERENCES employees(id),
    review_note    TEXT NOT NULL DEFAULT '',
    reviewed_at    TIMESTAMPTZ,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX leave_requests_store_status_idx
    ON leave_requests (store_id, status, start_date DESC);

CREATE INDEX leave_requests_emp_dates_idx
    ON leave_requests (employee_id, start_date, end_date);

CREATE TABLE work_schedules (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id         INT NOT NULL DEFAULT 1,
    employee_id      UUID NOT NULL REFERENCES employees(id),
    date             DATE NOT NULL,
    template_id      UUID REFERENCES work_shift_templates(id),
    kind             TEXT NOT NULL CHECK (kind IN ('shift', 'off', 'leave')),
    leave_request_id UUID REFERENCES leave_requests(id) ON DELETE SET NULL,
    created_by       UUID NOT NULL REFERENCES employees(id),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (employee_id, date)
);

CREATE INDEX work_schedules_store_date_idx
    ON work_schedules (store_id, date);

CREATE INDEX work_schedules_emp_date_idx
    ON work_schedules (employee_id, date);

CREATE TABLE work_holidays (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id      INT NOT NULL DEFAULT 1,
    date          DATE NOT NULL,
    name          TEXT NOT NULL,
    note          TEXT NOT NULL DEFAULT '',
    repeat_yearly BOOLEAN NOT NULL DEFAULT false,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX work_holidays_store_date_idx
    ON work_holidays (store_id, date);

CREATE TABLE shift_swap_requests (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id              INT NOT NULL DEFAULT 1,
    requester_id          UUID NOT NULL REFERENCES employees(id),
    target_id             UUID NOT NULL REFERENCES employees(id),
    date                  DATE NOT NULL,
    requester_schedule_id UUID NOT NULL REFERENCES work_schedules(id) ON DELETE CASCADE,
    target_schedule_id    UUID NOT NULL REFERENCES work_schedules(id) ON DELETE CASCADE,
    requester_template_id UUID REFERENCES work_shift_templates(id),
    target_template_id    UUID REFERENCES work_shift_templates(id),
    reason                TEXT NOT NULL DEFAULT '',
    status                TEXT NOT NULL DEFAULT 'menunggu_karyawan' CHECK (status IN ('menunggu_karyawan', 'menunggu_owner', 'disetujui', 'ditolak', 'dibatalkan')),
    reviewed_by           UUID REFERENCES employees(id),
    review_note           TEXT NOT NULL DEFAULT '',
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX shift_swap_requests_store_status_idx
    ON shift_swap_requests (store_id, status, date DESC);

CREATE INDEX shift_swap_requests_requester_idx
    ON shift_swap_requests (requester_id, status);

CREATE INDEX shift_swap_requests_target_idx
    ON shift_swap_requests (target_id, status);

CREATE TABLE work_audit_logs (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id    INT NOT NULL DEFAULT 1,
    actor_id    UUID NOT NULL REFERENCES employees(id),
    action      TEXT NOT NULL,
    entity      TEXT NOT NULL,
    entity_id   UUID NOT NULL,
    before_json JSONB,
    after_json  JSONB,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX work_audit_logs_store_created_idx
    ON work_audit_logs (store_id, created_at DESC);
