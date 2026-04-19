# IR Request Lifecycle Module

## Overview

This module extends the **Animals University** dataset into a full simulation of the professional Institutional Research (IR) analyst's workflow. It provides the "connective tissue" between raw SQL data and delivered institutional value, teaching the craft of request management, scoping, and professional delivery in a modern, AI-augmented IR environment.

While the SQL exercises in this project teach you *how* to query data, this module teaches you *what* to do when a request arrives, how to ensure you're answering the right question, and how to deliver your findings so they can be used for decision-making.

---

## Learning Objectives

- **Intake and Scoping:** Translate vague institutional questions into precise data requirements.
- **Workflow Management:** Track requests using a ticket-based system and standardized folder structures.
- **AI Integration:** Use AI as a "project-init" partner to jumpstart analysis from a ticket's context.
- **Methodology & Quality:** Document SQL logic and conduct peer reviews for data integrity.
- **Professional Delivery:** Translate technical output into a clear, actionable handoff memo for stakeholders.

---

## Module Map

| Category | Artifact | Description |
|---|---|---|
| **Workroom** | `examples/2026-001-Retention/` | The **Worked Example (REQ-001)** showing every stage of a real Provost request. |
| **Templates** | `templates/INTAKE_TEMPLATE.md` | Standard form for receiving new requests. |
| **Templates** | `templates/TICKET_LOG.csv` | Master tracker for all open and closed requests. |
| **Templates** | `templates/STRUCTURE.md` | Definition of the standardized project folder hierarchy. |
| **Templates** | `templates/SCOPE_TEMPLATE.md` | Working document for defining data boundaries and assumptions. |
| **Templates** | `templates/REVIEW_CHECKLIST.md` | Quality control checklist for peer validation. |
| **Templates** | `templates/PORTFOLIO_INDEX.md` | Searchable historical record of all completed IR work. |
| **Guides** | `guides/IR_INIT_PROMPT.md` | AI Initialization prompt for orienting agents to new tickets. |
| **Guides** | `guides/OUTPUT_MATRIX.md` | Decision guide for choosing the right delivery format (Excel, BI, etc.). |
| **Guides** | `guides/KNOWLEDGE_BASE.md` | Best practices for canvassing existing work before building. |

---

## How to Use This Module

1. **Start with the Worked Example:** Follow **REQ-001** through its stages in `examples/2026-001-Retention/`. Read the README in each sub-folder (01–05) to understand the workflow.
2. **Review the Guides:** Read the three documents in `guides/` to understand the strategic and AI-augmented aspects of modern IR work.
3. **Apply the Templates:** Use the `templates/` to manage your own practice requests or projects using the Animals University data.

---

## The Worked Example (REQ-001)

The teaching backbone of this module is **REQ-001**, a request from the Provost for 3-year retention rates by program. You can follow this request from its initial intake through its final delivery in the `examples/2026-001-Retention/` folder. This example includes the actual SQL, methodology notes, and the final handoff memo.
