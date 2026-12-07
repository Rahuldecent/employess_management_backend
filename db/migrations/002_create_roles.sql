-- Granular permission system
-- resource = 'employees' | 'payroll' | 'leaves' | 'attendance' | 'reviews'
-- action   = 'read' | 'write' | 'delete'

CREATE TABLE IF NOT EXISTS roles (
  id          SERIAL        PRIMARY KEY,
  name        VARCHAR(50)   NOT NULL UNIQUE,
  description TEXT,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS role_permissions (
  id        SERIAL       PRIMARY KEY,
  role_id   INT          NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  resource  VARCHAR(50)  NOT NULL,
  action    VARCHAR(20)  NOT NULL
                         CHECK (action IN ('read', 'write', 'delete')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (role_id, resource, action)
);

CREATE INDEX idx_role_permissions_role
  ON role_permissions(role_id);