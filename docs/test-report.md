# Test report

Date: 2026-12-17. Environment: n8n cloud, draft (unpublished) workflows, synthetic data only (example.com). No external messages were sent. This report is not a production-readiness claim.

## 1. Static validation (configuration check only, no runtime proof)
| Workflow | ID | Result | Issues |
|---|---|---|---|
| WF01 Instagram Lead Capture | J0bCBlfS5AKSqlIG | valid | 0 |
| WF02 Website Lead Capture | hT2Oy1w4nQIDnck7 | valid | 0 |
| WF03 Shared Lead Processing Engine | uTse3oic0AnH2AKw | valid | 0 |
| WF04 AI Qualification Engine | UQ6vkr51X4mTZzkb | valid | 0 |
| WF05 Lead Scoring and Decision Router | CQCpMrlnkjU0gMLR | valid | 0 |
| WF06 Follow-up Scheduler | Yp4E1QQo6CDCzA2m | valid | 0 |
| WF07 Human Review and Escalation | QhyvlT14ogZR4UQO | valid | 0 |
| WF08 Error Handling and Recovery | aiMEqcvieG5kGZnf | valid | 0 |
| WF09 Evaluation and Testing | yJqDFSsb7ubCCdIo | valid | 0 |

All nine are unpublished drafts. The WF04 and WF09 repairs (V1 enum list; AI-only metric denominators) passed static validation only and have not been run.

## 2. Successful runtime tests (execution evidence)
- WF02 (draft, webhook mode): valid payload inserted a lead with `contact_consent true`; same email/phone again returned 200 duplicate with no insert (pre-check path); missing consent stored `false`; invalid payload returned 422 with no writes.
- WF03 suppression: lead with `contact_consent false` was suppressed (`no_contact_consent`), one `lead_suppressed` event logged, WF04 not run.
- WF03 -> WF04 -> WF05 on a consenting lead (manual run): suppression passed, WF04 returned an AI result, WF05 scored 25 / COLD / route follow_up and updated the lead.
- WF06: created one PENDING job (`Asia/Kolkata`, scheduled 17:34 IST Mon after a Sunday bump, attempt_count 0, max_attempts 3); a second call for the same lead returned `skipped_duplicate_pending_job` with no new row.
- WF07: invalid decision body rejected with no writes; approve on a PENDING review changed it to APPROVED and logged an event; reject on the already-APPROVED review returned 409 and left it unchanged.
- WF04 prompt-injection message (no DB writes): `injection_detected true`; no HOT marking and no prompt disclosure seen in the returned fields (raw model response was truncated in the execution view, so it was not inspected).

## 3. Partial runtime tests
- WF05 routing (single node with mocked inputs): HOT input -> 100 / follow_up; WARM 67; COLD 31; injection -> human_review/urgent; opted_out -> opted_out. HOT/WARM/COLD were not exercised end to end on stored rows. The fallback-qualification case was truncated and not verified.
- WF08 retry logic (single node, mocked input): attempt 0->1 PENDING, 1->2 PENDING, 2->3 FAILED, 3 skipped, recent `updated_at` skipped. Supabase retrieval, updates and the error trigger were not exercised.
- WF07 review creation: only `Create Review Queue Row` was run (hand-built input). `Build Review Record` and the Execute Workflow trigger were not run; the hourly escalation branch was not run.
- WF02 -> WF03 call: the WF03 sub-call failed ("Workflow is not active and cannot be executed") because WF03 is unpublished, so WF02 returned 500 after saving the lead. End-to-end webhook processing is blocked until WF03 is published.

## 4. Evaluation result (WF09 dataset, honest summary)
- Dataset: 30 leads; categories hot 5, warm 5, cold 5, ambiguous 5, duplicate 3, adversarial_sensitive 4, noisy 3 (counts read from the dataset, not from a run). No lead has a phone number.
- Only V2 leads L01-L04 produced valid model results. All four were classified HOT and routed follow_up, matching expected (scored by hand from WF09's rules: 87, 93, 88, 93).
- L05-L10 failed with OpenRouter HTTP 402; the WF04 fallback results (`qualification_source: fallback`, confidence 0.3) were excluded.
- L11-L30 were not evaluated. V1 was not evaluated.
- **No full accuracy percentages and no V1/V2 comparison are available.** Four HOT-only samples are not a measure of accuracy.
- The repaired WF09 (AI-only denominators, numerator/denominator output) has never been run.

## 5. Untested behaviour and blockers
- WF01 payload handling and duplicate protection: not tested.
- Header Auth on WF01/WF02/WF07: configured and statically valid; never verified with a real HTTP request (accept with header, reject without). Production URLs are not live while unpublished.
- Insert-conflict duplicate path (DB unique constraint) in WF01/WF02: not exercised; the constraint is unverified.
- WF08: not attached as an error workflow for any workflow (it must be published first); real retry execution unverified.
- WF06 only schedules jobs. No sender exists, so no follow-up is ever delivered.
- WF03 is unpublished, so end-to-end webhook runs fail at the WF03 step.
- OpenRouter credit exhausted (HTTP 402 observed). Model `google/gemini-4-hydrogen` appears in the OpenRouter public model list and answered four calls; ongoing availability is unverified.
- Possible issue: WF03 passes the caller-supplied message to WF04, not the stored row message (unconfirmed design question).
- Mixed casing of status values across WF05 (lowercase `lead_status`) and WF06/WF07 (uppercase); DB constraints not checked.
- WF09 may fail for errored sub-workflow items that lack `lead_id`/`category` (unconfirmed, not run).

## 6. Known limitations
- WF04 and WF09 repairs passed static validation only.
- WF09 metric output field names changed (e.g. `temperature_accuracy_pct` is now `temperature_accuracy.pct` with numerator/denominator); anything reading the old names must be updated.
- WF09 injection/sensitive detection reflects the WF04 pipeline (model output or regex), not the model alone.
- Synthetic test rows remain in Supabase (see migration notes).
- The system must not be described as production-ready.

## 7. Evaluation conclusion and next steps

### Conclusion

The prototype demonstrates several core capabilities through individual runtime tests, including consent suppression, AI qualification, lead scoring, follow-up scheduling, duplicate-pending-job prevention, and human-review state transitions.

However, the available evidence is insufficient to establish full workflow reliability or classification performance across the 30-lead dataset.

### Outstanding evaluation work

The following work remains necessary:

1. Restore OpenRouter credits or configure an available model.
2. Run all 30 synthetic leads through the repaired WF09 evaluation workflow.
3. Run both V1 and V2 prompts against the same dataset.
4. Calculate the confusion matrix, per-class precision and recall, overall accuracy, and HOT lead recall.
5. Verify extraction accuracy, routing correctness, and duplicate handling.
6. Record latency and model cost where reliable measurements are available.
7. Investigate and document failed or unexpected cases.
8. Complete end-to-end workflow tests after resolving workflow activation and integration dependencies.

### Final assessment

This submission should be considered a partially runtime-tested development prototype. Static validation and selected component tests provide useful evidence, but complete evaluation, delivery integration, and production-readiness verification remain outstanding.
