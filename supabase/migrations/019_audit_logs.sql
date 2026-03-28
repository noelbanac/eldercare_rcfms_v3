-- 019: Audit Logs table
-- Tracks key user actions and system events for the Super Admin audit trail.

CREATE TABLE IF NOT EXISTS audit_logs (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  action       text NOT NULL,
  details      text,
  user_id      uuid REFERENCES profiles(id) ON DELETE SET NULL,
  user_email   text,
  user_name    text,
  resource_type text,
  resource_id  text,
  created_at   timestamptz NOT NULL DEFAULT now()
);

-- Index for common query patterns
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id    ON audit_logs (user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_action     ON audit_logs (action);

-- RLS: Super Admin can read all logs; authenticated users can insert their own logs
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "super_admin_read_audit_logs"
  ON audit_logs FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = auth.uid() AND role = 'super_admin'
    )
  );

CREATE POLICY "authenticated_insert_audit_logs"
  ON audit_logs FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');
