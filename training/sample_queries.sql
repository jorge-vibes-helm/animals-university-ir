-- Animals University sample SQL queries
-- Target engine: SQLite

-- 1. Student profile snapshot
SELECT
    residency_status,
    admit_type,
    first_generation_flag,
    COUNT(*) AS student_count
FROM dim_student
GROUP BY residency_status, admit_type, first_generation_flag
ORDER BY residency_status, admit_type, first_generation_flag;

-- 2. Sections by term, modality, and campus
SELECT
    t.term_name,
    s.modality,
    s.campus,
    COUNT(*) AS section_count
FROM dim_section s
JOIN dim_term t
    ON t.term_id = s.term_id
GROUP BY t.term_name, s.modality, s.campus
ORDER BY t.term_sequence, s.modality, s.campus;

-- 3. Enrollment status mix by term
SELECT
    t.term_name,
    SUM(CASE WHEN r.enrollment_status = 'enrolled' THEN 1 ELSE 0 END) AS enrolled_registrations,
    SUM(CASE WHEN r.enrollment_status = 'dropped' THEN 1 ELSE 0 END) AS dropped_registrations,
    SUM(CASE WHEN r.enrollment_status = 'waitlisted' THEN 1 ELSE 0 END) AS waitlisted_registrations
FROM fact_course_registration r
JOIN dim_term t
    ON t.term_id = r.term_id
GROUP BY t.term_name, t.term_sequence
ORDER BY t.term_sequence;

-- 4. Credit load distribution by term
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

-- 5. Admissions by intended program and decision status
SELECT
    p.program_name,
    a.decision_status,
    COUNT(*) AS application_count
FROM fact_admission_application a
JOIN dim_program p
    ON p.program_id = a.intended_program_id
GROUP BY p.program_name, a.decision_status
ORDER BY p.program_name, a.decision_status;

-- 6. Applicant-to-enrolled funnel by program and application term
WITH application_base AS (
    SELECT
        a.application_id,
        a.student_id,
        a.application_term_id,
        a.intended_program_id,
        a.application_status,
        a.decision_status
    FROM fact_admission_application a
    WHERE a.application_status = 'submitted'
),
term_enrollment AS (
    SELECT DISTINCT
        student_id,
        term_id
    FROM fact_course_registration
    WHERE enrollment_status = 'enrolled'
)
SELECT
    t.term_name,
    p.program_name,
    COUNT(*) AS submitted_applications,
    SUM(CASE WHEN ab.decision_status = 'admitted' THEN 1 ELSE 0 END) AS admitted_applications,
    SUM(CASE WHEN te.student_id IS NOT NULL THEN 1 ELSE 0 END) AS applicants_enrolled_same_term,
    ROUND(
        1.0 * SUM(CASE WHEN te.student_id IS NOT NULL THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN ab.decision_status = 'admitted' THEN 1 ELSE 0 END), 0),
        4
    ) AS admit_to_enroll_rate
FROM application_base ab
JOIN dim_term t
    ON t.term_id = ab.application_term_id
JOIN dim_program p
    ON p.program_id = ab.intended_program_id
LEFT JOIN term_enrollment te
    ON te.student_id = ab.student_id
   AND te.term_id = ab.application_term_id
GROUP BY t.term_name, t.term_sequence, p.program_name
ORDER BY t.term_sequence, p.program_name;

-- 7. Students with multiple applications and whether they ever enrolled
WITH multi_app AS (
    SELECT
        a.student_id,
        COUNT(*) AS application_count,
        MIN(t.term_sequence) AS first_term_sequence,
        MAX(t.term_sequence) AS last_term_sequence
    FROM fact_admission_application a
    JOIN dim_term t
        ON t.term_id = a.application_term_id
    GROUP BY a.student_id
    HAVING COUNT(*) > 1
),
ever_enrolled AS (
    SELECT DISTINCT student_id
    FROM fact_course_registration
    WHERE enrollment_status = 'enrolled'
)
SELECT
    m.student_id,
    m.application_count,
    t1.term_name AS first_application_term,
    t2.term_name AS last_application_term,
    CASE WHEN e.student_id IS NOT NULL THEN 1 ELSE 0 END AS ever_enrolled_flag
