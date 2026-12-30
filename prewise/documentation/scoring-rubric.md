# Lead Scoring Rubric

This rubric describes the scoring implemented in the `Compute Score and Route` node of `workflows/WF05_Lead_Scoring_and_Decision_Router.json`. WF09 (evaluation) carries a copy of the same scoring table, so any change must be made in both workflows and in this document.

The AI model does not set the score. WF04 extracts facts from the lead message, and WF05 converts those facts into a score from 0 to 100 using fixed rules.

## 1. Score components

| Component | Maximum | Values and points |
|---|---:|---|
| Budget | 20 | high 20, medium 14, low 6, unknown 4, none 0 |
| Urgency | 15 | high 15, medium 9, low 3, unknown 2 |
| Business need | 15 | strong 15, clear 12, vague 6, none 0 |
| Decision maker | 15 | yes 15, unknown 6, no 0 |
| Purchase intent | 15 | high 15, medium 10, low 5, none 0 |
| Service fit | 10 | good 10, partial 5, unknown 3, poor 0 |
| Contact details | 10 | valid email 6, phone with at least 7 digits 4 |
| **Total** | **100** | |

- A missing or unrecognized value scores 0 for that component.
- Contact points use the email and phone submitted with the lead, not contact details the model extracts from the message.

### Budget bands

The V2 qualification prompt defines the budget bands as an approximate one-off project budget in USD equivalent:

| Value | Meaning |
|---|---|
| high | Above 15,000 |
| medium | 3,000 to 15,000 |
| low | Under 3,000 |
| none | Explicitly no budget, or free work only |
| unknown | No amount or clear budget statement given |

The prompt allows a one-level adjustment when the amount is clearly out of proportion to a large business or a very large scope. The V1 prompt lists the same values without defining the bands. Neither prompt gives written definitions for the levels of the other components, so those are left to the model's judgment.

## 2. Lead temperature

| Temperature | Score |
|---|---|
| HOT | 75 to 100 |
| WARM | 45 to 74 |
| COLD | 0 to 44 |

If prompt injection is detected, the score is capped at 50 before the temperature is assigned, so a flagged lead can never be HOT.

> **Known difference:** `mini-prd.md` (FR3) lists HOT as 70 to 100, WARM as 40 to 69 and COLD as 0 to 39. The workflows use the thresholds in the table above.

## 3. Routing

WF03 stops leads that have opted out, have no contact consent or have no readable stored record before they reach scoring. For the leads that arrive, WF05 applies the first rule that matches:

| Order | Condition | Route | Lead status |
|---:|---|---|---|
| 1 | Lead has opted out | `opted_out` | `opted_out` |
| 2 | Prompt injection detected | `human_review` | `needs_review` |
| 3 | Sensitive content detected | `human_review` | `needs_review` |
| 4 | AI result with confidence below 0.5 | `human_review` | `needs_review` |
| 5 | Fallback result that scores HOT | `human_review` | `needs_review` |
| 6 | Anything else | `follow_up` | `qualified` |

Review priority is `urgent` for injection or sensitive content, `high` for other HOT leads, and `normal` for the rest.

Injection and sensitive content can be flagged either by the model or by the keyword checks in WF04.

## 4. Follow-up timing

For leads routed to `follow_up`, WF06 creates a scheduled job based on temperature:

| Temperature | Delay | Template name |
|---|---|---|
| HOT | 15 minutes | `priority_followup` |
| WARM | 24 hours | `standard_followup` |
| COLD | 72 hours | `nurture_followup` |

Times are then moved into business hours, 09:00 to 18:00 IST, Monday to Saturday. WF06 only creates the job. It does not send any message.

## 5. Fallback qualification

If the model call fails or returns invalid output, WF04 fills in the same fields using keyword rules, sets the confidence to 0.3 and marks the result as `fallback`. The lead is then scored with the same table. The low-confidence rule applies only to AI results, so a fallback lead goes to human review only when it scores HOT or when injection or sensitive content is detected.

## 6. Worked example

This example illustrates the arithmetic. It is not a recorded test result.

| Component | Value | Points |
|---|---|---:|
| Budget | medium | 14 |
| Urgency | high | 15 |
| Business need | clear | 12 |
| Decision maker | yes | 15 |
| Purchase intent | high | 15 |
| Service fit | good | 10 |
| Contact details | email only | 6 |
| **Total** | | **87 (HOT)** |

With no injection, sensitive content or opt-out, and an AI confidence of at least 0.5, this lead is routed to `follow_up`.

See `test-report.md` for what has and has not been tested.
