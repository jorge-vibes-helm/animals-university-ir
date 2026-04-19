-- Animals University useful queries
-- Target engine: SQLite
-- Purpose: quick institutional-research checks and demo-ready examples

-- 1. How many terms are in the database?
SELECT COUNT(*) AS term_count
FROM dim_term;

-- 2. List all terms in sequence order.
SELECT
    term_id,
    term_code,
    term_name,
    academic_year,
    start_date,
    census_date,
    graduation_date
FROM dim_term
ORDER BY term_sequence;

-- 3. Student headcount by term at census.
SELECT
    t.term_name,
    COUNT(DISTINCT r.student_id) AS census_headcount
FROM fact_course_registration r
JOIN dim_term t
    ON t.term_id = r.term_id
WHERE r.census_enrolled_flag = 1
GROUP BY t.term_name, t.term_sequence
ORDER BY t.term_sequence;

-- 4. Headcount by term and admit type.
SELECT
    t.term_name,
    s.admit_type,
    COUNT(DISTINCT r.student_id) AS census_headcount
FROM fact_course_registration r
JOIN dim_term t
    ON t.term_id = r.term_id
JOIN dim_student s
    ON s.student_id = r.student_id
WHERE r.census_enrolled_flag = 1
GROUP BY t.term_name, t.term_sequence, s.admit_type
ORDER BY t.term_sequence, s.admit_type;

-- 5. Latest-term student profile snapshot.
WITH latest_term AS (
    SELECT term_id, term_name
    FROM dim_term
    ORDER BY term_sequence DESC
    LIMIT 1
)
SELECT
    lt.term_name,
    s.residency_status,
    s.admit_type,
    s.pell_eligible_flag,
    COUNT(DISTINCT r.student_id) AS student_count
FROM latest_term lt
JOIN fact_course_registration r
    ON r.term_id = lt.term_id
JOIN dim_student s
    ON s.student_id = r.student_id
WHERE r.census_enrolled_flag = 1
GROUP BY lt.term_name, s.residency_status, s.admit_type, s.pell_eligible_flag
ORDER BY s.residency_status, s.admit_type, s.pell_eligible_flag;

-- 6. Admissions funnel by application term.
WITH app_base AS (
    SELECT
        a.student_id,
        a.application_term_id,
        a.application_status,
        a.decision_status
    FROM fact_admission_application a
),
same_term_enrollment AS (
    SELECT DISTINCT
        student_id,
        term_id
    FROM fact_course_registration
    WHERE census_enrolled_flag = 1
)
SELECT
    t.term_name,
    COUNT(*) AS applications,
    SUM(CASE WHEN a.application_status = 'submitted' THEN 1 ELSE 0 END) AS submitted,
    SUM(CASE WHEN a.decision_status = 'admitted' THEN 1 ELSE 0 END) AS admitted,
    SUM(CASE WHEN e.student_id IS NOT NULL THEN 1 ELSE 0 END) AS enrolled_same_term
FROM app_base a
JOIN dim_term t
    ON t.term_id = a.application_term_id
LEFT JOIN same_term_enrollment e
    ON e.student_id = a.student_id
   AND e.term_id = a.application_term_id
GROUP BY t.term_name, t.term_sequence
ORDER BY t.term_sequence;

-- 7. Program headcount in the latest term.
WITH latest_term AS (
    SELECT term_id
    FROM dim_term
    ORDER BY term_sequence DESC
    LIMIT 1
),
student_program AS (
    SELECT
        r.student_id,
        r.term_id,
        a.intended_program_id AS program_id,
        ROW_NUMBER() OVER (
            PARTITION BY r.student_id, r.term_id
            ORDER BY a.application_term_id DESC, a.application_date DESC
        ) AS rn
    FROM fact_course_registration r
    JOIN fact_admission_application a
        ON a.student_id = r.student_id
       AND a.application_term_id <= r.term_id
    WHERE r.census_enrolled_flag = 1
)
SELECT
    p.program_name,
    p.degree_level,
    p.program_modality,
    COUNT(*) AS student_count
FROM student_program sp
JOIN latest_term lt
    ON lt.term_id = sp.term_id
JOIN dim_program p
    ON p.program_id = sp.program_id
WHERE sp.rn = 1
GROUP BY p.program_name, p.degree_level, p.program_modality
ORDER BY student_count DESC, p.program_name;

-- 8. Course enrollment and fill rate by section.
SELECT
    t.term_name,
    c.subject || ' ' || c.course_number AS course_code,
    c.course_title,
    s.section_id,
    s.section_capacity,
    SUM(CASE WHEN r.census_enrolled_flag = 1 THEN 1 ELSE 0 END) AS census_enrolled,
    ROUND(
        1.0 * SUM(CASE WHEN r.census_enrolled_flag = 1 THEN 1 ELSE 0 END) /
        NULLIF(s.section_capacity, 0),
        4
    ) AS fill_rate
