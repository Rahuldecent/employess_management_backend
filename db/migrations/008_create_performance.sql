CREATE TABLE IF NOT EXISTS performance_reviews (
  id              SERIAL        PRIMARY KEY,
  employee_id     INT           NOT NULL REFERENCES employees(id)
                                ON DELETE CASCADE,
  reviewer_id     INT           NOT NULL REFERENCES employees(id)
                                ON DELETE CASCADE,

  period_year     INT           NOT NULL,
  period_quarter  INT           CHECK (period_quarter BETWEEN 1 AND 4),

  overall_score   NUMERIC(3,1)  CHECK (overall_score BETWEEN 0 AND 10),
  comments        TEXT,

  status          VARCHAR(20)   NOT NULL DEFAULT 'draft'
                                CHECK (status IN (
                                  'draft', 'submitted', 'acknowledged'
                                )),

  submitted_at    TIMESTAMPTZ,
  acknowledged_at TIMESTAMPTZ,
  created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

  UNIQUE (employee_id, reviewer_id, period_year, period_quarter)
);

-- individual KPI / goal items inside a review
CREATE TABLE IF NOT EXISTS review_goals (
  id          SERIAL        PRIMARY KEY,
  review_id   INT           NOT NULL REFERENCES performance_reviews(id)
                            ON DELETE CASCADE,
  goal        TEXT          NOT NULL,
  score       NUMERIC(3,1)  CHECK (score BETWEEN 0 AND 10),
  weight      INT           DEFAULT 1,  -- relative importance of goal
  comments    TEXT,
  created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_reviews_employee ON performance_reviews(employee_id);
CREATE INDEX idx_reviews_reviewer ON performance_reviews(reviewer_id);
CREATE INDEX idx_reviews_period   ON performance_reviews(period_year, period_quarter);