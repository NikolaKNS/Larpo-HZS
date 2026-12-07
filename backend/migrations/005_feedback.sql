CREATE TABLE feedback_submissions (
  runner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  submission_id UUID NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('bug', 'suggestion')),
  message TEXT NOT NULL CHECK (char_length(btrim(message)) BETWEEN 1 AND 1000),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (runner_id, submission_id)
);
