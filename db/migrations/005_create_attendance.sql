CREATE TABLE IF NOT EXISTS attendance (
  id           SERIAL       PRIMARY KEY,
  employee_id  INT          NOT NULL REFERENCES employees(id)
                            ON DELETE CASCADE,
  work_date    DATE         NOT NULL,
  check_in     TIMETZ,
  check_out    TIMETZ,

  status       VARCHAR(20)  NOT NULL DEFAULT 'present'
                            CHECK (status IN (
                              'present', 'absent',
                              'late', 'half_day', 'remote'
                            )),

  -- computed: check_out - check_in in minutes
  worked_minutes INT        GENERATED ALWAYS AS (
    CASE WHEN check_in IS NOT NULL AND check_out IS NOT NULL
    THEN EXTRACT(EPOCH FROM (check_out::time - check_in::time))::INT / 60
    ELSE NULL END
  ) STORED,

  note         TEXT,
  created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

  -- one record per employee per day
  UNIQUE (employee_id, work_date)
);

CREATE INDEX idx_attendance_employee ON attendance(employee_id);
CREATE INDEX idx_attendance_date     ON attendance(work_date);
CREATE INDEX idx_attendance_status   ON attendance(status);