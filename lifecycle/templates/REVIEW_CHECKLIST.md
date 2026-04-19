# IR Peer Review & Methodology Checklist

## Instructions
This checklist should be completed by a peer analyst before any IR deliverable is formally handed off to a requester.

---

## 1. Data Validation
- [ ] **Row Counts:** Does the total cohort count match official census records?
- [ ] **Missing Values:** Are there unexpected nulls in key fields (e.g., `pell_eligible_flag`, `residency_status`)?
- [ ] **Duplicates:** Have we checked for duplicate student IDs in the final dataset?
- [ ] **Reasonableness Check:** Do the overall percentages (e.g., 75% retention) align with institutional history?

> *Annotation:* Validation is the first line of defense against "garbage in, garbage out." Even a single duplicate can skew a retention rate by several points.

---

## 2. Methodology
- [ ] **Inclusions/Exclusions:** Does the final population match the `SCOPE_TEMPLATE.md` definitions?
- [ ] **Timeframe:** Are we using the correct terms (e.g., Fall-to-Fall vs. Fall-to-Spring)?
- [ ] **Join Logic:** Are the SQL joins correctly handling students with multiple records (e.g., multiple applications)?
- [ ] **Metric Definition:** Does our retention logic match the institutional standard (e.g., enrolled at census)?

> *Annotation:* Methodology errors are often invisible in the output. A report can look "clean" but be fundamentally wrong if the underlying logic is flawed.

---

## 3. Output Quality
- [ ] **Clarity:** Is the report easy to read and interpret for a non-technical audience?
- [ ] **Formatting:** Are headers, labels, and units (e.g., percentages, currency) consistent?
- [ ] **Caveats:** Are all data limitations clearly noted in the `HANDOFF_MEMO.md`?
- [ ] **Comparison:** If this is a recurring report, does it trend logically from previous versions?

> *Annotation:* The quality of the presentation directly affects the requester's trust in the data.

---

## 4. Delivery Readiness
- [ ] **Secure Delivery:** Are we using the appropriate channel for the sensitivity level?
- [ ] **Documentation:** Are the SQL queries and methodology notes archived in the project folder?
- [ ] **Follow-up:** Have we anticipated likely follow-up questions from the requester?

> *Annotation:* Readiness ensures that the delivery is not the end of the conversation, but the start of a well-informed decision.

---

## Review Sign-off
- **Reviewer Name:**
- **Date:**
- **Review Notes:**
