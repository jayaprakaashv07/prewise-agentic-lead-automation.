# Mini Product Requirements Document (PRD)

**Product:** Prewise Agentic AI Lead Automation  
**Version:** 1.0  
**Date:** December 17, 2026  
**Status:** Development prototype

## 1. Product Overview

Prewise Agentic AI Lead Automation is a workflow-based system designed to capture, qualify, score, and route business leads from multiple digital channels.

The system uses AI-assisted qualification and rule-based scoring to help teams prioritize promising leads, follow up appropriately, and escalate uncertain or sensitive cases to human reviewers.

The initial implementation uses n8n Cloud, Supabase, and OpenRouter.

## 2. Problem Statement

Businesses receive leads from multiple sources, including social media and website forms. Manually reviewing each lead can be time-consuming and inconsistent.

Common problems include:

- Inconsistent lead information across channels.
- Slow qualification and response.
- Difficulty prioritizing high-intent leads.
- Duplicate lead records.
- Inappropriate or unauthorized follow-ups.
- Limited visibility into qualification decisions.

The product aims to provide a consistent, traceable workflow for managing these challenges.

## 3. Product Goals

1. Capture leads from at least two different sources.
2. Normalize incoming data into a common lead structure.
3. Extract business requirements using schema-validated AI output.
4. Assign every qualified lead a HOT, WARM, or COLD classification.
5. Route leads according to their score, consent, and safety status.
6. Escalate uncertain or sensitive cases to human review.
7. Maintain activity history and support duplicate protection.
8. Evaluate system performance using labelled synthetic data.

## 4. Target Users

- Sales development representatives.
- Business development teams.
- Lead-generation teams.
- Sales managers.
- Human reviewers responsible for uncertain or sensitive leads.

## 5. Core Functional Requirements

### FR1 — Lead Capture

The system must accept Instagram-style and website-style lead payloads and normalize them into a shared schema.

### FR2 — AI Qualification

The system must extract relevant information, including:

- Business need.
- Budget.
- Urgency.
- Decision-making authority.
- Purchase intent.
- Service fit.

The output must follow a defined schema. Invalid or unavailable model responses must use controlled fallback handling.

### FR3 — Lead Scoring

Every lead must receive a score from 0 to 100 and a classification:

- HOT: 70–100.
- WARM: 40–69.
- COLD: 0–39.

Each decision must include a reason and confidence value.

### FR4 — Decision Routing

- HOT leads: prioritize an appropriate consultation-booking conversation.
- WARM leads: prepare a personalized follow-up.
- COLD leads: park or nurture conservatively.
- Low-confidence or sensitive leads: send to human review.

Consent and opt-out checks must take priority over automated contact.

### FR5 — Storage and Audit

Store lead details, extracted information, scores, status, ownership, timestamps, and activity history in Supabase.

### FR6 — Reliability

The system should support idempotency, retry handling, fallback processing, and error tracking.

## 6. Non-Functional Requirements

- **Security:** Store credentials securely and never expose API keys in source control.
- **Privacy:** Use synthetic data for evaluation and minimize unnecessary personal information.
- **Reliability:** Prevent duplicate processing and unauthorized contact.
- **Traceability:** Record qualification and routing decisions.
- **Maintainability:** Keep workflows, prompts, schemas, and documentation versioned.
- **Safety:** Treat incoming messages as untrusted input and escalate sensitive cases.

## 7. Success Metrics

The system will be evaluated using a labelled synthetic dataset of 30 leads.

Key measurements include:

- Overall classification accuracy.
- Confusion matrix.
- Per-class precision and recall.
- HOT lead recall.
- Extraction accuracy.
- Routing correctness.
- Duplicate-handling correctness.
- Processing latency.
- Estimated model cost per lead.

Prompt versions V1 and V2 should be compared using the same dataset and evaluation procedure.

Full evaluation results remain pending.

## 8. Scope and Limitations

### Included in the prototype

- Two lead capture workflow definitions.
- Shared lead processing.
- AI qualification prompts.
- Lead scoring and routing.
- Follow-up job scheduling.
- Human-review workflow.
- Error-handling and evaluation workflow definitions.
- Supabase database schema.
- Synthetic evaluation dataset.

### Not yet complete

- Fully verified end-to-end webhook processing.
- Actual external follow-up delivery.
- Complete 30-lead evaluation.
- V1 versus V2 performance comparison.
- Production-ready deduplication enforcement.
- Fully integrated global error handling.

## 9. Future Enhancements

- Complete email and messaging integrations.
- Calendar integration for consultation scheduling.
- Dashboard for lead monitoring and analytics.
- Multilingual lead qualification.
- Feedback-based scoring improvements.
- Production-grade monitoring and alerting.

## 10. Acceptance Criteria

The prototype can be considered ready for further evaluation when:

1. Both lead sources produce the same normalized schema.
2. AI output is validated before scoring.
3. HOT, WARM, and COLD decisions include reasons and confidence.
4. Consent and opt-out rules prevent unauthorized contact.
5. Uncertain and sensitive leads are routed to human review.
6. Duplicate and retry behaviour is verified.
7. Evaluation results are reproducible and honestly documented.

**Current assessment:** The project is a partially runtime-tested development prototype, not a production-ready system.