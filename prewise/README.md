# Prewise Agentic AI Lead Automation System

An agentic AI workflow that captures, qualifies, scores, and routes incoming leads from multiple channels. It uses n8n for workflow orchestration, Supabase for persistent storage, and OpenRouter for AI-powered lead qualification.

## 1. Project Overview

The system processes leads from Instagram-style and website-style payloads through a shared processing pipeline.

Its main objectives are to:

- Normalize leads from multiple sources into a common structure.
- Extract relevant business information using an LLM.
- Validate AI-generated output and apply fallback handling.
- Score leads as HOT, WARM, or COLD.
- Route leads to automated follow-up, nurture, or human review.
- Prevent unauthorized contact and respect opt-out requests.
- Maintain activity history and audit information.

All evaluation examples use synthetic data.

## 2. Architecture

The project contains nine n8n workflows:

| Workflow | Purpose |
|---|---|
| WF01 | Instagram Lead Capture |
| WF02 | Website Lead Capture |
| WF03 | Shared Lead Processing Engine |
| WF04 | AI Qualification Engine |
| WF05 | Lead Scoring and Decision Router |
| WF06 | Follow-up Scheduler |
| WF07 | Human Review and Escalation |
| WF08 | Error Handling and Recovery |
| WF09 | Evaluation and Testing |

### Processing Flow

1. A lead enters through an Instagram-style or website-style payload.
2. The capture workflow normalizes and stores the lead.
3. The shared processing workflow checks consent and duplicate handling.
4. The qualification workflow extracts structured information using an LLM.
5. The scoring workflow calculates a score and determines the lead category.
6. The router selects the appropriate next action.
7. Follow-up jobs or human-review records are created as required.
8. Events and decisions are recorded for traceability.

See `documentation/architecture.md` for the architecture details.

## 3. Technology Stack

- **n8n Cloud:** Workflow automation and orchestration.
- **Supabase:** PostgreSQL database and persistent lead storage.
- **OpenRouter:** LLM access for lead qualification.
- **JSON:** Workflow definitions and synthetic evaluation dataset.

## 4. Repository Structure

```text
prewise/
├── README.md
├── database/
│   └── schema.sql
├── documentation/
│   ├── architecture.md
│   ├── migration-and-deployment-notes.md
│   ├── scoring-rubric.md
│   └── test-report.md
├── prompts/
│   ├── qualification_v1.md
│   └── qualification_v2.md
├── test-data/
│   └── lead_evaluation_dataset.json
└── workflows/
    ├── WF01_Instagram_Lead_Capture.json
    ├── WF02_Website_Lead_Capture.json
    ├── WF03_Shared_Lead_Processing.json
    ├── WF04_AI_Qualification.json
    ├── WF05_Lead_Scoring_Router.json
    ├── WF06_Followup_Scheduler.json
    ├── WF07_Human_Review.json
    ├── WF08_Error_Handling.json
    └── WF09_Evaluation_Testing.json
```

## 5. Database Setup

1. Create a Supabase project.
2. Open the Supabase SQL Editor.
3. Execute `database/schema.sql`.
4. Configure the Supabase credentials in n8n.
5. Verify that the six core tables are available.

The database contains:

- `leads`
- `lead_events`
- `idempotency_keys`
- `followup_jobs`
- `human_review_queue`
- `delivery_attempts`

Row Level Security is enabled on all six tables.

**Important implementation limitation:** The current live database schema does not enforce unique constraints on `normalized_email` or `normalized_phone`. Therefore, cross-channel contact deduplication is not yet guaranteed at the database level. Review the deployment notes before production use.

## 6. n8n Setup

1. Import the nine workflow JSON files from `workflows/` into n8n.
2. Configure the Supabase credential.
3. Configure the OpenRouter credential.
4. Configure the Header Auth credentials for webhook endpoints.
5. Review workflow IDs and workflow-to-workflow references.
6. Verify database access and test payloads.
7. Keep workflows inactive until configuration and testing are approved.

Do not commit API keys, passwords, or webhook secrets to the repository. Use n8n credentials or environment variables.

## 7. AI Qualification and Scoring

Two versioned qualification prompts are provided:

- `prompts/qualification_v1.md`
- `prompts/qualification_v2.md`

The qualification engine extracts structured lead information and validates the output against the expected schema.

Malformed or unavailable AI responses use fallback handling. Fallback results are identified separately from valid AI results.

The scoring policy is documented in `documentation/scoring-rubric.md`.

## 8. Evaluation

The synthetic evaluation dataset contains 30 examples:

| Category | Count |
|---|---:|
| HOT | 5 |
| WARM | 5 |
| COLD | 5 |
| Ambiguous | 5 |
| Duplicates | 3 |
| Adversarial and sensitive | 4 |
| Noisy | 3 |
| **Total** | **30** |

Evaluation should measure:

- Classification accuracy
- Confusion matrix
- Per-class precision and recall
- HOT lead recall
- Extraction accuracy
- Routing correctness
- Duplicate-handling correctness
- Latency and estimated cost per lead

See `documentation/test-report.md` for the current test results and known limitations.

**Evaluation status:** The full 30-lead evaluation and comparison of both prompt versions have not been completed. Results must not be interpreted as full-dataset performance.

## 9. Reliability and Safety

The implementation includes:

- Consent checks before processing for contact.
- Opt-out protection.
- AI output validation and fallback handling.
- Human-review routing for uncertain or sensitive cases.
- Retry logic for selected failed jobs.
- Activity and decision records.
- Injection and suspicious-input detection.

Some integrations remain incomplete. In particular, follow-up scheduling creates jobs but does not yet provide a complete external email or messaging delivery implementation. The error workflow is also not yet fully attached and verified as the global workflow error handler.

## 10. Known Limitations

- Full end-to-end webhook testing has not been completed.
- Instagram capture has not received a complete runtime test.
- Cross-channel deduplication requires database-level uniqueness enforcement.
- Follow-up delivery is not fully implemented.
- Global error-workflow integration remains incomplete.
- Full evaluation metrics and prompt-version comparison remain pending.
- Workflow activation and production deployment have not been performed.

These limitations should be addressed before production use.

## 11. Security and Privacy

- Use synthetic data for testing.
- Keep credentials out of source control.
- Do not contact leads without valid consent.
- Respect opt-out requests.
- Route sensitive or uncertain cases to human review.
- Avoid unnecessary personal information in logs.
- Treat incoming lead messages as untrusted input.

## 12. AI Assistance Disclosure

AI coding assistance was used during development to help prepare workflow logic, documentation, prompts, and testing materials. The implementation and test results should be reviewed and verified before production deployment.

## 13. Project Status

This repository contains the workflow definitions, database schema, prompts, synthetic evaluation dataset, scoring rubric, and supporting documentation.

It represents a development and evaluation prototype. Production readiness requires completing the outstanding integration, testing, security, and evaluation work.

**Project:** Prewise Agentic AI Lead Automation  
**Version:** 1.0  
**Status:** Development prototype

## Demo Video

**Project Demonstration:** [Watch the Loom Demo](https://www.loom.com/share/ac1033d6ab4f4976affcc40cc10a6f79)

The video demonstrates the Agentic AI Lead Automation System, including workflow architecture, lead qualification, Hot/Warm/Cold scoring examples, adversarial input handling, human review, and evaluation.