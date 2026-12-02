INSERT INTO departments VALUES (1,'Mathematics & Computing'),(2,'Computer Science'),(3,'Electrical');

INSERT INTO instructors VALUES
 (1,'Dr. Rao',1),(2,'Dr. Sen',2),(3,'Dr. Iyer',2),(4,'Dr. Das',3);

INSERT INTO students VALUES
 (1,'Asha Verma','asha@iitism.ac.in',1,2022),
 (2,'Rohan Gupta','rohan@iitism.ac.in',2,2022),
 (3,'Meera Nair','meera@iitism.ac.in',1,2023),
 (4,'Kabir Singh','kabir@iitism.ac.in',3,2023),
 (5,'Sneha Reddy','sneha@iitism.ac.in',2,2024),
 (6,'Vikram Joshi','vikram@iitism.ac.in',1,2024);

INSERT INTO courses VALUES
 (1,'MC301','Numerical Methods',4,5,1,1),
 (2,'CS201','Data Structures',4,30,2,2),
 (3,'CS305','Database Systems',3,30,2,3),
 (4,'EE210','Signals & Systems',3,30,3,4),
 (5,'MC401','Optimization',3,2,1,1);

INSERT INTO enrollments(student_id,course_id,semester,grade_points) VALUES
 (1,1,'2026-1-Spring',9),(1,2,'2026-1-Spring',10),(1,3,'2026-2-Autumn',8),
 (2,2,'2026-1-Spring',8),(2,3,'2026-1-Spring',7),(2,1,'2026-2-Autumn',NULL),
 (3,1,'2026-1-Spring',7),(3,2,'2026-2-Autumn',9),
 (4,4,'2026-1-Spring',6),(4,2,'2026-2-Autumn',7),
 (5,3,'2026-2-Autumn',9),(5,2,'2026-2-Autumn',NULL),
 (6,1,'2026-2-Autumn',NULL);
