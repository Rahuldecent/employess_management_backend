CREATE TABLE IF NOT EXISTS payroll (
  id            SERIAL        PRIMARY KEY,
  employee_id   INT           NOT NULL REFERENCES employees(id)
                              ON DELETE CASCADE,

  period_start  DATE          NOT NULL,
  period_end    DATE          NOT NULL,

  base_salary   NUMERIC(12,2) NOT NULL,
  allowances    NUMERIC(12,2) NOT NULL DEFAULT 0,
  deductions    NUMERIC(12,2) NOT NULL DEFAULT 0,
  tax           NUMERIC(12,2) NOT NULL DEFAULT 0,

  -- auto-computed: base + allowances - deductions - tax
  net_salary    NUMERIC(12,2) GENERATED ALWAYS AS
                  (base_salary + allowances - deductions - tax)
                STORED,

  status        VARCHAR(20)   NOT NULL DEFAULT 'draft'
                              CHECK (status IN (
                                'draft', 'approved', 'paid'
                              )),

  payment_method VARCHAR(20)  DEFAULT 'bank_transfer'
                              CHECK (payment_method IN (
                                'bank_transfer', 'cash', 'cheque'
                              )),

  paid_at       TIMESTAMPTZ,
  notes         TEXT,
  created_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

  -- one payroll record per employee per period
  UNIQUE (employee_id, period_start, period_end),
  CHECK (period_end > period_start)
);

-- itemised breakdown: Transport, Tax, Health Insurance, Bonus etc.
CREATE TABLE IF NOT EXISTS payroll_items (
  id          SERIAL        PRIMARY KEY,
  payroll_id  INT           NOT NULL REFERENCES payroll(id)
                            ON DELETE CASCADE,
  type        VARCHAR(20)   NOT NULL
                            CHECK (type IN ('allowance', 'deduction')),
  label       VARCHAR(100)  NOT NULL,
  amount      NUMERIC(12,2) NOT NULL,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_payroll_employee ON payroll(employee_id);
CREATE INDEX idx_payroll_period   ON payroll(period_start, period_end);
CREATE INDEX idx_payroll_status   ON payroll(status);