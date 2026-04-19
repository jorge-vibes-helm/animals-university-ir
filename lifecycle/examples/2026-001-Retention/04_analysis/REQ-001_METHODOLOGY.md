# IR Methodology: REQ-001 Retention Analysis

## Data Sources
- **`dim_student`**: Primary student demographic data (Pell-eligible flag).
- **`dim_term`**: Term sequences and names for cohort and retention tracking.
- **`dim_program`**: Program and College mapping.
- **`fact_admission_application`**: To identify the student's program at the time of entry.
- **`fact_course_registration`**: To verify enrollment at census for both the entry cohort and subsequent retention terms.

## Cohort Definition
- **Entry Type:** First-time Freshmen (`dim_student.admit_type = 'freshman'`).
- **Entry Terms:** Fall 2022, Fall 2023, Fall 2024.
- **Intensity:** Full-time (attempted >= 12 credits in the entry term at census).
- **College:** Restricted to the College of Arts & Sciences (based on `dim_program.college` at the time of admission).

## Retention Logic
- **1-Year Retention:** Student is considered retained if they are enrolled (`census_enrolled_flag = 1`) in the Fall term exactly one year after their entry term (e.g., Fall 2022 entry -> Fall 2023 retention).
- **2-Year Retention:** Student is considered retained if they are enrolled in the Fall term exactly two years after their entry term (e.g., Fall 2022 entry -> Fall 2024 retention).
- **Program Changes:** Students who change majors are still counted as "retained" to the university, but their retention is attributed to their *original* program for this specific request.

## Pell-Eligible Segment
The analysis uses the `pell_eligible_flag` (0/1) from `dim_student` to provide the requested breakout.

## Known Limitations
- **Fall 2024 Cohort:** Only 1-year retention is available for the Fall 2024 cohort as of this reporting period (Fall 2025).
- **Intensity Calculation:** Intensity is calculated based on credits attempted as of the census date in the entry term.
