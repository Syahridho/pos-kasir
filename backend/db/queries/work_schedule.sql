-- name: GetWorkScheduleSettings :one
SELECT *
FROM work_schedule_settings
WHERE store_id = $1;

-- name: UpsertWorkScheduleSettings :one
INSERT INTO work_schedule_settings (
    store_id, schedule_enabled, holiday_enabled, swap_enabled, leave_enabled, updated_at
)
VALUES ($1, $2, $3, $4, $5, now())
ON CONFLICT (store_id) DO UPDATE
SET schedule_enabled = EXCLUDED.schedule_enabled,
    holiday_enabled = EXCLUDED.holiday_enabled,
    swap_enabled = EXCLUDED.swap_enabled,
    leave_enabled = EXCLUDED.leave_enabled,
    updated_at = now()
RETURNING *;

-- name: ListWorkShiftTemplates :many
SELECT *
FROM work_shift_templates
WHERE store_id = sqlc.arg(store_id)
  AND (sqlc.arg(only_active)::boolean = false OR is_active = true)
ORDER BY is_active DESC, start_time ASC, name ASC;

-- name: GetWorkShiftTemplate :one
SELECT *
FROM work_shift_templates
WHERE id = $1 AND store_id = $2;

-- name: InsertWorkShiftTemplate :one
INSERT INTO work_shift_templates (store_id, name, start_time, end_time, color, is_active)
VALUES ($1, $2, $3, $4, $5, true)
RETURNING *;

-- name: UpdateWorkShiftTemplate :one
UPDATE work_shift_templates
SET name = $2,
    start_time = $3,
    end_time = $4,
    color = $5,
    is_active = $6
WHERE id = $1 AND store_id = $7
RETURNING *;

-- name: ListWorkEmployees :many
SELECT id, name, email, role, status
FROM employees
WHERE store_id = $1
  AND role = 'cashier'
  AND deleted_at IS NULL
ORDER BY
    CASE WHEN status = 'active' THEN 0 ELSE 1 END,
    name ASC,
    email ASC;

-- name: GetEmployeeRoleByID :one
SELECT id, role, status
FROM employees
WHERE id = $1
  AND store_id = $2
  AND deleted_at IS NULL;

-- name: ListWorkSchedules :many
SELECT
    ws.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Karyawan')::text AS employee_name,
    e.status AS employee_status,
    COALESCE(t.name, '')::text AS template_name,
    COALESCE(t.color, '')::text AS template_color,
    COALESCE(to_char(t.start_time, 'HH24:MI'), '')::text AS template_start_time,
    COALESCE(to_char(t.end_time, 'HH24:MI'), '')::text AS template_end_time,
    COALESCE(lr.type, '')::text AS leave_type
FROM work_schedules ws
JOIN employees e ON e.id = ws.employee_id AND e.store_id = ws.store_id
LEFT JOIN work_shift_templates t ON t.id = ws.template_id AND t.store_id = ws.store_id
LEFT JOIN leave_requests lr ON lr.id = ws.leave_request_id AND lr.store_id = ws.store_id
WHERE ws.store_id = sqlc.arg(store_id)
  AND e.role = 'cashier'
  AND ws.date >= sqlc.arg(from_date)::date
  AND ws.date <= sqlc.arg(to_date)::date
ORDER BY ws.date ASC, employee_name ASC;

-- name: GetWorkScheduleByEmployeeDate :one
SELECT *
FROM work_schedules
WHERE employee_id = $1 AND date = $2 AND store_id = $3;

-- name: GetWorkScheduleByIDForUpdate :one
SELECT *
FROM work_schedules
WHERE id = $1 AND store_id = $2
FOR UPDATE;

-- name: UpsertWorkSchedule :one
INSERT INTO work_schedules (
    store_id, employee_id, date, template_id, kind, leave_request_id, created_by, updated_at
)
VALUES ($1, $2, $3, $4, $5, $6, $7, now())
ON CONFLICT (employee_id, date) DO UPDATE
SET template_id = EXCLUDED.template_id,
    kind = EXCLUDED.kind,
    leave_request_id = EXCLUDED.leave_request_id,
    created_by = EXCLUDED.created_by,
    updated_at = now()
RETURNING *;

-- name: DeleteWorkScheduleByEmployeeDate :exec
DELETE FROM work_schedules
WHERE employee_id = $1 AND date = $2 AND store_id = $3;

-- name: UpdateWorkScheduleTemplate :one
UPDATE work_schedules
SET template_id = $2,
    kind = 'shift',
    updated_at = now()
WHERE id = $1 AND store_id = $3
RETURNING *;

-- name: ListWorkHolidays :many
SELECT *
FROM work_holidays
WHERE store_id = $1
ORDER BY date ASC, name ASC;

-- name: InsertWorkHoliday :one
INSERT INTO work_holidays (store_id, date, name, note, repeat_yearly)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- name: UpdateWorkHoliday :one
UPDATE work_holidays
SET date = $2,
    name = $3,
    note = $4,
    repeat_yearly = $5
WHERE id = $1 AND store_id = $6
RETURNING *;

