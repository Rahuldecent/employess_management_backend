INSERT INTO departments (name) VALUES
  ('Engineering'),
  ('Human Resources'),
  ('Finance'),
  ('Marketing'),
  ('Operations'),
  ('Sales'),
  ('Legal')
ON CONFLICT (name) DO NOTHING;