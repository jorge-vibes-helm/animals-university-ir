# IR Project Scope & Requirements: REQ-001

## Ticket Information
- **Ticket ID:** REQ-001
- **Analyst Assigned:** Anna List
- **Completion Target Date:** 2026-03-20

---

## In-Scope
- **Population:** First-time Full-time (FTFT) Freshmen.
- **Timeframe:** Cohorts for Fall 2022, Fall 2023, and Fall 2024.
- **Programs:** All programs within the College of Arts & Sciences.
- **Metrics:**
  - First-year retention (Retention to next Fall term).
  - Second-year retention (Retention to second Fall term).
- **Segment:** Pell-eligible (yes/no) breakout.

---

## Out-of-Scope
- Transfers and part-time students.
- Programs outside the College of Arts & Sciences (e.g., Business, Nursing).
- Persistence to Spring terms.

---

## Assumptions
- **Official Census Date:** Cohort is defined as students enrolled on the official census date of the entry term.
- **Retention Definition:** A student is retained if they are enrolled in any subsequent term (even if they change program/college) on the census date.
- **Program Attribution:** Retention is attributed to the student's program *at the time of the entry cohort*.

---

## Data Sources & Known Gaps
- **Data Sources:** `dim_student`, `dim_term`, `dim_program`, `fact_course_registration`.
- **Known Gaps/Limitations:** Fall 2024 cohort only has 1-year retention available as of Fall 2025.
