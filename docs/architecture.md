# Architecture

```
WF01 Instagram webhook --\
                          +--> insert lead (Supabase leads) --> WF03 --> [suppressed? log lead_suppressed, stop]
WF02 Website webhook   --/                                         |
                                                                    v
                                                      WF04 (OpenRouter -> validated JSON | fallback)
                                                                    |
                                                                    v
                                                      WF05 (score, temperature, route; updates lead)
                                                       |-- opted_out   -> stop
                                                       |-- human_review -> WF07 (human_review_queue)
                                                       '-- follow_up    -> WF06 (followup_jobs, PENDING)
WF07 reviewer webhook (Header Auth) -> approve/reject PENDING|IN_REVIEW reviews only
WF07 hourly: PENDING reviews older than 24h -> IN_REVIEW / URGENT
WF08: error trigger -> lead_events; every 30 min FAILED jobs -> attempt_count+1 (cap 3)
WF09: manual evaluation harness -> WF04 (30 leads x V1/V2) -> metrics -> lead_events
```

## Design decisions
- The model only extracts facts; scoring, temperature and routing are deterministic (WF05).
- Lead text is untrusted: truncated, angle brackets stripped, wrapped in `<untrusted_lead_data>`, plus regex injection/sensitive checks in WF04 and routing of flagged leads to human review.
- WF03 fails closed: processing continues only when the stored lead has `contact_consent === true`, is not opted out, and the row is readable.
- Duplicate handling: pre-check by normalized email/phone, plus an insert-error classifier for unique-constraint conflicts (requires a DB unique constraint, unverified).
- Follow-up jobs are created with `attempt_count 0`, `max_attempts 3`, timezone `Asia/Kolkata`, business hours 09:00-18:00 IST Mon-Sat. WF06 has a pending-job duplicate guard.
- WF08 is the only place that increments `attempt_count`; jobs at the limit stay FAILED. No sender exists in this system.
- Webhooks (WF01, WF02, WF07) use n8n Header Auth with credential `Header Auth account`. The n8n Webhook node (v2.3) does not support a "Custom Auth" mode.
- Sub-workflow calls use workflow IDs; they must be remapped after import.

## Visual Workflow Diagram

```mermaid
flowchart TD
    A["Instagram Lead Capture (WF01)"] --> C["Supabase: Store Lead"]
    B["Website Lead Capture (WF02)"] --> C

    C --> D["Shared Processing Engine (WF03)"]
    D --> E{"Consent valid?"}

    E -->|No| F["Log Suppression Event"]
    F --> G["Stop Processing"]

    E -->|Yes| H["AI Qualification (WF04)"]
    H --> I["Validate Structured Output"]
    I --> J["Lead Scoring and Routing (WF05)"]

    J --> K{"Decision Route"}

    K -->|HOT / WARM / COLD follow-up| L["Follow-up Scheduler (WF06)"]
    L --> M["Create Pending Follow-up Job"]

    K -->|Human Review| N["Human Review (WF07)"]
    N --> O["Approve / Reject / Escalate"]

    K -->|Opted Out| P["Stop Contact"]

    Q["Error Handling (WF08)"] -.-> R["Log Errors and Retry Eligible Jobs"]

    S["Evaluation Harness (WF09)"] --> T["Synthetic Dataset and Metrics"]
    T --> H
```

**Important:** WF06 currently creates scheduled jobs only. It does not send emails or messages. WF08 retry and error-trigger integration is not fully verified.
