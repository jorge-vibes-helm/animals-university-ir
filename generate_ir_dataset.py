#!/usr/bin/env python3
"""
Animals University IR Dataset Generator
=======================================

This script creates a realistic but entirely synthetic (fictional) dataset for an 
Institutional Research (IR) training environment. It simulates university data 
including students, programs, courses, applications, registrations, and finances.

Non-Programmer Friendly Verification:
-------------------------------------
1. **No External Dependencies**: This script uses only the standard tools that come 
   with Python. If you are using the Anaconda distribution, all required packages 
   (csv, random, sqlite3, etc.) are already installed and verified.
2. **Deterministic & Safe**: The data is generated using a fixed 'seed' (20260314), 
   ensuring that it produces the same fictional results every time it is run. 
   It does not access the internet or any of your private files.
3. **Internal Process**: The code builds the university structure in memory 
   (terms, degree levels, departments) and then saves it to a local database 
   and CSV files in the 'output' folder.

Standard Anaconda Packages Used:
- csv: For saving data into spreadsheet-ready files.
- random: For generating varied but predictable fictional data.
- sqlite3: For creating the local training database.
- collections / dataclasses / datetime / pathlib: For organizing information and dates.
"""

# Tools and instructions used for building the dataset
from __future__ import annotations

import csv
import random
import sqlite3
from collections import defaultdict
from dataclasses import dataclass
from datetime import date, datetime, timedelta
from pathlib import Path


# Project settings: How many fictional people and items to create
SEED = 20260314
STUDENT_COUNT = 6500
TERM_COUNT = 10
PROGRAM_COUNT = 28
COURSE_COUNT = 140
SECTIONS_PER_TERM = 260

# Where to save the results on your computer
ROOT = Path(__file__).resolve().parent
OUTPUT_DIR = ROOT / "output"
CSV_DIR = OUTPUT_DIR / "csv"
DB_PATH = OUTPUT_DIR / "animals_university_ir.db"
SCHEMA_PATH = ROOT / "schema.sql"

# --- Variable Weights & Probabilities ---
# You can adjust these numbers to change the "vibe" of your fictional university.

# Student Demographics
WEIGHTS_GENDER = [("Female", 0.54), ("Male", 0.43), ("Nonbinary", 0.03)]
WEIGHTS_ETHNICITY = [
    ("White", 0.34),
    ("Hispanic/Latino", 0.27),
    ("Black/African American", 0.15),
    ("Asian", 0.12),
    ("Two or More", 0.07),
    ("Native American", 0.02),
    ("Pacific Islander", 0.01),
    ("Unknown", 0.02),
]
WEIGHTS_RESIDENCY = [("in_state", 0.70), ("out_of_state", 0.22), ("international", 0.08)]
WEIGHTS_ADMIT_TYPE = [("freshman", 0.56), ("transfer", 0.29), ("graduate", 0.15)]
PROB_FIRST_GEN = 0.42
PROB_VETERAN = 0.07
PROB_PELL_ELIGIBLE = 0.43

# Academic Patterns
WEIGHTS_DEGREE_LEVEL = [("certificate", 0.08), ("associate", 0.18), ("bachelor", 0.56), ("master", 0.18)]
WEIGHTS_COURSE_LEVEL = [("100", 0.30), ("200", 0.28), ("300", 0.24), ("400", 0.14), ("500", 0.04)]
WEIGHTS_CREDIT_HOURS = ([1, 2, 3, 4], [0.05, 0.10, 0.65, 0.20])
WEIGHTS_PROGRAM_MODALITY = [("online", 0.25), ("hybrid", 0.20), ("in_person", 0.55)]
WEIGHTS_SECTION_MODALITY = [("online", 0.25), ("hybrid", 0.18), ("in_person", 0.57)]
WEIGHTS_CAMPUS = [("Main", 0.70), ("North", 0.18), ("Downtown", 0.12)]
WEIGHTS_LOAD_BUCKET = [("light", 0.18), ("part_time", 0.30), ("full_time", 0.42), ("heavy", 0.10)]
WEIGHTS_ENROLL_STATUS = [("enrolled", 0.86), ("dropped", 0.09), ("waitlisted", 0.05)]
PROB_TERM_SKIP = 0.18
PROB_MAJOR_CHANGE = 0.07
PROB_STOP_OUT = ([None, "early", "mid"], [0.74, 0.11, 0.15])
PROB_PARTIAL_CREDIT = 0.04
PROB_DEGREE_APPLY = 0.67

