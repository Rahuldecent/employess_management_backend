INSERT INTO roles (name, description) VALUES
  ('admin',    'Full system access'),
  ('hr',       'Manage employees, payroll and leaves'),
  ('manager',  'Manage own team, approve leaves and reviews'),
  ('employee', 'View own profile, submit leave requests')
ON CONFLICT (name) DO NOTHING;

-- Permissions per role
INSERT INTO role_permissions (role_id, resource, action)
SELECT r.id, p.resource, p.action
FROM roles r
CROSS JOIN (
  VALUES
  -- admin gets everything
  ('admin', 'employees',  'read'),
  ('admin', 'employees',  'write'),
  ('admin', 'employees',  'delete'),
  ('admin', 'payroll',    'read'),
  ('admin', 'payroll',    'write'),
  ('admin', 'leaves',     'read'),
  ('admin', 'leaves',     'write'),
  ('admin', 'attendance', 'read'),
  ('admin', 'attendance', 'write'),
  ('admin', 'reviews',    'read'),
  ('admin', 'reviews',    'write'),
  -- hr
  ('hr', 'employees',  'read'),
  ('hr', 'employees',  'write'),
  ('hr', 'payroll',    'read'),
  ('hr', 'payroll',    'write'),
  ('hr', 'leaves',     'read'),
  ('hr', 'leaves',     'write'),
  ('hr', 'attendance', 'read'),
  ('hr', 'attendance', 'write'),
  -- manager
  ('manager', 'employees',  'read'),
  ('manager', 'leaves',     'read'),
  ('manager', 'leaves',     'write'),
  ('manager', 'attendance', 'read'),
  ('manager', 'reviews',    'read'),
  ('manager', 'reviews',    'write'),
  -- employee
  ('employee', 'employees',  'read'),
  ('employee', 'leaves',     'read'),
  ('employee', 'leaves',     'write'),
  ('employee', 'attendance', 'read')
) AS p(role_name, resource, action)
WHERE r.name = p.role_name
ON CONFLICT (role_id, resource, action) DO NOTHING;