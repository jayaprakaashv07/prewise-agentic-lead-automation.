# Migration and deployment notes

## Exported files
The JSON files in `workflows/` were generated from the saved draft versions in the current n8n account (not from the previous account). Credentials appear only as `{id, name}` references. A scan for API-key, bearer-token, JWT, password and Supabase-URL patterns found no matches. This is a pattern scan, not a guarantee; review the files before publishing the repository.

## Steps on a destination instance
1. Import all nine JSON files.
2. Create credentials: `Supabase account` (Supabase API), `OpenRouter account` (OpenRouter API), `Header Auth account` (Header Auth; choose the header name and a strong secret). Attach them to the nodes (credential IDs in the exports will not match).
3. Remap Execute Workflow IDs: WF01/WF02 -> WF03; WF03 -> WF04 and WF05; WF05 -> WF06 and WF07; WF09 -> WF04.
4. Confirm Supabase tables `leads`, `lead_events`, `followup_jobs`, `human_review_queue` and their real constraints: unique on `normalized_email`/`normalized_phone`, boolean `leads.contact_consent`, accepted status/priority values and casing (WF05 writes lowercase `lead_status`; other tables use uppercase).
5. Add OpenRouter credit and confirm the model `google/gemini-4-hydrogen` is available to the account (it was returned by the OpenRouter public model list and answered four V2 calls, but then HTTP 402 occurred).
6. Publish WF03-WF07 (sub-workflows must be published for Execute Workflow calls to succeed), then WF08, then set WF08 as the error workflow on the other workflows. Publish WF01/WF02 last and re-copy webhook URLs.
7. Make callers send the Header Auth header. Instagram payloads must include consent, or those leads will be suppressed by WF03.
8. Check IST schedules (WF07 hourly, WF08 every 30 min) against the instance timezone.
9. Build or connect a follow-up sender (none exists).

## Test data left in Supabase
Synthetic records from runtime tests were not deleted: leads `Alpha`/`Beta` (example.com), one follow-up job, one review row (APPROVED) and several `lead_events`. Remove manually if undesired.
