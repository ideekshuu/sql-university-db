# University Course Enrollment Database

![SQL](https://img.shields.io/badge/SQL-SQLite-003B57?logo=sqlite&logoColor=white)
![CI](https://img.shields.io/badge/CI-GitHub_Actions-2088FF?logo=githubactions&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

A relational database for managing students, instructors, courses and enrollments, written in SQLite-compatible SQL. It shows schema design with constraints, triggers and views, and analytical queries using joins, CTEs and window functions.

## Features
- **Normalized schema:** 6 tables with primary/foreign keys, `CHECK`, `UNIQUE` and `NOT NULL` constraints, plus indexes.
- **Trigger: capacity check.** Enrollment is rejected when a course is full.
- **Trigger: audit log.** Every new enrollment is recorded automatically.
- **View:** `v_student_gpa` gives each student's credit-weighted GPA.
- **8 analytical queries:** enrollment counts, GPA leaderboard (`RANK`), top student per department (CTE + `ROW_NUMBER`), cross-department detection (`NOT EXISTS`), instructor workload, and semester-over-semester change (`LAG`).

## Entity relationships
```
departments 1─┬─* students ──┐
              ├─* instructors │ 1
              └─* courses ────┼──* enrollments
                    (instructor_id)
```

## Getting started

### Option 1: Python (no install needed)
```bash
python run.py
```

### Option 2: sqlite3 command line (version 3.25 or newer)
```bash
./run.sh
```
On Windows:
```
sqlite3 university.db ".read schema.sql"
sqlite3 university.db ".read seed.sql"
sqlite3 university.db ".read queries.sql"
```

### Option 3: Google Colab or DB Browser for SQLite
Upload `schema.sql`, `seed.sql` and `queries.sql`, then run them in that order.

## Sample output
```
--- 2. Student GPA leaderboard (view + RANK window function)
rank | name        | graded_credits | gpa
1    | Asha Verma  | 11             | 9.09
2    | Sneha Reddy | 3              | 9.0
3    | Meera Nair  | 8              | 8.0

--- 7. Trigger test: MC401 has capacity 2, so the 3rd enrollment must fail
Error: Course is full
```

## Project structure
```
.
├── schema.sql     # tables, indexes, triggers, view
├── seed.sql       # sample data
├── queries.sql    # analytical queries (sqlite3 CLI format)
├── run.py         # cross-platform runner
├── run.sh         # shell runner
└── .github/workflows/ci.yml
```

## What I learned
Database normalization, referential integrity, enforcing business rules with triggers, and analytical SQL with window functions and CTEs.

## Future improvements
- Course prerequisites and a waitlist table
- Stored GPA history per semester
- Port to PostgreSQL or MySQL

## License
MIT. See [LICENSE](LICENSE).
