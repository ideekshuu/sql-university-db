.headers on
.mode column

.print '--- 1. Enrollment count per course (LEFT JOIN keeps empty courses)'
SELECT c.code, c.title, COUNT(e.enrollment_id) AS enrolled, c.capacity
FROM courses c LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id ORDER BY enrolled DESC;

.print '--- 2. Student GPA leaderboard (view + RANK window function)'
SELECT RANK() OVER (ORDER BY gpa DESC) AS rank, name, graded_credits, gpa
FROM v_student_gpa;

.print '--- 3. Best student per department (CTE + ROW_NUMBER)'
WITH ranked AS (
  SELECT d.name AS department, g.name AS student, g.gpa,
         ROW_NUMBER() OVER (PARTITION BY d.dept_id ORDER BY g.gpa DESC) AS rn
  FROM v_student_gpa g
  JOIN students s ON s.student_id = g.student_id
  JOIN departments d ON d.dept_id = s.dept_id
)
SELECT department, student, gpa FROM ranked WHERE rn = 1;

.print '--- 4. Students who never took a course outside their own department'
SELECT s.name FROM students s
WHERE NOT EXISTS (
  SELECT 1 FROM enrollments e JOIN courses c ON c.course_id = e.course_id
  WHERE e.student_id = s.student_id AND c.dept_id <> s.dept_id);

.print '--- 5. Instructor workload (distinct students taught)'
SELECT i.name, COUNT(DISTINCT e.student_id) AS students_taught, SUM(c.credits) AS credit_load
FROM instructors i
JOIN courses c ON c.instructor_id = i.instructor_id
LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY i.instructor_id ORDER BY students_taught DESC;

.print '--- 6. Semester-over-semester average grade per student (LAG)'
SELECT name, semester, ROUND(avg_gp,2) AS avg_gp,
       ROUND(avg_gp - LAG(avg_gp) OVER (PARTITION BY student_id ORDER BY semester),2) AS change
FROM (
  SELECT s.student_id, s.name, e.semester, AVG(e.grade_points) AS avg_gp
  FROM students s JOIN enrollments e ON e.student_id = s.student_id
  WHERE e.grade_points IS NOT NULL
  GROUP BY s.student_id, e.semester
) ORDER BY name, semester;

.print '--- 7. Trigger test: MC401 has capacity 2, so the 3rd enrollment must fail'
INSERT INTO enrollments(student_id,course_id,semester) VALUES (1,5,'2026-2-Autumn');
INSERT INTO enrollments(student_id,course_id,semester) VALUES (3,5,'2026-2-Autumn');
INSERT INTO enrollments(student_id,course_id,semester) VALUES (6,5,'2026-2-Autumn');

.print '--- 8. Audit log (last 3)'
SELECT * FROM audit_log ORDER BY log_id DESC LIMIT 3;