-- name: DeleteWorkHoliday :execrows
DELETE FROM work_holidays
WHERE id = $1 AND store_id = $2;

-- name: ListOverlappingLeaveRequests :many
SELECT id, start_date, end_date, type, status
FROM leave_requests
WHERE store_id = sqlc.arg(store_id)
  AND employee_id = sqlc.arg(employee_id)
  AND status IN ('menunggu', 'disetujui')
  AND start_date <= sqlc.arg(end_date)::date
  AND end_date >= sqlc.arg(start_date)::date;

-- name: InsertLeaveRequest :one
INSERT INTO leave_requests (
    store_id, employee_id, type, start_date, end_date, reason, attachment_url,
    status, created_by, reviewed_by, review_note, reviewed_at
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
RETURNING *;

-- name: GetLeaveRequestByIDForUpdate :one
SELECT
    lr.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Karyawan')::text AS employee_name
FROM leave_requests lr
JOIN employees e ON e.id = lr.employee_id
WHERE lr.id = $1 AND lr.store_id = $2
FOR UPDATE OF lr;

-- name: GetLeaveRequestByAttachmentURL :one
SELECT id, store_id, employee_id, attachment_url
FROM leave_requests
WHERE store_id = $1 AND attachment_url = $2
LIMIT 1;

-- name: UpdateLeaveRequestStatus :one
UPDATE leave_requests
SET status = $2,
    reviewed_by = $3,
    review_note = $4,
    reviewed_at = now()
WHERE id = $1 AND store_id = $5
RETURNING *;

-- name: ListLeaveRequests :many
SELECT
    lr.*,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Karyawan')::text AS employee_name,
    COALESCE(NULLIF(btrim(rev.name), ''), rev.email, '')::text AS reviewed_by_name
FROM leave_requests lr
JOIN employees e ON e.id = lr.employee_id
LEFT JOIN employees rev ON rev.id = lr.reviewed_by
WHERE lr.store_id = sqlc.arg(store_id)
  AND (sqlc.narg(employee_id)::uuid IS NULL OR lr.employee_id = sqlc.narg(employee_id)::uuid)
  AND (sqlc.narg(status_filter)::text IS NULL OR lr.status = sqlc.narg(status_filter)::text)
ORDER BY
    CASE WHEN lr.status = 'menunggu' THEN 0 ELSE 1 END,
    lr.created_at DESC
LIMIT 100;

-- name: ListApprovedLeavesInYear :many
SELECT
    lr.employee_id,
    COALESCE(NULLIF(btrim(e.name), ''), e.email, 'Karyawan')::text AS employee_name,
    lr.type,
    lr.start_date,
    lr.end_date
FROM leave_requests lr
JOIN employees e ON e.id = lr.employee_id
WHERE lr.store_id = sqlc.arg(store_id)
  AND e.role = 'cashier'
  AND lr.status = 'disetujui'
  AND lr.start_date <= sqlc.arg(year_end)::date
  AND lr.end_date >= sqlc.arg(year_start)::date
ORDER BY employee_name ASC, lr.start_date ASC;

-- name: InsertShiftSwapRequest :one
INSERT INTO shift_swap_requests (
    store_id, requester_id, target_id, date,
    requester_schedule_id, target_schedule_id,
    requester_template_id, target_template_id,
    reason, status, reviewed_by, review_note
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
RETURNING *;

-- name: GetShiftSwapRequestByIDForUpdate :one
SELECT *
FROM shift_swap_requests
WHERE id = $1 AND store_id = $2
FOR UPDATE;

-- name: UpdateShiftSwapRequestStatus :one
UPDATE shift_swap_requests
SET status = $2,
    reviewed_by = $3,
    review_note = $4
WHERE id = $1 AND store_id = $5
RETURNING *;

-- name: ListShiftSwapRequests :many
SELECT
    sr.*,
    COALESCE(NULLIF(btrim(req.name), ''), req.email, 'Karyawan')::text AS requester_name,
    COALESCE(NULLIF(btrim(tgt.name), ''), tgt.email, 'Karyawan')::text AS target_name,
    COALESCE(rt.name, '')::text AS requester_shift_name,
    COALESCE(rt.color, '')::text AS requester_shift_color,
    COALESCE(tt.name, '')::text AS target_shift_name,
    COALESCE(tt.color, '')::text AS target_shift_color
FROM shift_swap_requests sr
JOIN employees req ON req.id = sr.requester_id
JOIN employees tgt ON tgt.id = sr.target_id
LEFT JOIN work_shift_templates rt ON rt.id = sr.requester_template_id
LEFT JOIN work_shift_templates tt ON tt.id = sr.target_template_id
WHERE sr.store_id = sqlc.arg(store_id)
  AND (sqlc.narg(involves_employee_id)::uuid IS NULL
       OR sr.requester_id = sqlc.narg(involves_employee_id)::uuid
       OR sr.target_id = sqlc.narg(involves_employee_id)::uuid)
ORDER BY sr.created_at DESC
LIMIT 100;

-- name: InsertWorkAuditLog :one
INSERT INTO work_audit_logs (
    store_id, actor_id, action, entity, entity_id, before_json, after_json
)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING id;
