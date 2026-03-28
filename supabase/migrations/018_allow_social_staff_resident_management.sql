-- =============================================================================
-- Migration: 018_allow_social_staff_resident_management.sql
-- Description:
-- Allow Social Service staff (and heads) to add/update resident records.
-- This enables add/edit resident, ward/bed transfer, and staff reassignment flows
-- for social unit staff users.
-- =============================================================================

-- Replace old INSERT policy limited to social_head only.
DROP POLICY IF EXISTS "Social head can add residents" ON residents;
DROP POLICY IF EXISTS "Social service team can add residents" ON residents;

CREATE POLICY "Social service team can add residents"
ON residents FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM profiles p
        WHERE p.id = auth.uid()
          AND p.is_active = true
          AND (
              p.role = 'social_head'
              OR p.role = 'social_staff'
              OR (p.role = 'head' AND p.unit = 'social')
              OR (p.role = 'staff' AND p.unit = 'social')
          )
    )
);

-- Replace old UPDATE policy to include social service staff.
DROP POLICY IF EXISTS "Authorized users can update residents" ON residents;

CREATE POLICY "Authorized users can update residents"
ON residents FOR UPDATE
USING (
    EXISTS (
        SELECT 1
        FROM profiles p
        WHERE p.id = auth.uid()
          AND p.is_active = true
          AND (
              p.role = 'super_admin'
              OR p.role = 'social_head'
              OR p.role = 'social_staff'
              OR (p.role = 'head' AND p.unit = 'social')
              OR (p.role = 'staff' AND p.unit = 'social')
          )
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM profiles p
        WHERE p.id = auth.uid()
          AND p.is_active = true
          AND (
              p.role = 'super_admin'
              OR p.role = 'social_head'
              OR p.role = 'social_staff'
              OR (p.role = 'head' AND p.unit = 'social')
              OR (p.role = 'staff' AND p.unit = 'social')
          )
    )
);
