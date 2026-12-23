CREATE TABLE IF NOT EXISTS triaged_emails (
  id BIGSERIAL PRIMARY KEY,
  message_id TEXT UNIQUE NOT NULL,
  thread_id TEXT NOT NULL,
  sender_email TEXT NOT NULL,
  subject TEXT NOT NULL,
  intent TEXT NOT NULL CHECK (intent IN ('sales', 'support', 'billing', 'spam')),
  urgency TEXT NOT NULL CHECK (urgency IN ('low', 'medium', 'high')),
  confidence NUMERIC(3, 2) NOT NULL DEFAULT 0.50,
  summary TEXT,
  extracted_entities JSONB NOT NULL DEFAULT '{}'::jsonb,
  draft_reply TEXT,
  status TEXT NOT NULL DEFAULT 'awaiting_review',
  received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_triaged_emails_intent ON triaged_emails (intent, urgency);
CREATE INDEX IF NOT EXISTS idx_triaged_emails_status ON triaged_emails (status);
