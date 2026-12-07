INSERT INTO leave_types (name, max_days_per_year, is_paid) VALUES
  ('Annual Leave',      14, true),
  ('Sick Leave',        10, true),
  ('Maternity Leave',   90, true),
  ('Paternity Leave',    7, true),
  ('Unpaid Leave',      30, false),
  ('Emergency Leave',    3, true),
  ('Public Holiday',    12, true)
ON CONFLICT (name) DO NOTHING;