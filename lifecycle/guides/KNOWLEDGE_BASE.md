# IR Knowledge Base & Query Log

## The Canvassing Practice: How-To
Before you write any new SQL, you should always **canvas** existing work. In a professional IR office, "new" questions are often variations of "old" ones.

### Why It Matters
- **Consistency:** If you and another analyst report on the same metric (e.g., retention), you want to ensure you're using the same logic.
- **Speed:** Adapting a 90% complete query is faster than building one from zero.
- **Accuracy:** Proven queries have already been tested against edge cases.

### How to Canvas
1. **Search by Tag:** Look for the topic in the Running Log below (e.g., "Retention," "Admissions").
2. **Read the Methodology:** Check the `file_path` for the original query and read its comments.
3. **Compare Constraints:** Is the original query using the same terms and student populations as your new request?

---

## Running Log: Existing AU Work

| Item Name | Description | File Path | Tags | Date Added |
|---|---|---|---|---|
| **Student Profile Snapshot** | Basic count of students by residency, admit type, and first-gen status. | `training/sample_queries.sql` | `Demographics`, `Snapshot` | 2026-03-14 |
| **Applicant-to-Enrolled Funnel** | Multi-stage funnel logic for program-level enrollment tracking. | `training/sample_queries.sql` | `Admissions`, `Funnel` | 2026-03-14 |
| **Census Paid-in-Full Rate** | Logic for identifying students who have paid their balance by census date. | `training/sample_queries.sql` | `Finance`, `Census` | 2026-03-14 |
| **Retention Cohort Persistence** | SQL logic for tracking term-to-term persistence across multiple terms. | `training/sample_queries.sql` | `Retention`, `Persistence` | 2026-03-14 |
| **REQ-001: Retention by Program** | 3-year retention analysis for Arts and Sciences with Pell breakouts. | `lifecycle/examples/2026-001-Retention/04_analysis/REQ-001_QUERY.sql` | `Retention`, `Program`, `Pell`, `Arts and Sciences` | 2026-03-15 |

---

## AI and the Future of Canvassing
**The Shift to Semantic Search:**
In the past, canvassing required manual searching and perfect documentation. As IR workflows integrate more deeply with AI agents, the nature of this step is changing:
- **Natural Language Retrieval:** AI can search your entire query history for "that thing I did last year for the Nursing Dean" and find it even if the tags are missing.
- **Agentic Memory:** Memory tools enable an AI agent to "remember" all the SQL it has ever written for you, making every past query a permanent part of the office's collective knowledge.
- **Automated Refactoring:** AI can take an existing query and "refactor" it for a new request—changing the year or the population while preserving the complex core logic.