# Admissions Patterns
WEIGHTS_APPS_PER_STUDENT = ([1, 2, 3], [0.86, 0.12, 0.02])
WEIGHTS_APP_STATUS_ENTRY = [("submitted", 0.86), ("incomplete", 0.08), ("canceled", 0.06)]
WEIGHTS_APP_DECISION_ENTRY = [("admitted", 0.78), ("denied", 0.14), ("waitlisted", 0.08)]
WEIGHTS_APP_STATUS_OTHER = [("submitted", 0.72), ("incomplete", 0.16), ("canceled", 0.12)]
WEIGHTS_APP_DECISION_OTHER = [("admitted", 0.52), ("denied", 0.30), ("waitlisted", 0.18)]
WEIGHTS_AWARD_STATUS = [("pending", 0.22), ("awarded", 0.69), ("denied", 0.09)]

# Financial Patterns
PROB_LIVES_ON_CAMPUS = 0.32
PROB_GETS_EXTERNAL_AID = 0.58
PROB_GETS_INSTITUTIONAL_AID = 0.36
PROB_GETS_WAIVER = 0.11
RANGE_EXTERNAL_AID = (0.20, 0.65)
RANGE_INSTITUTIONAL_AID = (0.08, 0.35)
RANGE_WAIVER = (0.25, 1.00)
WEIGHTS_PAYMENT_BEHAVIOR = [("early_full", 0.90), ("late_full", 0.05), ("partial", 0.05)]
RANGE_PAY_RATIO_LATE = (0.20, 0.60)
RANGE_PAY_RATIO_PARTIAL = (0.00, 0.45)
RANGE_POST_PAYMENT = (0.10, 0.70)
WEIGHTS_PAYMENT_METHOD = [("card", 0.42), ("check", 0.09), ("loan", 0.27), ("aid", 0.22)]
WEIGHTS_LATE_PAYMENT_METHOD = [("card", 0.40), ("check", 0.08), ("loan", 0.33), ("aid", 0.19)]
PAID_IN_FULL_THRESHOLD = 0.5


# A simple way to group term-related dates together
@dataclass(frozen=True)
class TermWindow:
    term_id: int
    start_date: date
    census_date: date
    tuition_due_date: date
    end_date: date
    graduation_date: date


# Pick a choice from a list based on percentage chance (e.g., 54% Female, 43% Male)
def weighted_choice(rng: random.Random, items: list[tuple[str, float]]) -> str:
    values = [item for item, _ in items]
    weights = [weight for _, weight in items]
    return rng.choices(values, weights=weights, k=1)[0]


# Create a list of every single day between two dates
def daterange(start: date, end: date) -> list[date]:
    days = (end - start).days
    return [start + timedelta(days=offset) for offset in range(days + 1)]


