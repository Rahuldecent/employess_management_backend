CREATE TABLE IF NOT EXISTS leave_types (
  id                  SERIAL       PRIMARY KEY,
  name                VARCHAR(50)  NOT NULL UNIQUE,
  max_days_per_year   INT          NOT NULL DEFAULT 0,
  is_paid             BOOLEAN      NOT NULL DEFAULT true,
  carry_forward       BOOLEAN      NOT NULL DEFAULT false,
  description         TEXT,
  created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS leave_requests (
  id              SERIAL       PRIMARY KEY,
  employee_id     INT          NOT NULL REFERENCES employees(id)
                               ON DELETE CASCADE,
  leave_type_id   INT          NOT NULL REFERENCES leave_types(id),
  approved_by     INT          REFERENCES employees(id)
                               ON DELETE SET NULL,

  start_date      DATE         NOT NULL,
  end_date        DATE         NOT NULL,
  total_days      INT          NOT NULL,
  reason          TEXT,

  status          VARCHAR(20)  NOT NULL DEFAULT 'pending'
                               CHECK (status IN (
                                 'pending', 'approved',
                                 'rejected', 'cancelled'
                               )),

  rejection_reason TEXT,
  approved_at      TIMESTAMPTZ,
  created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

  CHECK (end_date >= start_date)
);

-- tracks remaining leave days per employee per year
CREATE TABLE IF NOT EXISTS leave_balances (
  id             SERIAL  PRIMARY KEY,
  employee_id    INT     NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
  leave_type_id  INT     NOT NULL REFERENCES leave_types(id),
  year           INT     NOT NULL,
  total_days     INT     NOT NULL DEFAULT 0,
  used_days      INT     NOT NULL DEFAULT 0,
  remaining_days INT     GENERATED ALWAYS AS (total_days - used_days) STORED,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (employee_id, leave_type_id, year)
);

CREATE INDEX idx_leave_requests_employee ON leave_requests(employee_id);
CREATE INDEX idx_leave_requests_status   ON leave_requests(status);
CREATE INDEX idx_leave_balances_employee ON leave_balances(employee_id);