FROM multi_app m
JOIN dim_term t1
    ON t1.term_sequence = m.first_term_sequence
JOIN dim_term t2
    ON t2.term_sequence = m.last_term_sequence
LEFT JOIN ever_enrolled e
    ON e.student_id = m.student_id
ORDER BY m.application_count DESC, m.student_id
LIMIT 100;

-- 8. Average days from first application to first registration by admit type
WITH first_application AS (
    SELECT
        student_id,
        MIN(application_date) AS first_application_date
    FROM fact_admission_application
    GROUP BY student_id
),
first_registration AS (
    SELECT
        student_id,
        MIN(registration_date) AS first_registration_date
    FROM fact_course_registration
    GROUP BY student_id
)
SELECT
    s.admit_type,
    COUNT(*) AS student_count,
    ROUND(AVG(julianday(fr.first_registration_date) - julianday(fa.first_application_date)), 2) AS avg_days_to_registration
FROM dim_student s
JOIN first_application fa
    ON fa.student_id = s.student_id
JOIN first_registration fr
    ON fr.student_id = s.student_id
GROUP BY s.admit_type
ORDER BY s.admit_type;

-- 9. Census paid-in-full rate by term and residency
SELECT
    t.term_name,
    s.residency_status,
    COUNT(*) AS student_terms,
    ROUND(AVG(CASE WHEN f.balance_due_census <= 0.5 THEN 1.0 ELSE 0 END), 4) AS census_paid_in_full_rate
FROM fact_term_student_finance_summary f
JOIN dim_student s
    ON s.student_id = f.student_id
JOIN dim_term t
    ON t.term_id = f.term_id
GROUP BY t.term_name, t.term_sequence, s.residency_status
ORDER BY t.term_sequence, s.residency_status;

-- 10. Payment timing patterns by census payoff status
WITH payment_timing AS (
    SELECT
        tr.student_id,
        tr.term_id,
        SUM(CASE WHEN tr.transaction_type = 'payment' AND tr.transaction_date <= dt.census_date THEN tr.amount ELSE 0 END) AS payments_before_census,
        SUM(CASE WHEN tr.transaction_type = 'payment' AND tr.transaction_date > dt.census_date THEN tr.amount ELSE 0 END) AS payments_after_census
    FROM fact_student_account_transaction tr
    JOIN dim_term dt
        ON dt.term_id = tr.term_id
    GROUP BY tr.student_id, tr.term_id
)
SELECT
    CASE WHEN f.balance_due_census <= 0.5 THEN 'paid_by_census' ELSE 'not_paid_by_census' END AS census_group,
    ROUND(AVG(pt.payments_before_census), 2) AS avg_payments_before_census,
    ROUND(AVG(pt.payments_after_census), 2) AS avg_payments_after_census,
    ROUND(AVG(f.balance_due_term_end), 2) AS avg_end_of_term_balance
FROM fact_term_student_finance_summary f
JOIN payment_timing pt
    ON pt.student_id = f.student_id
   AND pt.term_id = f.term_id
GROUP BY census_group
ORDER BY census_group;

-- 11. Drop timing around census
SELECT
    t.term_name,
    SUM(CASE WHEN r.enrollment_status = 'dropped' AND r.drop_date <= t.census_date THEN 1 ELSE 0 END) AS dropped_before_census,
    SUM(CASE WHEN r.enrollment_status = 'dropped' AND r.drop_date > t.census_date THEN 1 ELSE 0 END) AS dropped_after_census,
    ROUND(
        1.0 * SUM(CASE WHEN r.enrollment_status = 'dropped' AND r.drop_date <= t.census_date THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN r.enrollment_status = 'dropped' THEN 1 ELSE 0 END), 0),
        4
    ) AS pct_dropped_before_census
