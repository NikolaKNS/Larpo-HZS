ALTER TABLE users ADD COLUMN password_hash TEXT;

CREATE TABLE runner_sessions (
  token_hash TEXT PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '30 days')
);

CREATE INDEX runner_sessions_user_idx ON runner_sessions (user_id);
