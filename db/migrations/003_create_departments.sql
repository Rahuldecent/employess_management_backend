CREATE TABLE IF NOT EXISTS departments (
  id          SERIAL        PRIMARY KEY,
  name        VARCHAR(100)  NOT NULL UNIQUE,
  code        VARCHAR(10)   UNIQUE,   -- e.g. 'ENG', 'HR', 'FIN'
  description TEXT,

  -- set after employees table is created (circular ref handled below)
  manager_id  INT,

  is_active   BOOLEAN       NOT NULL DEFAULT true,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS positions (
  id             SERIAL        PRIMARY KEY,
  department_id  INT           NOT NULL REFERENCES departments(id)
                               ON DELETE CASCADE,
  title          VARCHAR(100)  NOT NULL,
  level          VARCHAR(20)
                 CHECK (level IN (
                   'intern', 'junior', 'mid',
                   'senior', 'lead', 'head'
                 )),
  base_salary    NUMERIC(12,2) NOT NULL DEFAULT 0,
  created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  UNIQUE (department_id, title)
);

CREATE INDEX idx_positions_department
  ON positions(department_id);