FROM fact_course_registration r
JOIN dim_term t
    ON t.term_id = r.term_id
GROUP BY t.term_name, t.term_sequence
ORDER BY t.term_sequence;

-- 12. Program modality and finance outcomes
WITH student_term_program AS (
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
)
SELECT
    p.program_modality,
    COUNT(*) AS student_terms,
    ROUND(AVG(f.tuition_assessed), 2) AS avg_tuition,
    ROUND(AVG(CASE WHEN f.balance_due_census <= 0.5 THEN 1.0 ELSE 0 END), 4) AS census_paid_rate,
    ROUND(AVG(CASE WHEN f.paid_in_full_flag = 1 THEN 1.0 ELSE 0 END), 4) AS term_end_paid_rate
FROM fact_term_student_finance_summary f
JOIN student_term_program stp
    ON stp.student_id = f.student_id
   AND stp.term_id = f.term_id
   AND stp.rn = 1
JOIN dim_program p
    ON p.program_id = stp.program_id
GROUP BY p.program_modality
ORDER BY p.program_modality;

-- 13. Entry cohort persistence through three enrolled terms
WITH enrolled_terms AS (
    SELECT DISTINCT
        student_id,
        term_id
    FROM fact_course_registration
    WHERE enrollment_status = 'enrolled'
),
cohort_terms AS (
    SELECT
        s.student_id,
        s.entry_term_id,
        e.term_id,
        ROW_NUMBER() OVER (
            PARTITION BY s.student_id
            ORDER BY t.term_sequence
        ) AS enrolled_term_number
    FROM dim_student s
    JOIN enrolled_terms e
        ON e.student_id = s.student_id
    JOIN dim_term t
        ON t.term_id = e.term_id
)
SELECT
    entry.term_name AS entry_term,
    COUNT(DISTINCT ct.student_id) AS cohort_students_with_enrollment,
    COUNT(DISTINCT CASE WHEN ct.enrolled_term_number >= 1 THEN ct.student_id END) AS reached_term_1,
    COUNT(DISTINCT CASE WHEN ct.enrolled_term_number >= 2 THEN ct.student_id END) AS reached_term_2,
    COUNT(DISTINCT CASE WHEN ct.enrolled_term_number >= 3 THEN ct.student_id END) AS reached_term_3,
    ROUND(1.0 * COUNT(DISTINCT CASE WHEN ct.enrolled_term_number >= 2 THEN ct.student_id END) / NULLIF(COUNT(DISTINCT ct.student_id), 0), 4) AS retention_to_second_term,
    ROUND(1.0 * COUNT(DISTINCT CASE WHEN ct.enrolled_term_number >= 3 THEN ct.student_id END) / NULLIF(COUNT(DISTINCT ct.student_id), 0), 4) AS retention_to_third_term
FROM cohort_terms ct
JOIN dim_term entry
    ON entry.term_id = ct.entry_term_id
GROUP BY entry.term_name, entry.term_sequence
ORDER BY entry.term_sequence;

-- 14. Next-term persistence by end-of-term balance bucket
WITH enrolled_terms AS (
    SELECT DISTINCT
        student_id,
        term_id
    FROM fact_course_registration
    WHERE enrollment_status = 'enrolled'
),
student_term_next AS (
    SELECT
        f.student_id,
        f.term_id,
        CASE
            WHEN f.balance_due_term_end <= 0.0 THEN 'no_balance'
            WHEN f.balance_due_term_end < 1000 THEN 'low_balance'
            ELSE 'high_balance'
        END AS balance_bucket,
        t.term_sequence,
        EXISTS (
            SELECT 1
            FROM enrolled_terms e2
            JOIN dim_term t2
                ON t2.term_id = e2.term_id
            WHERE e2.student_id = f.student_id
              AND t2.term_sequence = t.term_sequence + 1
        ) AS persisted_next_term
    FROM fact_term_student_finance_summary f
    JOIN dim_term t
        ON t.term_id = f.term_id
)
SELECT
    balance_bucket,
    COUNT(*) AS student_terms,
    ROUND(AVG(CASE WHEN persisted_next_term THEN 1.0 ELSE 0 END), 4) AS next_term_persistence_rate