# Save the information into a spreadsheet-style (CSV) file
def csv_write(path: Path, rows: list[dict], fieldnames: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


# Build the university's academic calendar (the Spring and Fall terms)
def build_terms() -> tuple[list[dict], list[TermWindow]]:
    terms = []
    windows = []
    start_year = 2021
    term_sequence = 1
    term_id = 1
    for year in range(start_year, start_year + 5):
        for season, code, month, day, duration in [
            ("Spring", 10, 1, 11, 120),
            ("Fall", 80, 8, 23, 118),
        ]:
            start_dt = date(year, month, day)
            end_dt = start_dt + timedelta(days=duration)
            census_dt = start_dt + timedelta(days=14)
            due_dt = start_dt - timedelta(days=7)
            grad_dt = end_dt + timedelta(days=12)
            academic_year = f"{year - 1}-{str(year)[2:]}" if season == "Spring" else f"{year}-{str(year + 1)[2:]}"
            terms.append(
                {
                    "term_id": term_id,
                    "term_code": f"{year}{code}",
                    "term_name": f"{season} {year}",
                    "academic_year": academic_year,
                    "term_sequence": term_sequence,
                    "start_date": start_dt.isoformat(),
                    "end_date": end_dt.isoformat(),
                    "census_date": census_dt.isoformat(),
                    "tuition_due_date": due_dt.isoformat(),
                    "graduation_date": grad_dt.isoformat(),
                }
            )
            windows.append(
                TermWindow(
                    term_id=term_id,
                    start_date=start_dt,
                    census_date=census_dt,
                    tuition_due_date=due_dt,
                    end_date=end_dt,
                    graduation_date=grad_dt,
                )
            )
            term_sequence += 1
            term_id += 1
    return terms[:TERM_COUNT], windows[:TERM_COUNT]


# Create the list of degrees and programs offered (like "Bachelor of Biology")
def build_programs(rng: random.Random) -> list[dict]:
    colleges = [
        ("Arts and Sciences", ["Biology", "English", "History", "Mathematics", "Psychology", "Sociology"]),
        ("Business", ["Accounting", "Finance", "Management", "Marketing", "Analytics"]),
        ("Education", ["Curriculum", "Leadership", "Early Childhood"]),
        ("Engineering", ["Computer Science", "Electrical Engineering", "Mechanical Engineering"]),
        ("Health Professions", ["Nursing", "Public Health", "Health Administration"]),
        ("Fine Arts", ["Music", "Studio Art", "Digital Media"]),
    ]
    degree_levels = ["certificate", "associate", "bachelor", "master"]
    modalities = ["online", "hybrid", "in_person"]
    programs = []
    program_id = 1
    cip_seed = 101001
    for college, departments in colleges:
        for department in departments:
            if program_id > PROGRAM_COUNT:
                break
            degree_level = weighted_choice(
                rng,
                WEIGHTS_DEGREE_LEVEL,
            )
            program_name = f"{degree_level.title()} of {department}" if degree_level in {"associate", "bachelor", "master"} else f"Certificate in {department}"
            programs.append(
                {
                    "program_id": program_id,
                    "program_name": program_name,
                    "degree_level": degree_level,
                    "college": college,
                    "department": department,
                    "cip_code": f"{cip_seed + program_id:06d}",
                    "program_modality": weighted_choice(rng, WEIGHTS_PROGRAM_MODALITY),
                }
            )
            program_id += 1
        if program_id > PROGRAM_COUNT:
            break
    while len(programs) < PROGRAM_COUNT:
        idx = len(programs) + 1
        programs.append(
            {
                "program_id": idx,
                "program_name": f"Bachelor of Interdisciplinary Studies {idx}",
                "degree_level": "bachelor",
                "college": "University College",
                "department": "Interdisciplinary Studies",
                "cip_code": f"{cip_seed + idx:06d}",
                "program_modality": "hybrid",
            }
        )
    return programs


# Create the generic course catalog (like "BIO 101: Principles of Biology")
def build_courses(rng: random.Random) -> list[dict]:
    subjects = [
        ("BIO", "Biology"),
        ("ENG", "English"),
        ("HIS", "History"),
        ("MAT", "Mathematics"),
        ("PSY", "Psychology"),
        ("SOC", "Sociology"),
        ("ACC", "Accounting"),
        ("FIN", "Finance"),
        ("MGT", "Management"),
        ("MKT", "Marketing"),
        ("CSC", "Computer Science"),
        ("EGR", "Engineering"),
        ("NUR", "Nursing"),
        ("PHL", "Public Health"),
        ("ART", "Art"),
        ("MUS", "Music"),
    ]
    titles = ["Foundations", "Principles", "Applications", "Seminar", "Analysis", "Research Methods", "Capstone"]
    courses = []
    for course_id in range(1, COURSE_COUNT + 1):
        subject, subject_name = rng.choice(subjects)
        level = weighted_choice(rng, WEIGHTS_COURSE_LEVEL)
        course_number = int(level) + rng.randint(1, 49)
        courses.append(
            {
                "course_id": course_id,
                "subject": subject,
                "course_number": str(course_number),
                "course_title": f"{subject_name} {rng.choice(titles)}",
                "course_level": level,
                "credit_hours": rng.choices(WEIGHTS_CREDIT_HOURS[0], weights=WEIGHTS_CREDIT_HOURS[1], k=1)[0],
            }
        )
    return courses


# Create the specific classes taught by instructors in a given semester
def build_sections(rng: random.Random, terms: list[TermWindow], courses: list[dict]) -> list[dict]:
    first_names = ["Avery", "Jordan", "Taylor", "Morgan", "Casey", "Riley", "Alex", "Parker", "Jamie", "Quinn"]
    last_names = ["Nguyen", "Patel", "Smith", "Johnson", "Garcia", "Brown", "Davis", "Wilson", "Thomas", "Martin"]
    sections = []
    section_id = 1
    for term in terms:
        course_pool = rng.sample(courses, k=min(len(courses), SECTIONS_PER_TERM))
        while len(course_pool) < SECTIONS_PER_TERM:
            course_pool.append(rng.choice(courses))
        for course in course_pool[:SECTIONS_PER_TERM]:
            modality = weighted_choice(rng, WEIGHTS_SECTION_MODALITY)
            sections.append(
                {
                    "section_id": section_id,
                    "course_id": course["course_id"],
                    "term_id": term.term_id,
                    "instructor_name": f"{rng.choice(first_names)} {rng.choice(last_names)}",
                    "modality": modality,
                    "campus": "Online" if modality == "online" else weighted_choice(rng, WEIGHTS_CAMPUS),
                    "section_capacity": rng.randint(18, 42),
                }
            )
            section_id += 1
    return sections


# Create a master list of all dates to use for calendar looks-ups
def build_dates(terms: list[TermWindow]) -> list[dict]:
    start = min(term.start_date for term in terms) - timedelta(days=180)
    end = max(term.graduation_date for term in terms) + timedelta(days=60)
    rows = []
    for current in daterange(start, end):
        ay = f"{current.year}-{str(current.year + 1)[2:]}" if current.month >= 7 else f"{current.year - 1}-{str(current.year)[2:]}"
        rows.append(
            {
                "date": current.isoformat(),
                "year": current.year,
                "month": current.month,
                "day": current.day,
                "weekday": current.strftime("%A"),
                "academic_year": ay,
            }
        )
    return rows


# Create the fictional student population with diverse backgrounds
def build_students(rng: random.Random, terms: list[TermWindow], programs: list[dict]) -> list[dict]:
    students = []
    for student_id in range(1, STUDENT_COUNT + 1):
        entry_term = rng.choice(terms[:-1])
        admit_type = weighted_choice(rng, WEIGHTS_ADMIT_TYPE)
        residency = weighted_choice(rng, WEIGHTS_RESIDENCY)
        intl = 1 if residency == "international" else 0
        students.append(
            {
                "student_id": student_id,
                "birth_year": rng.randint(1978, 2007),
                "gender": weighted_choice(rng, WEIGHTS_GENDER),
                "ethnicity": weighted_choice(rng, WEIGHTS_ETHNICITY),
                "residency_status": residency,
                "first_generation_flag": rng.choices([0, 1], weights=[1 - PROB_FIRST_GEN, PROB_FIRST_GEN], k=1)[0],
                "international_flag": intl,
                "veteran_flag": rng.choices([0, 1], weights=[1 - PROB_VETERAN, PROB_VETERAN], k=1)[0],
                "pell_eligible_flag": rng.choices([0, 1], weights=[1 - PROB_PELL_ELIGIBLE, PROB_PELL_ELIGIBLE], k=1)[0],
                "admit_type": admit_type,
                "entry_term_id": entry_term.term_id,
            }
        )
    return students


# A helper to find a date a few days after another date
def days_after(base: date, minimum: int, maximum: int, rng: random.Random) -> date:
    return base + timedelta(days=rng.randint(minimum, maximum))


# Simulate students applying for admission to the university
def build_applications(
    rng: random.Random,
    students: list[dict],
    terms: list[TermWindow],
    programs: list[dict],
) -> tuple[list[dict], dict[int, list[dict]], dict[int, int]]:
    term_lookup = {term.term_id: term for term in terms}
    applications = []
    apps_by_student: dict[int, list[dict]] = defaultdict(list)
    current_program: dict[int, int] = {}
    application_id = 1

    for student in students:
        student_id = student["student_id"]
        entry_term = term_lookup[student["entry_term_id"]]
        first_program = rng.choice(programs)["program_id"]
        current_program[student_id] = first_program
        app_count = rng.choices(WEIGHTS_APPS_PER_STUDENT[0], weights=WEIGHTS_APPS_PER_STUDENT[1], k=1)[0]
        candidate_terms = [term for term in terms if term.term_id <= entry_term.term_id]
        if len(candidate_terms) < app_count:
            app_count = len(candidate_terms)
        selected_terms = sorted(rng.sample(candidate_terms, k=app_count), key=lambda item: item.term_id)
        for index, app_term in enumerate(selected_terms):
            on_entry_term = app_term.term_id == entry_term.term_id and index == len(selected_terms) - 1
            applicant_type = student["admit_type"]
            if on_entry_term:
                app_status = weighted_choice(rng, WEIGHTS_APP_STATUS_ENTRY)
                if app_status == "submitted":
                    decision_status = weighted_choice(rng, WEIGHTS_APP_DECISION_ENTRY)
                else:
                    decision_status = None
            else:
                app_status = weighted_choice(rng, WEIGHTS_APP_STATUS_OTHER)
                decision_status = weighted_choice(rng, WEIGHTS_APP_DECISION_OTHER) if app_status == "submitted" else None
            application_date = days_after(app_term.start_date, -140, -25, rng)
            decision_date = days_after(application_date, 10, 55, rng) if decision_status else None
            program_id = current_program[student_id] if on_entry_term else rng.choice(programs)["program_id"]
            row = {
                "application_id": application_id,
                "student_id": student_id,
                "application_term_id": app_term.term_id,
                "application_date": application_date.isoformat(),
                "applicant_type": applicant_type,
                "intended_program_id": program_id,
                "residency_at_application": student["residency_status"],
                "application_status": app_status,
                "decision_status": decision_status,
                "decision_date": decision_date.isoformat() if decision_date else None,
                "first_generation_flag": student["first_generation_flag"],
                "created_at": datetime.combine(application_date, datetime.min.time()).isoformat(),
            }
            applications.append(row)
            apps_by_student[student_id].append(row)
            application_id += 1
    return applications, apps_by_student, current_program


# Simulate students registering for classes and changing majors
def build_registrations_and_programs(
    rng: random.Random,
    students: list[dict],
    terms: list[TermWindow],
    programs: list[dict],
    courses: list[dict],
    sections: list[dict],
    starting_programs: dict[int, int],
) -> tuple[list[dict], dict[tuple[int, int], int], dict[int, list[int]], dict[int, dict[int, int]]]:
    section_by_term: dict[int, list[dict]] = defaultdict(list)
    for section in sections:
        section_by_term[section["term_id"]].append(section)

    program_ids = [program["program_id"] for program in programs]
    registrations = []
    student_term_program: dict[tuple[int, int], int] = {}
    enrolled_terms: dict[int, list[int]] = defaultdict(list)
    term_credits: dict[int, dict[int, int]] = defaultdict(dict)
    registration_id = 1

    for student in students:
        student_id = student["student_id"]
        active_program = starting_programs[student_id]
        stop_term = rng.choices(PROB_STOP_OUT[0], weights=PROB_STOP_OUT[1], k=1)[0]
        last_term = terms[-1].term_id
        if stop_term == "early":
            last_term = min(terms[-1].term_id, student["entry_term_id"] + rng.randint(0, 2))
        elif stop_term == "mid":
            last_term = min(terms[-1].term_id, student["entry_term_id"] + rng.randint(3, 5))
        for term in terms:
            if term.term_id < student["entry_term_id"] or term.term_id > last_term:
                continue
            if term.term_id > student["entry_term_id"] and rng.random() < PROB_TERM_SKIP:
                continue
            if term.term_id > student["entry_term_id"] + 1 and rng.random() < PROB_MAJOR_CHANGE:
                active_program = rng.choice([pid for pid in program_ids if pid != active_program])
            student_term_program[(student_id, term.term_id)] = active_program
            section_pool = section_by_term[term.term_id]
            load_bucket = weighted_choice(
                rng,
                WEIGHTS_LOAD_BUCKET,
            )
            target_credits = {
                "light": rng.randint(1, 5),
                "part_time": rng.randint(6, 11),
                "full_time": rng.randint(12, 15),
                "heavy": rng.randint(16, 18),
            }[load_bucket]
            selected_sections = []
            used_courses = set()
            accumulated = 0
            for section in rng.sample(section_pool, k=min(len(section_pool), 20)):
                course_key = section["course_id"]
                if course_key in used_courses:
                    continue
                selected_sections.append(section)
                used_courses.add(course_key)
                accumulated += next_course_credits(section["course_id"], courses)
                if accumulated >= target_credits:
                    break
            if not selected_sections:
                continue
            enrolled_terms[student_id].append(term.term_id)
            earned_sum = 0
            attempted_sum = 0
            for section in selected_sections:
                credits = next_course_credits(section["course_id"], courses)
                attempted_sum += credits
                status = weighted_choice(rng, WEIGHTS_ENROLL_STATUS)
                drop_date = None
                earned = credits
                census_flag = 1
                if status == "dropped":
                    drop_date_value = days_after(term.start_date, 3, 45, rng)
                    drop_date = drop_date_value.isoformat()
                    census_flag = 0 if drop_date_value <= term.census_date else 1
                    earned = 0
                elif status == "waitlisted":
                    earned = 0
                    census_flag = 0
                else:
                    if rng.random() < PROB_PARTIAL_CREDIT:
                        earned = max(0, credits - 1)
                earned_sum += earned
                registrations.append(
                    {
                        "registration_id": registration_id,
                        "student_id": student_id,
                        "section_id": section["section_id"],
                        "term_id": term.term_id,
                        "registration_date": days_after(term.start_date, -12, 9, rng).isoformat(),
                        "drop_date": drop_date,
                        "enrollment_status": status,
                        "credits_attempted": credits,
                        "credits_earned": earned,
                        "census_enrolled_flag": census_flag,
                        "modality": section["modality"],
                        "campus": section["campus"],
                    }
                )
                registration_id += 1
            term_credits[student_id][term.term_id] = earned_sum
    return registrations, student_term_program, enrolled_terms, term_credits


def next_course_credits(course_id: int, courses: list[dict]) -> int:
    return next(course["credit_hours"] for course in courses if course["course_id"] == course_id)


# Calculate tuition costs and simulate payments and financial aid
def build_transactions_and_summary(
    rng: random.Random,
    students: list[dict],
    terms: list[TermWindow],
    programs: list[dict],
    registrations: list[dict],
    student_term_program: dict[tuple[int, int], int],
) -> tuple[list[dict], list[dict]]:
    reg_groups: dict[tuple[int, int], list[dict]] = defaultdict(list)
    for registration in registrations:
        reg_groups[(registration["student_id"], registration["term_id"])].append(registration)

    program_level = {program["program_id"]: program["degree_level"] for program in programs}
    transactions = []
    summaries = []
    transaction_id = 1

    for student in students:
        residency = student["residency_status"]
        for term in terms:
            key = (student["student_id"], term.term_id)
            regs = reg_groups.get(key, [])
            if not regs:
                continue
            attempted_credits = sum(item["credits_attempted"] for item in regs if item["enrollment_status"] != "waitlisted")
            if attempted_credits == 0:
                continue
            program_id = student_term_program[key]
            degree_level = program_level[program_id]
            rate = {
                "in_state": {"certificate": 185, "associate": 210, "bachelor": 265, "master": 420},
                "out_of_state": {"certificate": 260, "associate": 295, "bachelor": 395, "master": 560},
                "international": {"certificate": 285, "associate": 325, "bachelor": 440, "master": 620},
            }[residency][degree_level]
            tuition = attempted_credits * rate
            mandatory_fees = 120 + attempted_credits * 18
            housing = 0
            modality_mix = [item["modality"] for item in regs if item["enrollment_status"] == "enrolled"]
            if modality_mix and modality_mix.count("in_person") >= max(1, len(modality_mix) // 2) and rng.random() < PROB_LIVES_ON_CAMPUS:
                housing = rng.randint(1200, 2800)
 
            institutional_aid = 0
            external_aid = 0
            waivers = 0
            payments_received = 0
 
            transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -10, 5, rng), "charge", "tuition", None, tuition, "charge", 0))
            transaction_id += 1
            transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -8, 6, rng), "charge", "fee", None, mandatory_fees, "charge", 0))
            transaction_id += 1
            if housing:
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -5, 12, rng), "charge", "housing", None, housing, "charge", 0))
                transaction_id += 1
 
            if student["pell_eligible_flag"] and rng.random() < PROB_GETS_EXTERNAL_AID:
                external_aid = round(min(tuition * rng.uniform(*RANGE_EXTERNAL_AID), 4200), 2)
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -3, 20, rng), "aid", "aid", "aid", external_aid, "credit", 1))
                transaction_id += 1
 
            if rng.random() < PROB_GETS_INSTITUTIONAL_AID:
                institutional_aid = round(min((tuition + mandatory_fees) * rng.uniform(*RANGE_INSTITUTIONAL_AID), 2600), 2)
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -2, 18, rng), "aid", "aid", "aid", institutional_aid, "credit", 1))
                transaction_id += 1
 
            if rng.random() < PROB_GETS_WAIVER:
                waivers = round(mandatory_fees * rng.uniform(*RANGE_WAIVER), 2)
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -1, 25, rng), "waiver", "fee", "waiver", waivers, "credit", 0))
                transaction_id += 1
 
            net_due = tuition + mandatory_fees + housing - institutional_aid - external_aid - waivers
            # Tune payment cohorts to produce finance summary rates that are
            # close to 90% paid by census and 95% paid by term end.
            payment_behavior = weighted_choice(
                rng,
                WEIGHTS_PAYMENT_BEHAVIOR,
            )
            if payment_behavior == "early_full":
                pre_census_payment = round(max(0, net_due), 2)
            else:
                pay_ratio_pre = {
                    "late_full": rng.uniform(*RANGE_PAY_RATIO_LATE),
                    "partial": rng.uniform(*RANGE_PAY_RATIO_PARTIAL),
                }[payment_behavior]
                pre_census_payment = round(max(0, net_due * pay_ratio_pre), 2)
            if pre_census_payment > 0:
                method = weighted_choice(rng, WEIGHTS_PAYMENT_METHOD)
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.start_date, -6, 14, rng), "payment", "payment", method, pre_census_payment, "credit", 1 if method in {"loan", "aid"} else 0))
                transaction_id += 1
                payments_received += pre_census_payment
 
            remaining = max(0.0, net_due - pre_census_payment)
            if remaining > 0 and payment_behavior != "early_full":
                if payment_behavior == "late_full":
                    post_payment = round(remaining, 2)
                else:
                    post_payment = round(remaining * rng.uniform(*RANGE_POST_PAYMENT), 2)
                method = weighted_choice(rng, WEIGHTS_LATE_PAYMENT_METHOD)
                transactions.append(make_transaction(transaction_id, student["student_id"], term.term_id, days_after(term.census_date, 1, 55, rng), "payment", "payment", method, post_payment, "credit", 1 if method in {"loan", "aid"} else 0))
                transaction_id += 1
                payments_received += post_payment

            balance_census = round(net_due - pre_census_payment, 2)
            balance_end = round(net_due - payments_received, 2)
            summaries.append(
                {
                    "student_id": student["student_id"],
                    "term_id": term.term_id,
                    "tuition_assessed": round(tuition, 2),
                    "mandatory_fees_assessed": round(mandatory_fees, 2),
                    "institutional_aid": round(institutional_aid, 2),
                    "external_aid": round(external_aid, 2),
                    "payments_received": round(payments_received, 2),
                    "waivers": round(waivers, 2),
                    "balance_due_census": balance_census,
                    "balance_due_term_end": balance_end,
                    "paid_in_full_flag": 1 if balance_end <= PAID_IN_FULL_THRESHOLD else 0,
                }
            )
    return transactions, summaries


