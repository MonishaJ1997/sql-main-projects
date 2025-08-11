

-- 0. CREATE DATABASE (only if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS course_enrollment_db;
USE course_enrollment_db;

-- 1. DROP TABLES (if already exist, to avoid conflicts)
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;

-- 2. CREATE TABLES
CREATE TABLE courses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    instructor VARCHAR(100) NOT NULL
);

CREATE TABLE students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

CREATE TABLE enrollments (
    course_id INT NOT NULL,
    student_id INT NOT NULL,
    enroll_date DATE NOT NULL,
    PRIMARY KEY (course_id, student_id),
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- 3. INDEXES (for faster lookups on relationships)
CREATE INDEX idx_enrollments_course ON enrollments(course_id);
CREATE INDEX idx_enrollments_student ON enrollments(student_id);

-- 4. INSERT SAMPLE DATA
INSERT INTO courses (title, instructor) VALUES
('Database Systems', 'Dr. Anita Sharma'),
('Web Development', 'Mr. Ramesh Kumar'),
('Data Science', 'Dr. Meena Gupta');

INSERT INTO students (name, email) VALUES
('Aarav Patel', 'aarav.patel@example.com'),
('Isha Verma', 'isha.verma@example.com'),
('Rohan Singh', 'rohan.singh@example.com'),
('Priya Nair', 'priya.nair@example.com');

INSERT INTO enrollments (course_id, student_id, enroll_date) VALUES
(1, 1, '2025-07-01'),
(1, 2, '2025-07-02'),
(2, 1, '2025-07-03'),
(2, 3, '2025-07-04'),
(3, 4, '2025-07-05');

-- 5. QUERY: List all students for each course
SELECT 
    c.title AS course_title,
    s.name AS student_name,
    s.email
FROM enrollments e
JOIN courses c ON e.course_id = c.id
JOIN students s ON e.student_id = s.id
ORDER BY c.title, s.name;

-- 6. QUERY: Count of students enrolled per course
SELECT 
    c.title AS course_title,
    COUNT(e.student_id) AS total_students
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
GROUP BY c.id, c.title
ORDER BY total_students DESC;

-- 7. QUERY: Find courses with no students enrolled
SELECT 
    c.title
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
WHERE e.student_id IS NULL;

-- 8. QUERY: Find students enrolled in multiple courses
SELECT 
    s.name,
    COUNT(e.course_id) AS course_count
FROM students s
JOIN enrollments e ON s.id = e.student_id
GROUP BY s.id, s.name
HAVING COUNT(e.course_id) > 1;

-- 9. EXPLAIN: Performance check for student lookup by course
EXPLAIN SELECT 
    s.name, s.email
FROM enrollments e
JOIN students s ON e.student_id = s.id
WHERE e.course_id = 1;
