-- Create database and use it
CREATE DATABASE IF NOT EXISTS attendance_tracker;
USE attendance_tracker;

-- Create students table
CREATE TABLE students (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create courses table
CREATE TABLE courses (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create attendance table
CREATE TABLE attendance (
  student_id INT NOT NULL,
  course_id INT NOT NULL,
  date DATE NOT NULL,
  status ENUM('Present', 'Absent') NOT NULL,
  PRIMARY KEY (student_id, course_id, date),
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- Insert sample data into students
INSERT INTO students (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample data into courses
INSERT INTO courses (id, name) VALUES
(1, 'Mathematics'),
(2, 'Physics');

-- Insert sample attendance records
INSERT INTO attendance (student_id, course_id, date, status) VALUES
(1, 1, '2025-08-01', 'Present'),
(1, 2, '2025-08-01', 'Absent'),
(2, 1, '2025-08-01', 'Present'),
(2, 2, '2025-08-01', 'Present'),
(1, 1, '2025-08-02', 'Absent'),
(2, 1, '2025-08-02', 'Present');

-- Query 1: Attendance summary per student and course
SELECT
  s.name AS student_name,
  c.name AS course_name,
  COUNT(CASE WHEN a.status = 'Present' THEN 1 END) AS days_present,
  COUNT(CASE WHEN a.status = 'Absent' THEN 1 END) AS days_absent,
  COUNT(*) AS total_days,
  ROUND(COUNT(CASE WHEN a.status = 'Present' THEN 1 END) / COUNT(*) * 100, 2) AS attendance_percentage
FROM attendance a
JOIN students s ON a.student_id = s.id
JOIN courses c ON a.course_id = c.id
GROUP BY s.name, c.name
ORDER BY s.name, c.name;

-- Query 2: Attendance records for a specific date
SELECT
  s.name AS student_name,
  c.name AS course_name,
  a.status
FROM attendance a
JOIN students s ON a.student_id = s.id
JOIN courses c ON a.course_id = c.id
WHERE a.date = '2025-08-01'
ORDER BY c.name, s.name;