# Create an individual fictional transaction (like a tuition charge or a payment)
def make_transaction(
    transaction_id: int,
    student_id: int,
    term_id: int,
    transaction_date: date,
    transaction_type: str,
    category: str,
    payment_method: str | None,
    amount: float,
    indicator: str,
    aid_related_flag: int,
) -> dict:
    return {
        "transaction_id": transaction_id,
        "student_id": student_id,
        "term_id": term_id,
        "transaction_date": transaction_date.isoformat(),
        "transaction_type": transaction_type,
        "transaction_category": category,
        "payment_method": payment_method,
        "amount": round(amount, 2),
        "charge_or_credit_indicator": indicator,
        "aid_related_flag": aid_related_flag,
    }


# Simulate students applying to graduate after they finish their credits
def build_degree_applications(
    rng: random.Random,
    terms: list[TermWindow],
    student_term_program: dict[tuple[int, int], int],
    enrolled_terms: dict[int, list[int]],
    term_credits: dict[int, dict[int, int]],
) -> list[dict]:
    applications = []
    degree_application_id = 1
    for student_id, term_ids in enrolled_terms.items():
        if len(term_ids) < 3:
            continue
        total_credits = sum(term_credits[student_id].values())
        if total_credits < 24:
            continue
        if rng.random() < (1 - PROB_DEGREE_APPLY):
            continue
        grad_term_id = max(term_ids)
        grad_term = next(term for term in terms if term.term_id == grad_term_id)
        program_id = student_term_program[(student_id, grad_term_id)]
        app_date = days_after(grad_term.end_date, -35, -5, rng)
        expected_completion = grad_term.graduation_date
        award_status = weighted_choice(rng, WEIGHTS_AWARD_STATUS)
        conferral = None
        if award_status == "awarded":
            conferral = days_after(grad_term.graduation_date, 0, 18, rng).isoformat()
        applications.append(
            {
                "degree_application_id": degree_application_id,
                "student_id": student_id,
                "program_id": program_id,
                "graduation_term_id": grad_term_id,
                "application_date": app_date.isoformat(),
                "expected_completion_date": expected_completion.isoformat(),
                "award_status": award_status,
                "award_conferral_date": conferral,
            }
        )
        degree_application_id += 1
    return applications


