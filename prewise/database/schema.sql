
-- PREWISE AGENTIC LEAD AUTOMATION SYSTEM
-- Database setup: six core tables

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. LEADS
CREATE TABLE IF NOT EXISTS public.leads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT,
    email TEXT,
    normalized_email TEXT,
    phone TEXT,
    normalized_phone TEXT,
    company TEXT,
    website TEXT,
    source TEXT NOT NULL,
    source_lead_id TEXT,
    message TEXT,
    budget TEXT,
    urgency TEXT,
    business_need TEXT,
    decision_maker BOOLEAN,
    purchase_intent TEXT,
    service_fit TEXT,
    contact_consent BOOLEAN DEFAULT FALSE,
    opted_out BOOLEAN DEFAULT FALSE,
    qualification JSONB DEFAULT '{}'::jsonb,
    lead_score INTEGER DEFAULT 0 CHECK (lead_score BETWEEN 0 AND 100),
    lead_temperature TEXT DEFAULT 'COLD'
        CHECK (lead_temperature IN ('HOT', 'WARM', 'COLD')),
    lead_status TEXT DEFAULT 'NEW',
    assigned_to TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. LEAD EVENTS
CREATE TABLE IF NOT EXISTS public.lead_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lead_id UUID REFERENCES public.leads(id) ON DELETE CASCADE,
    event_type TEXT NOT NULL,
    event_data JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. IDEMPOTENCY KEYS
CREATE TABLE IF NOT EXISTS public.idempotency_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    idempotency_key TEXT NOT NULL UNIQUE,
    source TEXT,
    lead_id UUID REFERENCES public.leads(id) ON DELETE SET NULL,
    status TEXT DEFAULT 'PROCESSING'
        CHECK (status IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    response_data JSONB DEFAULT '{}'::jsonb,
    expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '7 days'),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. FOLLOW-UP JOBS
CREATE TABLE IF NOT EXISTS public.followup_jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lead_id UUID REFERENCES public.leads(id) ON DELETE CASCADE,
    channel TEXT NOT NULL DEFAULT 'EMAIL',
    scheduled_at TIMESTAMPTZ NOT NULL,
    timezone TEXT DEFAULT 'Asia/Kolkata',
    status TEXT DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'PROCESSING', 'SENT', 'FAILED', 'CANCELLED')),
    attempt_count INTEGER DEFAULT 0,
    max_attempts INTEGER DEFAULT 3,
    payload JSONB DEFAULT '{}'::jsonb,
    last_error TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. HUMAN REVIEW QUEUE
CREATE TABLE IF NOT EXISTS public.human_review_queue (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lead_id UUID REFERENCES public.leads(id) ON DELETE CASCADE,
    reason TEXT NOT NULL,
    priority TEXT DEFAULT 'NORMAL'
        CHECK (priority IN ('LOW', 'NORMAL', 'HIGH', 'URGENT')),
    status TEXT DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'CLOSED')),
    review_data JSONB DEFAULT '{}'::jsonb,
    reviewer TEXT,
    reviewer_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ
);

-- 6. DELIVERY ATTEMPTS
CREATE TABLE IF NOT EXISTS public.delivery_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lead_id UUID REFERENCES public.leads(id) ON DELETE SET NULL,
    followup_job_id UUID REFERENCES public.followup_jobs(id) ON DELETE SET NULL,
    channel TEXT NOT NULL,
    destination TEXT,
    status TEXT NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'SUCCESS', 'FAILED')),
    attempt_number INTEGER DEFAULT 1,
    provider_response JSONB DEFAULT '{}'::jsonb,
    error_message TEXT,
    attempted_at TIMESTAMPTZ DEFAULT NOW()
);

-- INDEXES FOR PERFORMANCE

CREATE INDEX IF NOT EXISTS idx_leads_email
ON public.leads(normalized_email);

CREATE INDEX IF NOT EXISTS idx_leads_phone
ON public.leads(normalized_phone);

CREATE INDEX IF NOT EXISTS idx_leads_temperature
ON public.leads(lead_temperature);

CREATE INDEX IF NOT EXISTS idx_leads_created
ON public.leads(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_lead_events_lead
ON public.lead_events(lead_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_followup_due
ON public.followup_jobs(status, scheduled_at);

CREATE INDEX IF NOT EXISTS idx_review_status
ON public.human_review_queue(status, priority);

CREATE INDEX IF NOT EXISTS idx_delivery_lead
ON public.delivery_attempts(lead_id, attempted_at DESC);

CREATE INDEX IF NOT EXISTS idx_idempotency_expiry
ON public.idempotency_keys(expires_at);

-- ENABLE ROW LEVEL SECURITY
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lead_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.idempotency_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.followup_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.human_review_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.delivery_attempts ENABLE ROW LEVEL SECURITY;
