# AI Initialization Prompt Guide

## Purpose
This guide provides a standardized "system prompt" or "initialization prompt" to orient an AI agent to a new Institutional Research (IR) request. By providing the schema context and ticket details upfront, you ensure the AI understands the data environment and the institutional goal before it writes a single line of SQL.

## When to Use
**Lifecycle Stage 4: AI Project Init.**
Run this prompt as your first interaction with an AI agent (like Claude or ChatGPT) after you have completed the intake, ticketing, and scoping stages.

---

## The Master Prompt Template

Copy and paste the following block into your AI interface. Fill in the `[BRACKETED_VARIABLES]` with the details from your ticket.

```markdown
# IR Project Initialization: [TICKET_ID] - [SHORT_TITLE]

You are an expert Institutional Research (IR) Analyst. You are working with the **Animals University** synthetic dataset (SQLite). Your task is to assist in answering a specific data request.

## 1. Context: Animals University Schema
The dataset consists of the following tables:

**Dimensions:**
- `dim_student`: One row per student (student_id, residency_status, admit_type, first_generation_flag, ethnicity, gender, entry_term_id).
- `dim_term`: One row per academic term (term_id, term_name, term_sequence, census_date).
- `dim_program`: One row per academic program (program_id, program_name, program_modality).
- `dim_course`: One row per catalog course.
- `dim_section`: One row per scheduled section (term_id, modality, campus).
- `dim_date`: Calendar date reference.

**Fact Tables:**
- `fact_admission_application`: Application submissions (student_id, application_term_id, intended_program_id, application_status, decision_status).
- `fact_course_registration`: Registration events (student_id, term_id, section_id, enrollment_status, credits_attempted, registration_date, drop_date).
- `fact_student_account_transaction`: Financial transactions.
- `fact_term_student_finance_summary`: Per-student-term financial snapshot (balance_due_census, balance_due_term_end, paid_in_full_flag).
- `fact_degree_application`: Graduation applications (student_id, graduation_term_id, program_id, award_status).

## 2. The Current Ticket
- **Ticket ID:** [TICKET_ID]
- **Requester:** [REQUESTER_NAME]
- **Institutional Goal:** [GOAL_DESCRIPTION]
- **Deadline:** [DEADLINE]
- **In-Scope:** [IN_SCOPE_DETAILS]
- **Constraints:** [CONSTRAINTS]

## 3. Your Required Response
Before writing full SQL, please provide:
1. **Restatement:** Summarize the request in your own words to confirm understanding.
2. **Data Strategy:** Identify the primary tables and joins needed to answer this.
3. **Risks & Gaps:** Identify any potential data traps or missing information based on the schema and scope.
4. **Validation Query:** Provide a simple SQL query (e.g., a count) to validate the population before we build the full analysis.
```

---

## Worked Example: REQ-001 (Retention Analysis)

**Filled Template:**

```markdown
# IR Project Initialization: REQ-001 - Retention Analysis

You are an expert Institutional Research (IR) Analyst. You are working with the **Animals University** synthetic dataset (SQLite). Your task is to assist in answering a specific data request.

[... Schema Context Block omitted for brevity ...]

## 2. The Current Ticket
- **Ticket ID:** REQ-001
- **Requester:** Dr. Aris Totle (Provost)
- **Institutional Goal:** Provide 3-year retention rates by program for the College of Arts & Sciences to support budget justification.
- **Deadline:** Friday at 5:00 PM
- **In-Scope:** First-year and second-year retention; last 3 years; filterable by Pell-eligible.
- **Constraints:** Must use official census date headcount.

## 3. Your Required Response
[... Instructions ...]
```

---

## Tips for Success
- **Be Specific in "In-Scope":** If you need specific cohorts (e.g., "First-time Full-time Freshmen"), define them here.
- **Update the Schema:** If you add new tables or views to the database, update the schema block in this prompt.
- **Iterate:** Use the AI's "Validation Query" output to double-check that your row counts match institutional expectations before proceeding to complex logic.
