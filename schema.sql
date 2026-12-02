-- University Course Enrollment System (SQLite / works with minor changes on PostgreSQL & MySQL)
PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS v_student_gpa;
DROP TABLE IF EXISTS audit_log;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
  dept_id   INTEGER PRIMARY KEY,
  name      TEXT NOT NULL UNIQUE
);

CREATE TABLE instructors (
  instructor_id INTEGER PRIMARY KEY,
  name    TEXT NOT NULL,
  dept_id INTEGER NOT NULL REFERENCES departments(dept_id)
);

CREATE TABLE students (
  student_id INTEGER PRIMARY KEY,
  name       TEXT NOT NULL,
  email      TEXT NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
  dept_id    INTEGER NOT NULL REFERENCES departments(dept_id),
  admit_year INTEGER NOT NULL CHECK (admit_year BETWEEN 2000 AND 2100)
);

CREATE TABLE courses (
  course_id     INTEGER PRIMARY KEY,
  code          TEXT NOT NULL UNIQUE,
  title         TEXT NOT NULL,
  credits       INTEGER NOT NULL CHECK (credits BETWEEN 1 AND 6),
  capacity      INTEGER NOT NULL DEFAULT 30 CHECK (capacity > 0),
  dept_id       INTEGER NOT NULL REFERENCES departments(dept_id),
  instructor_id INTEGER REFERENCES instructors(instructor_id)
);

CREATE TABLE enrollments (
  enrollment_id INTEGER PRIMARY KEY,
  student_id    INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
  course_id     INTEGER NOT NULL REFERENCES courses(course_id)   ON DELETE CASCADE,
  semester      TEXT NOT NULL,              -- e.g. '2026-2-Autumn'
  grade_points  REAL CHECK (grade_points BETWEEN 0 AND 10),  -- NULL = not graded yet
  UNIQUE (student_id, course_id, semester)
);

CREATE TABLE audit_log (
  log_id     INTEGER PRIMARY KEY,
  event      TEXT NOT NULL,
  detail     TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_enroll_course  ON enrollments(course_id);
CREATE INDEX idx_enroll_student ON enrollments(student_id);

-- Trigger: block enrollment when a course is full
CREATE TRIGGER trg_capacity_check
BEFORE INSERT ON enrollments
WHEN (SELECT COUNT(*) FROM enrollments
      WHERE course_id = NEW.course_id AND semester = NEW.semester)
     >= (SELECT capacity FROM courses WHERE course_id = NEW.course_id)
BEGIN
  SELECT RAISE(ABORT, 'Course is full');
END;

-- Trigger: audit every new enrollment
CREATE TRIGGER trg_audit_enroll
AFTER INSERT ON enrollments
BEGIN
  INSERT INTO audit_log(event, detail)
  VALUES ('ENROLL', 'student ' || NEW.student_id || ' -> course ' || NEW.course_id || ' (' || NEW.semester || ')');
END;

-- View: credit-weighted GPA per student (graded courses only)
CREATE VIEW v_student_gpa AS
SELECT s.student_id, s.name,
       SUM(c.credits) AS graded_credits,
       ROUND(SUM(e.grade_points * c.credits) * 1.0 / SUM(c.credits), 2) AS gpa
FROM students s
JOIN enrollments e ON e.student_id = s.student_id AND e.grade_points IS NOT NULL
JOIN courses c     ON c.course_id  = e.course_id
GROUP BY s.student_id, s.name;
