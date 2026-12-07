-- Aligns with: RegisterPage (email, password)
--              LoginPage   (email, password)
--              Navbar      (isLoggedIn check via token)

CREATE TABLE IF NOT EXISTS users (
  id            SERIAL        PRIMARY KEY,
  email         VARCHAR(255)  NOT NULL UNIQUE,
  password_hash TEXT          NOT NULL,

  -- role drives what the user sees after login
  -- RegisterPage defaults new users to 'employee'
  role          VARCHAR(20)   NOT NULL DEFAULT 'employee'
                              CHECK (role IN (
                                'admin', 'hr', 'manager', 'employee'
                              )),

  is_active     BOOLEAN       NOT NULL DEFAULT true,

  -- token metadata (for logout / session invalidation)
  last_login_at TIMESTAMPTZ,
  created_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_users_email
  ON users(email);

CREATE INDEX idx_users_role
  ON users(role);