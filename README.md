# Prewise Agentic Lead Automation

Nine n8n workflows that capture, qualify, score and route sales leads, using a language model for understanding and fixed rules for decisions.

**This repository contains:** the actual implementation as n8n workflow exports, plus the database schema, prompts, synthetic test data and documentation.

**Status:** partly tested development prototype. It is not deployed or production-ready.

[Watch the demo (10:25)](https://www.loom.com/share/ac1033d6ab4f4976affcc40cc10a6f79)

## Overview

Leads arrive from Instagram-style or website-style webhooks. They are stored in Supabase, checked for consent, read by a language model, scored as HOT, WARM or COLD, and sent to follow-up scheduling or human review.

## Problem statement

Sorting leads by hand is slow and inconsistent. Handing the whole job to an AI model brings other risks: unpredictable scores, invalid output, and messages written to manipulate the model.

## Solution

- **The model extracts facts only.** Budget, urgency, need and intent come from the model. Scores and routes come from code.
- **Lead text is treated as untrusted.** It is shortened, cleaned, wrapped in tags and checked for injection attempts.
- **Uncertain cases go to people.** Sensitive, suspicious and low-confidence leads are sent to human review.
- **Consent comes first.** Leads without recorded consent are suppressed before they reach the model.
- **Invalid AI output has a fallback.** Fallback results are labelled so they are not mistaken for model results.

## Technologies

n8n, Supabase (PostgreSQL), OpenRouter, JavaScript and SQL.

## Architecture

```mermaid
flowchart TD
    A[WF01 Instagram capture] --> C[(Supabase leads)]
    B[WF02 Website capture] --> C
    C --> D[WF03 Shared processing]
    D -->|No consent| X[Log and stop]
    D -->|Consent| E[WF04 AI qualification]
    E --> F[WF05 Scoring and routing]
    F -->|Follow-up| G[WF06 Follow-up scheduler]
    F -->|Needs a person| H[WF07 Human review]
    F -->|Opted out| Y[Stop contact]
    I[WF08 Error handling] -.-> C
    J[WF09 Evaluation] --> E
```

| Workflow | Purpose | Nodes |
| --- | --- | ---: |
| [WF01](workflows/WF01_Instagram_Lead_Capture.json) | Instagram lead capture | 18 |
| [WF02](workflows/WF02_Website_Lead_Capture.json) | Website lead capture | 16 |
| [WF03](workflows/WF03_Shared_Lead_Processing_Engine.json) | Consent check and shared processing | 10 |
| [WF04](workflows/WF04_AI_Qualification_Engine.json) | AI qualification | 4 |
| [WF05](workflows/WF05_Lead_Scoring_and_Decision_Router.json) | Lead scoring and routing | 12 |
| [WF06](workflows/WF06_Followup_Scheduler.json) | Follow-up scheduling | 7 |
| [WF07](workflows/WF07_Human_Review_and_Escalation.json) | Human review and escalation | 16 |
| [WF08](workflows/WF08_Error_Handling_and_Recovery.json) | Error logging and retries | 7 |
| [WF09](workflows/WF09_Evaluation_and_Testing.json) | Evaluation | 6 |

More detail is in the [architecture notes](docs/architecture.md).

## Implementation details

- **Prompts:** two versions, [V1](prompts/qualification_v1.md) and [V2](prompts/qualification_v2.md). V2 is the default and adds injection defences and a budget scale.
- **Scoring:** seven factors add up to 100 points. HOT starts at 75 and WARM at 45. See the [scoring rubric](docs/scoring-rubric.md).
- **Database:** six tables with Row Level Security enabled, defined in [`schema.sql`](database/schema.sql).
- **Follow-ups:** jobs use the `Asia/Kolkata` timezone and business hours of 09:00 to 18:00, Monday to Saturday.
- **Retries:** a failed job can be attempted up to three times.

```text
├── database/     Supabase schema
├── docs/         Architecture, requirements, rubric, test report, reflection
├── prompts/      Qualification prompts V1 and V2
├── test-data/    30 synthetic leads with expected results
└── workflows/    Nine n8n exports
```

## Setup

1. Create a Supabase project and run [`database/schema.sql`](database/schema.sql) in its SQL Editor.
2. Import the nine files from `workflows/` into n8n.
3. Create Supabase, OpenRouter and Header Auth credentials in n8n, and attach them to the nodes.
4. Update the workflow IDs in the Execute Workflow nodes, because they change on import.
5. Test with synthetic data before publishing any workflow.

The [deployment notes](docs/migration-and-deployment-notes.md) list the exact order. Keep keys in n8n credentials and never in the repository.

## Testing

The [dataset](test-data/lead_evaluation_dataset.json) has 30 synthetic leads:

| Category | Leads |
| --- | ---: |
| HOT | 5 |
| WARM | 5 |
| COLD | 5 |
| Ambiguous | 5 |
| Adversarial and sensitive | 4 |
| Duplicate | 3 |
| Noisy | 3 |

Only 4 of the 30 leads received valid model results before the OpenRouter credit ran out. All four matched their expected HOT result, but four similar leads are not a measure of accuracy. The [test report](docs/test-report.md) records what passed, what was partly tested and what was not run.

## Limitations

- The workflows are unpublished, and a full webhook run has not been completed.
- Follow-ups are scheduled but never sent, because no sender has been built.
- The full evaluation and the V1 and V2 comparison have not been run.
- Instagram capture has not been tested at runtime.
- The database does not enforce unique emails or phone numbers, so duplicates across channels are possible.
- The error workflow is not yet attached to the others.

## Future improvements

- Run the full 30-lead evaluation for both prompts.
- Publish the sub-workflows and test the whole path.
- Add database rules that prevent duplicate contacts.
- Build a follow-up sender that respects consent and opt-outs.

## Further reading

[Product requirements](docs/mini-prd.md) · [Reflection](docs/reflection.md)

AI coding assistance was used for workflow logic, documentation, prompts and test material.

## Author

**Jayaprakaash V.**, AI & Workflow Automation Developer

[GitHub](https://github.com/jayaprakaashv07) · [Portfolio](https://portfolio-redesign-9c1b1a.netlify.app/)

Released under the [MIT License](LICENSE).
