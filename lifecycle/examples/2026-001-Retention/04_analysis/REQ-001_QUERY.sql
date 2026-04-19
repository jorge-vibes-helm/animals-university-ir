-- REQ-001: 3-Year Retention Analysis for the College of Arts and Sciences
-- Cohort: First-time Full-time Freshmen (Fall 2022, Fall 2023, Fall 2024)
-- Retention: 1st Fall (1-year) and 2nd Fall (2-year) breakouts by program and Pell-eligible flag.

WITH cohort_base AS (
    -- Step 1: Define the initial cohort of FTFT Freshmen in Arts and Sciences
    SELECT
        s.student_id,
        s.entry_term_id,
        t.term_name AS entry_term_name,
        t.term_sequence AS entry_term_sequence,
        s.pell_eligible_flag,
        p.program_name AS original_program_name,
        p.college AS original_college
    FROM dim_student s
    JOIN dim_term t ON t.term_id = s.entry_term_id
    JOIN fact_admission_application a ON a.student_id = s.student_id AND a.application_term_id = s.entry_term_id
    JOIN dim_program p ON p.program_id = a.intended_program_id
    WHERE s.admit_type = 'freshman'
      AND t.term_name IN ('Fall 2022', 'Fall 2023', 'Fall 2024')
      AND p.college = 'Arts and Sciences'
      AND a.decision_status = 'admitted'
),
student_term_intensity AS (
    -- Step 2: Calculate credits attempted in the entry term at census to filter for Full-time (12+ credits)
    SELECT
        r.student_id,
        r.term_id,
        SUM(r.credits_attempted) AS total_attempted_credits
    FROM fact_course_registration r
    WHERE r.census_enrolled_flag = 1
    GROUP BY r.student_id, r.term_id
),
ftft_cohort AS (
    -- Step 3: Combine cohort base with intensity filter
    SELECT
        cb.*
    FROM cohort_base cb
    JOIN student_term_intensity sti ON sti.student_id = cb.student_id AND sti.term_id = cb.entry_term_id
    WHERE sti.total_attempted_credits >= 12
),
retention_check AS (
    -- Step 4: Check for enrollment in 1-year and 2-year retention terms
    SELECT
        c.student_id,
        c.entry_term_id,
        c.entry_term_sequence,
        c.pell_eligible_flag,
        c.original_program_name,
        -- 1-year retention check (Entry Fall + 2 terms = Next Fall)
        EXISTS (
            SELECT 1 FROM fact_course_registration r
            JOIN dim_term t ON t.term_id = r.term_id
            WHERE r.student_id = c.student_id
              AND t.term_sequence = c.entry_term_sequence + 2
              AND r.census_enrolled_flag = 1
        ) AS retained_1yr,
        -- 2-year retention check (Entry Fall + 4 terms = 2nd Fall)
        EXISTS (
            SELECT 1 FROM fact_course_registration r
            JOIN dim_term t ON t.term_id = r.term_id
            WHERE r.student_id = c.student_id
              AND t.term_sequence = c.entry_term_sequence + 4
              AND r.census_enrolled_flag = 1
        ) AS retained_2yr
    FROM ftft_cohort c
)
-- Step 5: Summarize results by cohort term, program, and Pell-eligible flag
SELECT
    entry_term_id,
    original_program_name,
    CASE WHEN pell_eligible_flag = 1 THEN 'Pell-Eligible' ELSE 'Non-Pell' END AS pell_status,
    COUNT(student_id) AS cohort_count,
    SUM(retained_1yr) AS count_retained_1yr,
    ROUND(AVG(retained_1yr) * 100, 2) AS pct_retained_1yr,
    SUM(retained_2yr) AS count_retained_2yr,
    ROUND(AVG(retained_2yr) * 100, 2) AS pct_retained_2yr
FROM retention_check
GROUP BY entry_term_id, original_program_name, pell_eligible_flag
ORDER BY entry_term_id, original_program_name, pell_eligible_flag;
