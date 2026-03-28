-- Migration: Fix form re-save permissions for "For Signing" forms
-- 
-- Issue: When a user saves a form "For Signing" (status='submitted'), then
-- re-opens it to change digital signatures and tries to save again, they get
-- an authorization error because:
--   1. The form_submissions UPDATE policy only allows 'draft' and 'returned'
--   2. The form_signatures table has no UPDATE policy, so upsert fails on
--      the ON CONFLICT UPDATE clause when the signature already exists
--
-- Fix:
--   1. Update the submitter's UPDATE policy on form_submissions to allow
--      'submitted' status (for-signing forms that haven't been approved yet)
--   2. Add an UPDATE policy on form_signatures so signatures can be replaced

-- 1. Fix form_submissions: allow submitters to update their own 'submitted' forms
DROP POLICY IF EXISTS "Staff can update own drafts or returned forms" ON form_submissions;

CREATE POLICY "Staff can update own drafts or returned forms"
ON form_submissions FOR UPDATE
USING (
    submitted_by = auth.uid() AND status IN ('draft', 'returned', 'submitted')
)
WITH CHECK (
    submitted_by = auth.uid()
);

-- 2. Add UPDATE policy on form_signatures: signers can update their own signatures
CREATE POLICY "Users can update their own signature"
    ON form_signatures FOR UPDATE
    USING (signer_id = auth.uid())
    WITH CHECK (signer_id = auth.uid());
