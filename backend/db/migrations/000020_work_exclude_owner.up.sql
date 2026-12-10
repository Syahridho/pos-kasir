DELETE FROM shift_swap_requests
WHERE requester_id IN (SELECT id FROM employees WHERE role = 'owner')
   OR target_id IN (SELECT id FROM employees WHERE role = 'owner');

DELETE FROM work_schedules
WHERE employee_id IN (SELECT id FROM employees WHERE role = 'owner');

DELETE FROM leave_requests
WHERE employee_id IN (SELECT id FROM employees WHERE role = 'owner');
