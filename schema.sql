PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS fact_degree_application;
DROP TABLE IF EXISTS fact_term_student_finance_summary;
DROP TABLE IF EXISTS fact_student_account_transaction;
DROP TABLE IF EXISTS fact_course_registration;
DROP TABLE IF EXISTS fact_admission_application;
DROP TABLE IF EXISTS dim_student;
DROP TABLE IF EXISTS dim_section;
DROP TABLE IF EXISTS dim_course;
DROP TABLE IF EXISTS dim_program;
DROP TABLE IF EXISTS dim_term;
DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_term (
    term_id INTEGER PRIMARY KEY,
    term_code TEXT NOT NULL UNIQUE,
    term_name TEXT NOT NULL,
    academic_year TEXT NOT NULL,
    term_sequence INTEGER NOT NULL UNIQUE,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    census_date TEXT NOT NULL,
    tuition_due_date TEXT NOT NULL,
    graduation_date TEXT NOT NULL
);

CREATE TABLE dim_program (
    program_id INTEGER PRIMARY KEY,
    program_name TEXT NOT NULL,
    degree_level TEXT NOT NULL CHECK (degree_level IN ('certificate', 'associate', 'bachelor', 'master')),
    college TEXT NOT NULL,
    department TEXT NOT NULL,
    cip_code TEXT NOT NULL UNIQUE,
    program_modality TEXT NOT NULL CHECK (program_modality IN ('online', 'hybrid', 'in_person'))
);

CREATE TABLE dim_course (
    course_id INTEGER PRIMARY KEY,
    subject TEXT NOT NULL,
    course_number TEXT NOT NULL,
    course_title TEXT NOT NULL,
    course_level TEXT NOT NULL,
    credit_hours INTEGER NOT NULL CHECK (credit_hours BETWEEN 1 AND 6)
);

CREATE TABLE dim_section (
    section_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES dim_course(course_id),
    term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    instructor_name TEXT NOT NULL,
    modality TEXT NOT NULL CHECK (modality IN ('online', 'hybrid', 'in_person')),
    campus TEXT NOT NULL,
    section_capacity INTEGER NOT NULL CHECK (section_capacity > 0)
);

CREATE TABLE dim_date (
    date TEXT PRIMARY KEY,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    day INTEGER NOT NULL,
    weekday TEXT NOT NULL,
    academic_year TEXT NOT NULL
);

CREATE TABLE dim_student (
    student_id INTEGER PRIMARY KEY,
    birth_year INTEGER NOT NULL,
    gender TEXT NOT NULL,
    ethnicity TEXT NOT NULL,
    residency_status TEXT NOT NULL CHECK (residency_status IN ('in_state', 'out_of_state', 'international')),
    first_generation_flag INTEGER NOT NULL CHECK (first_generation_flag IN (0, 1)),
    international_flag INTEGER NOT NULL CHECK (international_flag IN (0, 1)),
    veteran_flag INTEGER NOT NULL CHECK (veteran_flag IN (0, 1)),
    pell_eligible_flag INTEGER NOT NULL CHECK (pell_eligible_flag IN (0, 1)),
    admit_type TEXT NOT NULL CHECK (admit_type IN ('freshman', 'transfer', 'graduate')),
    entry_term_id INTEGER NOT NULL REFERENCES dim_term(term_id)
);

CREATE TABLE fact_admission_application (
    application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES dim_student(student_id),
    application_term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    application_date TEXT NOT NULL REFERENCES dim_date(date),
    applicant_type TEXT NOT NULL CHECK (applicant_type IN ('freshman', 'transfer', 'graduate')),
    intended_program_id INTEGER NOT NULL REFERENCES dim_program(program_id),
    residency_at_application TEXT NOT NULL CHECK (residency_at_application IN ('in_state', 'out_of_state', 'international')),
    application_status TEXT NOT NULL CHECK (application_status IN ('submitted', 'incomplete', 'canceled')),
    decision_status TEXT CHECK (decision_status IN ('admitted', 'denied', 'waitlisted')),
    decision_date TEXT REFERENCES dim_date(date),
    first_generation_flag INTEGER NOT NULL CHECK (first_generation_flag IN (0, 1)),
    created_at TEXT NOT NULL
);

CREATE TABLE fact_course_registration (
    registration_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES dim_student(student_id),
    section_id INTEGER NOT NULL REFERENCES dim_section(section_id),
    term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    registration_date TEXT NOT NULL REFERENCES dim_date(date),
    drop_date TEXT REFERENCES dim_date(date),
    enrollment_status TEXT NOT NULL CHECK (enrollment_status IN ('enrolled', 'dropped', 'waitlisted')),
    credits_attempted INTEGER NOT NULL,
    credits_earned INTEGER NOT NULL,
    census_enrolled_flag INTEGER NOT NULL CHECK (census_enrolled_flag IN (0, 1)),
    modality TEXT NOT NULL CHECK (modality IN ('online', 'hybrid', 'in_person')),
    campus TEXT NOT NULL
);

CREATE TABLE fact_student_account_transaction (
    transaction_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES dim_student(student_id),
    term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    transaction_date TEXT NOT NULL REFERENCES dim_date(date),
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('charge', 'payment', 'aid', 'waiver')),
    transaction_category TEXT NOT NULL CHECK (transaction_category IN ('tuition', 'fee', 'housing', 'payment', 'aid')),
    payment_method TEXT CHECK (payment_method IN ('card', 'check', 'loan', 'aid', 'waiver')),
    amount NUMERIC NOT NULL,
    charge_or_credit_indicator TEXT NOT NULL CHECK (charge_or_credit_indicator IN ('charge', 'credit')),
    aid_related_flag INTEGER NOT NULL CHECK (aid_related_flag IN (0, 1))
);

CREATE TABLE fact_term_student_finance_summary (
    student_id INTEGER NOT NULL REFERENCES dim_student(student_id),
    term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    tuition_assessed NUMERIC NOT NULL,
    mandatory_fees_assessed NUMERIC NOT NULL,
    institutional_aid NUMERIC NOT NULL,
    external_aid NUMERIC NOT NULL,
    payments_received NUMERIC NOT NULL,
    waivers NUMERIC NOT NULL,
    balance_due_census NUMERIC NOT NULL,
    balance_due_term_end NUMERIC NOT NULL,
    paid_in_full_flag INTEGER NOT NULL CHECK (paid_in_full_flag IN (0, 1)),
    PRIMARY KEY (student_id, term_id)
);

CREATE TABLE fact_degree_application (
    degree_application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES dim_student(student_id),
    program_id INTEGER NOT NULL REFERENCES dim_program(program_id),
    graduation_term_id INTEGER NOT NULL REFERENCES dim_term(term_id),
    application_date TEXT NOT NULL REFERENCES dim_date(date),
    expected_completion_date TEXT NOT NULL REFERENCES dim_date(date),
    award_status TEXT NOT NULL CHECK (award_status IN ('pending', 'awarded', 'denied')),
    award_conferral_date TEXT REFERENCES dim_date(date)
);

CREATE INDEX idx_application_student ON fact_admission_application(student_id);
CREATE INDEX idx_registration_student_term ON fact_course_registration(student_id, term_id);
CREATE INDEX idx_transaction_student_term ON fact_student_account_transaction(student_id, term_id);
CREATE INDEX idx_degree_student ON fact_degree_application(student_id);
