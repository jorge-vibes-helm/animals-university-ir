# Output Format Decision Matrix

## Quick-Reference Guide

| Format | Audience | Best for... | Signal Phrase |
|---|---|---|---|
| **Excel Workbook** | Analysts / Operations | Ad-hoc data, lists, simple counts | "I need to filter the rows myself." |
| **Paginated Report** | Administrators / Executives | Formal, printable, static reports | "Send me a PDF of the census counts." |
| **Power BI / Viz** | Strategic Leadership | Trends, interactive drilling, dashboards | "What's the three-year trend for X?" |
| **Combination** | Multi-stakeholder | Full context + raw detail | "Give me the trend AND the student list." |

---

## Format Profiles

### 1. Excel Workbook (.xlsx / .csv)
- **Appropriate Use Case:** Ad-hoc requests (e.g., list of students for a mailing), data auditing, or when the requester needs to do their own secondary analysis.
- **Audience Fit:** Functional staff, other data analysts, and department leads who prefer "hands-on" data.
- **Limitations:** Version control problems (multiple copies of the same file); poor security once shared; difficult to maintain as a "living" document.
- **Animals University Example:** `REQ-002: List of waitlisted students for Fall 2025 Nursing courses.`
- **Choose this when:** The deliverable is a *starting point* for the requester, not the final answer.

### 2. Paginated Report (SSRS / PDF)
- **Appropriate Use Case:** Formal reporting, official census publications, and anything that must be printed or archived as a static record.
- **Audience Fit:** Executive leadership, external auditors, and institutional archives.
- **Limitations:** Zero interactivity; rigid layout; high development overhead for simple changes.
- **Animals University Example:** `REQ-003: Official Census Enrollment Snapshot for Fall 2024.`
- **Choose this when:** The output needs to be "The Official Truth" and shouldn't change when filtered or clicked.

### 3. Power BI / Interactive Viz
- **Appropriate Use Case:** Strategic dashboards, multi-year trend analysis, and exploratory tools where the requester needs to see data at multiple levels of granularity.
- **Audience Fit:** Strategic planners, Deans, and the Provost.
- **Limitations:** Requires a hosted environment (Power BI Server/Service); can be "overkill" for a one-off question; requires more design effort.
- **Animals University Example:** `REQ-004: 5-Year Application-to-Enrolled Funnel by Intended Program.`
- **Choose this when:** The requester says "I want to see how this changed over time" or "Can I see this by Department?"

### 4. Combination (Dashboard + Data Export)
- **Appropriate Use Case:** High-impact projects where the "What happened?" needs to be supported by the "Which students were affected?"
- **Audience Fit:** Cross-functional teams (e.g., Retention Committees).
- **Limitations:** Highest development time; requires managing multiple deliverables.
- **Animals University Example:** `REQ-001: Retention Analysis with drill-down to student list.`
- **Choose this when:** The request has both a strategic "why" and an operational "who."

---

## AI and the Decision Process
**How AI affects your choice:**
- **Speed to Excel:** AI can generate clean, complex SQL that produces a CSV in seconds. This makes the Excel format a high-speed, low-friction default for many IR tasks.
- **BI Code Generation:** AI can write DAX (for Power BI) or R/Python (for viz) much faster than a human, reducing the development "penalty" for choosing an interactive format.
- **The Human Value-Add:** As AI makes the *production* of a report cheaper, your value as an analyst shifts to *selection*—choosing the format that ensures the data is actually used correctly and doesn't sit unread in an inbox.