# Tell the database how to organize all this information (using a schema file)
def load_schema(connection: sqlite3.Connection) -> None:
    connection.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))


# Move all the fictional data from the spreadsheets into the main database
def load_csvs_to_sqlite(connection: sqlite3.Connection, table_order: list[tuple[str, list[str]]]) -> None:
    for table_name, fieldnames in table_order:
        csv_path = CSV_DIR / f"{table_name}.csv"
        with csv_path.open("r", newline="", encoding="utf-8") as handle:
            reader = csv.DictReader(handle)
            rows = []
            for row in reader:
                values = []
                for field in fieldnames:
                    value = row[field]
                    values.append(None if value == "" else value)
                rows.append(tuple(values))
        placeholders = ",".join(["?"] * len(fieldnames))
        connection.executemany(f"INSERT INTO {table_name} ({','.join(fieldnames)}) VALUES ({placeholders})", rows)
    connection.commit()


# The main control room for building the whole university dataset
def main() -> None:
    rng = random.Random(SEED)
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    CSV_DIR.mkdir(parents=True, exist_ok=True)

    terms, term_windows = build_terms()
    programs = build_programs(rng)
    courses = build_courses(rng)
    sections = build_sections(rng, term_windows, courses)
    dates = build_dates(term_windows)
    students = build_students(rng, term_windows, programs)
    applications, apps_by_student, starting_programs = build_applications(rng, students, term_windows, programs)
    del apps_by_student
    registrations, student_term_program, enrolled_terms, term_credits = build_registrations_and_programs(
        rng, students, term_windows, programs, courses, sections, starting_programs
    )
    transactions, finance_summary = build_transactions_and_summary(
        rng, students, term_windows, programs, registrations, student_term_program
    )
    degree_applications = build_degree_applications(rng, term_windows, student_term_program, enrolled_terms, term_credits)

    tables = {
        "dim_term": (terms, list(terms[0].keys())),
        "dim_program": (programs, list(programs[0].keys())),
        "dim_course": (courses, list(courses[0].keys())),
        "dim_section": (sections, list(sections[0].keys())),
        "dim_date": (dates, list(dates[0].keys())),
        "dim_student": (students, list(students[0].keys())),
        "fact_admission_application": (applications, list(applications[0].keys())),
        "fact_course_registration": (registrations, list(registrations[0].keys())),
        "fact_student_account_transaction": (transactions, list(transactions[0].keys())),
        "fact_term_student_finance_summary": (finance_summary, list(finance_summary[0].keys())),
        "fact_degree_application": (degree_applications, list(degree_applications[0].keys())),
    }

    for table_name, (rows, fieldnames) in tables.items():
        csv_write(CSV_DIR / f"{table_name}.csv", rows, fieldnames)

    if DB_PATH.exists():
        DB_PATH.unlink()
    connection = sqlite3.connect(DB_PATH)
    connection.execute("PRAGMA foreign_keys = ON;")
    load_schema(connection)
    load_csvs_to_sqlite(connection, [(name, fieldnames) for name, (_, fieldnames) in tables.items()])
    connection.close()

    print(f"Generated dataset in {OUTPUT_DIR}")
    for table_name, (rows, _) in tables.items():
        print(f"{table_name}: {len(rows)} rows")


if __name__ == "__main__":
    main()
