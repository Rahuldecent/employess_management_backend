INSERT INTO users (email, password_hash, role) VALUES
  ('admin@company.com',   '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'admin'),
  ('hr@company.com',      '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'hr'),
  ('manager@company.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'manager'),
  ('john@company.com',    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'employee'),
  ('jane@company.com',    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'employee'),
  ('bob@company.com',     '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBdXIG0OhFOWmS', 'employee')
ON CONFLICT (email) DO NOTHING;