CREATE TABLE IF NOT EXISTS employees (
  id             SERIAL        PRIMARY KEY,

  -- link to auth account (nullable — employee can exist without login)
  user_id        INT           UNIQUE REFERENCES users(id)
                               ON DELETE SET NULL,

  department_id  INT           REFERENCES departments(id)
                               ON DELETE SET NULL,

  position_id    INT           REFERENCES positions(id)
                               ON DELETE SET NULL,

  -- self-referencing FK — builds the org chart tree
  manager_id     INT           REFERENCES employees(id)
                               ON DELETE SET NULL,

  -- RegisterPage collects these two fields
  first_name     VARCHAR(100)  NOT NULL,
  last_name      VARCHAR(100)  NOT NULL,

  phone          VARCHAR(20),
  address        TEXT,
  date_of_birth  DATE,
  gender         VARCHAR(10)
                 CHECK (gender IN ('male', 'female', 'other')),
  avatar_url     TEXT,

  hire_date      DATE          NOT NULL DEFAULT CURRENT_DATE,
  end_date       DATE,         -- null = still employed

  status         VARCHAR(20)   NOT NULL DEFAULT 'active'
                               CHECK (status IN (
                                 'active', 'inactive',
                                 'on_leave', 'terminated'
                               )),

  emergency_contact_name  VARCHAR(100),
  emergency_contact_phone VARCHAR(20),

  created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- Now add the FK from departments → employees (circular ref)
ALTER TABLE departments
  ADD CONSTRAINT fk_dept_manager
  FOREIGN KEY (manager_id) REFERENCES employees(id)
  ON DELETE SET NULL;

CREATE INDEX idx_employees_user       ON employees(user_id);
CREATE INDEX idx_employees_department ON employees(department_id);
CREATE INDEX idx_employees_manager    ON employees(manager_id);
CREATE INDEX idx_employees_status     ON employees(status);