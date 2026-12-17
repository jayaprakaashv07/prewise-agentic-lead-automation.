# Prewise Agentic AI Lead Automation System

Nine n8n workflows that capture leads (Instagram and website), qualify them with an LLM, score and route them deterministically, schedule follow-up jobs, queue risky leads for human review, and recover from errors. Supabase is the data store; OpenRouter is the model provider.

**Status: unpublished draft set. Not production-ready.** Static validation passes for all nine workflows. Runtime testing was partial (see `documentation/test-report.md`).

## Layout
| Path | Content |
|---|---|
| `workflows/` | Nine n8n workflow JSON exports (credential references by name/id only, no secret values) |
| `database/schema.sql` | Column inventory inferred from the workflows. **Not the real DDL.** Replace with a dump of the live schema |
| `prompts/` | WF04 system prompts V1 and V2 |
| `test-data/lead_evaluation_dataset.json` | 30 synthetic evaluation leads |
| `documentation/` | Architecture, test report, migration and deployment notes |

## Workflows
| File | Role |
|---|---|
| WF01_Instagram_Lead_Capture | Webhook (Header Auth) -> validate -> dedupe -> insert lead -> WF03 |
| WF02_Website_Lead_Capture | Webhook (Header Auth) -> validate -> dedupe -> insert lead (with consent) -> WF03 |
| WF03_Shared_Lead_Processing_Engine | Sub-workflow: opt-out/consent suppression (fail closed) -> WF04 -> WF05 |
| WF04_AI_Qualification_Engine | Sub-workflow: OpenRouter extraction, strict JSON validation, keyword fallback |
| WF05_Lead_Scoring_and_Decision_Router | Sub-workflow: deterministic 0-100 score, HOT/WARM/COLD, route to WF06 / WF07 / opted-out |
| WF06_Followup_Scheduler | Sub-workflow: creates one PENDING follow-up job (IST business hours, duplicate guard). Does not send anything |
| WF07_Human_Review_and_Escalation | Creates review rows; Header Auth webhook for reviewer decisions; hourly escalation |
| WF08_Error_Handling_and_Recovery | Error trigger logging; 30-minute retry bookkeeping for FAILED follow-up jobs |
| WF09_Evaluation_and_Testing | Manual evaluation harness over the 30-lead dataset |

## Importing
1. Import the nine JSON files into n8n (all remain inactive).
2. Create/attach credentials by name: `Supabase account` (Supabase API), `OpenRouter account` (OpenRouter API), `Header Auth account` (Header Auth). See `documentation/migration-and-deployment-notes.md`.
3. Re-point every Execute Workflow node to the IDs of the imported workflows (the exports contain IDs from the source account).
4. Do not publish until the blockers in the test report are resolved.

## Known limitations
See `documentation/test-report.md`. Key points: no confirmed follow-up sender, header auth unverified over HTTP, WF08 not attached as an error workflow, V1/V2 comparison not available.
