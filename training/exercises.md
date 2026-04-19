# Animals University Training Exercises

This exercise pack is designed for SQL, institutional research analysis, and dimensional modeling practice using the synthetic Animals University dataset.

Use the SQLite database at `output/animals_university_ir.db`.

## Suggested Sequence

1. Start with descriptive counts and distinct student logic.
2. Move into admissions and enrollment funnel questions.
3. Add student-term cohort and persistence analysis.
4. Finish with finance, completion, and integrated lifecycle questions.

## Beginner

### 1. Student Profile Snapshot

Write a query that returns the number of students by:

- residency status
- admit type
- first-generation flag

Goal: Practice grouping and filtering on dimension tables.

### 2. Sections by Term

Return the number of sections offered in each term, split by modality and campus.

Goal: Join `dim_section` to `dim_term` and summarize term offerings.

### 3. Enrollment Status Mix

For each term, count registrations by:

- enrolled
- dropped
- waitlisted

Goal: Practice conditional aggregation on a fact table.

### 4. Credit Load Distribution

Calculate student attempted credits per term and classify each student-term as:

- light: 1-5 credits
- part-time: 6-11 credits
- full-time: 12-15 credits
- heavy: 16+ credits

Goal: Build a student-term aggregate from registration rows.

### 5. Admissions by Program

Show the number of applications by intended program and decision status.

Goal: Work with admission events and dimensional joins.

## Intermediate

### 6. Applicant-to-Enrolled Funnel

For each intended program and application term, calculate:

- total submitted applications
- admitted applications
- applicants with at least one registration in the same term
- admit-to-enroll rate

Goal: Build a simple admissions funnel.

### 7. Multiple-Application Students

Find students who submitted more than one application. Report:

- number of applications
- first application term
- last application term
- whether they ever enrolled

Goal: Handle repeated lifecycle events.

### 8. Days from Application to First Registration

For each student who both applied and enrolled, calculate the number of days between:

- first application date
- first registration date

Then show the average by admit type.

Goal: Use `MIN`, date math, and lifecycle milestone logic.

### 9. Census Paid-in-Full Rate

For each term, calculate the percentage of student-term finance summary rows with `balance_due_census <= 0.5`.

Extend the analysis by:

- residency status
- modality of enrolled sections

Goal: Blend finance and enrollment behavior.

### 10. Payment Timing Patterns

Compare students who paid in full by census versus those who did not. Measure:

- average payment amount before census
- average payment amount after census
- average end-of-term balance

Goal: Build timing buckets from transaction dates and term dates.

### 11. Drop Behavior

For each term, calculate:

- share of registrations dropped before census
- share dropped after census
- average attempted credits for students with at least one drop

Goal: Distinguish event timing around census.

### 12. Program Modality and Finance

Do students in online-oriented programs show different payment patterns than students in in-person programs?

Suggested outputs:

- average tuition assessed
- census paid-in-full rate
- end-of-term paid-in-full rate

Goal: Combine `dim_program`, registration-derived student-term activity, and finance summary.

## Advanced

### 13. Term-to-Term Persistence Cohort

Build a cohort table using each student's `entry_term_id`. For each entry cohort, calculate persistence to:

- first enrolled term
- second enrolled term
- third enrolled term

Goal: Practice cohort indexing and retention logic.

### 14. Persistence and Balance Due

Test whether students with a positive end-of-term balance are less likely to enroll in the next term.

Suggested segmentation:

- no balance
- low balance (`0.01` to `999.99`)
- high balance (`1000+`)

Goal: Connect finance to persistence.

### 15. Degree Application Funnel

For each graduation term and program, calculate:

- students enrolled that term
- students who submitted a degree application
- students awarded
- application rate
- award rate among applicants

Goal: Build a completion funnel.

### 16. Demographic Equity Review

Analyze degree application and award outcomes by:

- ethnicity
- gender
- first-generation flag
- Pell eligibility

Goal: Produce disaggregated student success metrics.

### 17. Course Repeat Signal

Identify students who registered for the same course in more than one term. Report:

- number of repeat courses
- average credits earned on first attempt
- subsequent attempt outcomes

Goal: Track repeated learning activity over time.

### 18. Program Change Detection

Infer likely program changes by comparing the earliest and latest observed program tied to a student's enrolled terms.

Report:

- number of students with a change
- change rate by admit type
- change rate by first-generation status

Goal: Create an analytic signal from event data.

### 19. Full Lifecycle Story

Build one row per student with these milestone dates:

- first application
- first admission decision
- first registration
- first term with a balance due
- first degree application
- award conferral date

Goal: Practice integrating multiple fact tables into a lifecycle mart.

### 20. Executive Dashboard Build

Create a term-level dashboard query with:

- applications submitted
- admits
- enrolled students
- total tuition assessed
- paid-in-full by census rate
- degree applications
- awards

Goal: Produce a compact IR summary suitable for stakeholder reporting.

## Stretch Projects

### 21. Build a Cohort View

Create a reusable SQL view that labels every student-term row with:

- entry cohort term
- term number since entry
- next-term persistence flag

### 22. Reconcile Finance Summary to Transactions

Prove that the student-term finance summary can be reproduced from transaction rows.

Goal: Good dimensional-model audit exercise.

### 23. Design a New Dimension

Propose and prototype one additional dimension or bridge table that would make the dataset more realistic for IR.

Examples:

- student program history
- advisor dimension
- high school feeder dimension
- section meeting pattern dimension

---

## Capstone: IR Request Lifecycle

The exercises above build the technical SQL skills required for Institutional Research, but they exist in a vacuum. In a professional IR environment, queries are part of a larger **IR Request Lifecycle**. This lifecycle includes request intake, ticketing, scoping, and professional delivery to institutional stakeholders.

The **Animals University Lifecycle Module** provides a full simulation of this professional workflow. It teaches you how to manage a request from the moment it arrives as a vague question from the Provost to the moment it is delivered as a formal analysis. To begin this capstone phase, see the documentation and templates in the `lifecycle/` folder.
