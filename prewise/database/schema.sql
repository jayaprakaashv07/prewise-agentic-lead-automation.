-- Prewise: column inventory inferred from the nine workflow exports.
--
-- THIS IS NOT THE ACTUAL DATABASE SCHEMA.
-- The live Supabase schema was not read (no database call was allowed during this packaging step)
-- and no schema file was available in the workspace. Types, defaults, constraints, indexes and RLS
-- policies are therefore UNKNOWN here. Replace this file with the real DDL before submission, e.g.
--   supabase db dump --schema public -f database/schema.sql
-- or pg_dump --schema-only from the Supabase project. Nothing below is executable DDL on purpose.
--
-- Tables and columns the workflows write (W) or filter on (F):

-- table: leads
--   written: full_name, email, normalized_email, phone, normalized_phone, source, source_lead_id, message, contact_consent, company, website, qualification, lead_score, lead_temperature, lead_status, budget, urgency, business_need, purchase_intent, service_fit, decision_maker
--   filtered/read by: source, source_lead_id, normalized_email, normalized_phone, id

-- table: lead_events
--   written: lead_id, event_type, event_data
--   filtered/read by: -

-- table: followup_jobs
--   written: lead_id, channel, scheduled_at, timezone, status, attempt_count, max_attempts, payload
--   filtered/read by: lead_id, status, id

-- table: human_review_queue
--   written: lead_id, reason, priority, status, review_data, reviewer, reviewer_notes, reviewed_at
--   filtered/read by: id, status

-- Columns also read from rows but not written by these workflows (seen in code): leads.id, leads.opted_out, leads.created_at, leads.updated_at,
--   followup_jobs.id/attempt_count/max_attempts/updated_at/created_at/scheduled_at/timezone/payload, human_review_queue.id/created_at.
-- Assumed (unverified) constraints: unique on leads.normalized_email / leads.normalized_phone (duplicate-insert handling relies on one);
--   status/priority value sets: followup_jobs.status PENDING|FAILED..., human_review_queue.status PENDING|IN_REVIEW|APPROVED|REJECTED|CLOSED, priority LOW|NORMAL|HIGH|URGENT.
