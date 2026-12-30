# Scoring rubric

This rubric describes the scoring code in the `Compute Score and Route` node of [WF05](../workflows/WF05_Lead_Scoring_and_Decision_Router.json). The language model only extracts facts. The score, temperature and route come from fixed rules.

## Points

The maximum score is 100.

| Factor | Values and points | Maximum |
| --- | --- | ---: |
| Budget | none 0, unknown 4, low 6, medium 14, high 20 | 20 |
| Urgency | unknown 2, low 3, medium 9, high 15 | 15 |
| Business need | none 0, vague 6, clear 12, strong 15 | 15 |
| Decision maker | no 0, unknown 6, yes 15 | 15 |
| Purchase intent | none 0, low 5, medium 10, high 15 | 15 |
| Service fit | poor 0, unknown 3, partial 5, good 10 | 10 |
| Contact details | valid email 6, phone with at least 7 digits 4 | 10 |

A missing or unexpected value scores 0 for that factor. If possible prompt injection is detected, the total is capped at 50.

## Temperature

| Score | Temperature |
| --- | --- |
| 75 to 100 | HOT |
| 45 to 74 | WARM |
| 0 to 44 | COLD |

## Routing

Rules are checked in this order, and the first match applies.

| Condition | Route |
| --- | --- |
| Lead has opted out | `opted_out` |
| Possible prompt injection | `human_review` |
| Sensitive content | `human_review` |
| AI confidence below 0.5 | `human_review` |
| HOT score based on fallback rules instead of the model | `human_review` |
| Anything else | `follow_up` |

## Priority

| Condition | Priority |
| --- | --- |
| Possible prompt injection or sensitive content | Urgent |
| HOT lead | High |
| Anything else | Normal |

## Worked example

A lead with a high budget (20), high urgency (15), a strong need (15), a confirmed decision maker (15), high intent (15), a good fit (10) and only an email address (6) scores 96 and is HOT.
