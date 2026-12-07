INSERT INTO positions (department_id, title, level, base_salary)
SELECT d.id, p.title, p.level, p.base_salary
FROM departments d
JOIN (
  VALUES
  -- Engineering
  ('Engineering', 'Software Engineer',        'junior', 45000.00),
  ('Engineering', 'Software Engineer',        'mid',    65000.00),
  ('Engineering', 'Senior Software Engineer', 'senior', 90000.00),
  ('Engineering', 'Tech Lead',               'lead',   110000.00),
  ('Engineering', 'Engineering Manager',      'head',   130000.00),
  -- Human Resources
  ('Human Resources', 'HR Officer',    'junior', 35000.00),
  ('Human Resources', 'HR Specialist', 'mid',    50000.00),
  ('Human Resources', 'HR Manager',    'head',   80000.00),
  -- Finance
  ('Finance', 'Accountant',       'junior', 40000.00),
  ('Finance', 'Senior Accountant', 'senior', 65000.00),
  ('Finance', 'Finance Manager',   'head',   95000.00),
  -- Marketing
  ('Marketing', 'Marketing Executive', 'junior', 38000.00),
  ('Marketing', 'Marketing Manager',   'head',   85000.00),
  -- Operations
  ('Operations', 'Operations Executive', 'mid',  45000.00),
  ('Operations', 'Operations Manager',   'head', 90000.00),
  -- Sales
  ('Sales', 'Sales Executive', 'junior', 35000.00),
  ('Sales', 'Sales Manager',   'head',   80000.00)
) AS p(dept_name, title, level, base_salary)
  ON d.name = p.dept_name;