FROM student_term_next
GROUP BY balance_bucket
ORDER BY balance_bucket;

-- 15. Degree application funnel by graduation term and program
WITH term_enrollment AS (
    SELECT DISTINCT
        r.student_id,
        r.term_id
    FROM fact_course_registration r
    WHERE r.enrollment_status = 'enrolled'
),
student_term_program AS (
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
)
SELECT
    t.term_name,
    p.program_name,
    COUNT(DISTINCT tep.student_id) AS enrolled_students,
    COUNT(DISTINCT d.student_id) AS degree_applicants,
    COUNT(DISTINCT CASE WHEN d.award_status = 'awarded' THEN d.student_id END) AS awarded_students,
    ROUND(1.0 * COUNT(DISTINCT d.student_id) / NULLIF(COUNT(DISTINCT tep.student_id), 0), 4) AS application_rate,
    ROUND(
        1.0 * COUNT(DISTINCT CASE WHEN d.award_status = 'awarded' THEN d.student_id END) /
        NULLIF(COUNT(DISTINCT d.student_id), 0),
        4
    ) AS award_rate_among_applicants
FROM student_term_program stp
JOIN term_enrollment tep
    ON tep.student_id = stp.student_id
   AND tep.term_id = stp.term_id
   AND stp.rn = 1
JOIN dim_term t
    ON t.term_id = stp.term_id
JOIN dim_program p
    ON p.program_id = stp.program_id
LEFT JOIN fact_degree_application d
    ON d.student_id = stp.student_id
   AND d.graduation_term_id = stp.term_id
   AND d.program_id = stp.program_id
GROUP BY t.term_name, t.term_sequence, p.program_name
ORDER BY t.term_sequence, p.program_name;

-- 16. Term-level executive dashboard
WITH applications AS (
    SELECT
        application_term_id AS term_id,
        COUNT(*) AS applications_submitted,
        SUM(CASE WHEN decision_status = 'admitted' THEN 1 ELSE 0 END) AS admits
    FROM fact_admission_application
    WHERE application_status = 'submitted'
    GROUP BY application_term_id
),
enrollment AS (
    SELECT
        term_id,
        COUNT(DISTINCT student_id) AS enrolled_students
    FROM fact_course_registration
    WHERE enrollment_status = 'enrolled'
    GROUP BY term_id
),
finance AS (
    SELECT
        term_id,
        SUM(tuition_assessed) AS tuition_assessed,
        AVG(CASE WHEN balance_due_census <= 0.5 THEN 1.0 ELSE 0 END) AS census_paid_rate
    FROM fact_term_student_finance_summary
    GROUP BY term_id
),
degrees AS (
    SELECT
        graduation_term_id AS term_id,
        COUNT(*) AS degree_applications,
        SUM(CASE WHEN award_status = 'awarded' THEN 1 ELSE 0 END) AS awards
    FROM fact_degree_application
    GROUP BY graduation_term_id
)
SELECT
    t.term_name,
    COALESCE(a.applications_submitted, 0) AS applications_submitted,
    COALESCE(a.admits, 0) AS admits,
    COALESCE(e.enrolled_students, 0) AS enrolled_students,
    ROUND(COALESCE(f.tuition_assessed, 0), 2) AS tuition_assessed,
    ROUND(COALESCE(f.census_paid_rate, 0), 4) AS census_paid_rate,
    COALESCE(d.degree_applications, 0) AS degree_applications,
    COALESCE(d.awards, 0) AS awards
FROM dim_term t
LEFT JOIN applications a
    ON a.term_id = t.term_id
LEFT JOIN enrollment e
    ON e.term_id = t.term_id
LEFT JOIN finance f
    ON f.term_id = t.term_id
LEFT JOIN degrees d
    ON d.term_id = t.term_id
ORDER BY t.term_sequence;