FROM dim_section s
JOIN dim_course c
    ON c.course_id = s.course_id
JOIN dim_term t
    ON t.term_id = s.term_id
LEFT JOIN fact_course_registration r
    ON r.section_id = s.section_id
GROUP BY
    t.term_name,
    t.term_sequence,
    c.subject,
    c.course_number,
    c.course_title,
    s.section_id,
    s.section_capacity
ORDER BY t.term_sequence, fill_rate DESC, course_code;

-- 9. Student credit-load bands by term.
WITH student_term_load AS (
    SELECT
        r.student_id,
        r.term_id,
        SUM(CASE WHEN r.enrollment_status != 'waitlisted' THEN r.credits_attempted ELSE 0 END) AS attempted_credits
    FROM fact_course_registration r
    GROUP BY r.student_id, r.term_id
)
SELECT
    t.term_name,
    CASE
        WHEN attempted_credits BETWEEN 1 AND 5 THEN 'light'
        WHEN attempted_credits BETWEEN 6 AND 11 THEN 'part_time'
        WHEN attempted_credits BETWEEN 12 AND 15 THEN 'full_time'
        WHEN attempted_credits >= 16 THEN 'heavy'
        ELSE 'zero'
    END AS load_band,
    COUNT(*) AS student_terms
FROM student_term_load l
JOIN dim_term t
    ON t.term_id = l.term_id
GROUP BY t.term_name, t.term_sequence, load_band
ORDER BY t.term_sequence, load_band;

-- 10. Census paid-in-full rate by term.
SELECT
    t.term_name,
    COUNT(*) AS student_terms,
    ROUND(AVG(CASE WHEN f.balance_due_census <= 0.5 THEN 1.0 ELSE 0 END), 4) AS census_paid_in_full_rate,
    ROUND(AVG(f.balance_due_census), 2) AS avg_balance_due_census,
    ROUND(AVG(f.balance_due_term_end), 2) AS avg_balance_due_term_end
FROM fact_term_student_finance_summary f
JOIN dim_term t
    ON t.term_id = f.term_id
GROUP BY t.term_name, t.term_sequence
ORDER BY t.term_sequence;

-- 11. Finance outcomes by residency.
SELECT
    t.term_name,
    s.residency_status,
    ROUND(AVG(f.tuition_assessed), 2) AS avg_tuition,
    ROUND(AVG(f.institutional_aid), 2) AS avg_institutional_aid,
    ROUND(AVG(f.external_aid), 2) AS avg_external_aid,
    ROUND(AVG(f.balance_due_term_end), 2) AS avg_balance_due_term_end
FROM fact_term_student_finance_summary f
JOIN dim_student s
    ON s.student_id = f.student_id
JOIN dim_term t
    ON t.term_id = f.term_id
GROUP BY t.term_name, t.term_sequence, s.residency_status
ORDER BY t.term_sequence, s.residency_status;

-- 12. Degree application outcomes by graduation term.
SELECT
    t.term_name,
    d.award_status,
    COUNT(*) AS application_count
FROM fact_degree_application d
JOIN dim_term t
    ON t.term_id = d.graduation_term_id
GROUP BY t.term_name, t.term_sequence, d.award_status
ORDER BY t.term_sequence, d.award_status;

-- 13. Fall-to-fall retention by entry cohort.
WITH cohort AS (
    SELECT
        s.student_id,
        s.entry_term_id,
        t.term_sequence AS entry_term_sequence,
        t.term_name AS entry_term_name
    FROM dim_student s
    JOIN dim_term t
        ON t.term_id = s.entry_term_id
    WHERE t.term_name LIKE 'Fall%'
),
next_fall AS (
    SELECT
        c.student_id,
        c.entry_term_id,
        c.entry_term_name,
        dt.term_id AS next_fall_term_id
    FROM cohort c
    JOIN dim_term dt
        ON dt.term_sequence = c.entry_term_sequence + 2
),
enrolled_next_fall AS (
    SELECT DISTINCT
        r.student_id,
        r.term_id
    FROM fact_course_registration r
    WHERE r.census_enrolled_flag = 1
)
SELECT
    nf.entry_term_name AS cohort_term,
    COUNT(*) AS cohort_size,
    SUM(CASE WHEN e.student_id IS NOT NULL THEN 1 ELSE 0 END) AS retained_next_fall,
    ROUND(
        1.0 * SUM(CASE WHEN e.student_id IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*),
        4
    ) AS retention_rate
FROM next_fall nf
LEFT JOIN enrolled_next_fall e
    ON e.student_id = nf.student_id
   AND e.term_id = nf.next_fall_term_id
GROUP BY nf.entry_term_name
ORDER BY nf.entry_term_name;
