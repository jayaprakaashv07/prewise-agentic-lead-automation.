<<<<<<< HEAD
﻿# Agentic AI Lead Automation System

## Project Overview

The Agentic AI Lead Automation System is designed to capture, process, qualify, score, route, and follow up with leads from multiple acquisition channels. It provides a structured foundation for consistent lead handling while keeping human oversight available for sensitive or high-value decisions.

## Objectives

- Centralize leads from Instagram and website sources.
- Standardize and enrich lead records through a shared processing engine.
- Apply AI-assisted qualification to determine lead fit and intent.
- Score leads and route them to appropriate automated or human-managed actions.
- Schedule timely follow-ups and reduce response delays.
- Escalate exceptions and uncertain decisions for human review.
- Capture operational errors, support recovery, and maintain reliability.
- Provide a framework for evaluation and testing without asserting unverified integration or test results.

## Technology Stack

- **n8n** — workflow orchestration and automation.
- **Supabase PostgreSQL** — lead and operational data storage.
- **OpenAI API** — AI-assisted lead qualification and related language tasks.
- **JavaScript** — workflow logic and data transformations.
- **GitHub** — source control and project collaboration.

## Architecture Overview

The architecture is organized into nine workflows:

1. **WF01 Instagram Lead Capture** — Receives lead submissions originating from Instagram and prepares them for shared processing.
2. **WF02 Website Lead Capture** — Receives lead submissions from the website and prepares them for shared processing.
3. **WF03 Shared Lead Processing Engine** — Normalizes, deduplicates, and enriches incoming lead data before qualification.
4. **WF04 AI Qualification Engine** — Uses AI-assisted analysis to assess lead relevance, intent, and qualification criteria.
5. **WF05 Lead Scoring and Decision Router** — Applies scoring rules and routes leads to follow-up, review, or another defined outcome.
6. **WF06 Follow-up Scheduler** — Schedules and manages lead follow-up actions according to workflow decisions.
7. **WF07 Human Review and Escalation** — Supports manual review and escalation of leads requiring human judgment.
8. **WF08 Error Handling and Recovery** — Handles workflow failures, records recovery information, and supports retry or escalation paths.
9. **WF09 Evaluation and Testing** — Provides the structure for testing workflow behavior, evaluation cases, and measurable lead-processing outcomes.
=======
# prewise-agentic-lead-automation
>>>>>>> origin/main
