INSERT INTO employees (
  user_id, department_id, position_id,
  first_name, last_name, phone, hire_date, status
)
SELECT
  u.id,
  d.id  AS department_id,
  p.id  AS position_id,
  e.first_name,
  e.last_name,
  e.phone,
  e.hire_date::DATE,
  'active'
FROM (
  VALUES
  ('admin@company.com',   'Human Resources', 'HR Manager',            'Alice',  'Smith',   '+1-555-0101', '2019-01-15'),
  ('hr@company.com',      'Human Resources', 'HR Specialist',         'Brian',  'Johnson', '+1-555-0102', '2020-03-01'),
  ('manager@company.com', 'Engineering',     'Engineering Manager',   'Carol',  'Williams','+1-555-0103', '2018-06-10'),
  ('john@company.com',    'Engineering',     'Software Engineer',     'John',   'Doe',     '+1-555-0104', '2022-09-01'),
  ('jane@company.com',    'Engineering',     'Senior Software Engineer','Jane',  'Davis',   '+1-555-0105', '2021-04-15'),
  ('bob@company.com',     'Finance',         'Accountant',            'Bob',    'Wilson',  '+1-555-0106', '2023-02-20')
) AS e(email, dept_name, position_title, first_name, last_name, phone, hire_date)
JOIN users        u ON u.email = e.email
JOIN departments  d ON d.name  = e.dept_name
JOIN positions    p ON p.title = e.position_title
ON CONFLICT (user_id) DO NOTHING;

-- Set Carol (manager) as the manager of John and Jane
UPDATE employees
SET    manager_id = (
  SELECT e.id FROM employees e
  JOIN   users u ON u.id = e.user_id
  WHERE  u.email = 'manager@company.com'
)
WHERE  user_id IN (
  SELECT id FROM users
  WHERE  email IN ('john@company.com', 'jane@company.com')
);