-- Create database and use it
CREATE DATABASE IF NOT EXISTS course_progress;
USE course_progress;

-- Create courses table
CREATE TABLE courses (
  id INT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- Create lessons table
CREATE TABLE lessons (
  id INT PRIMARY KEY,
  course_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- Create progress table
CREATE TABLE progress (
  student_id INT NOT NULL,
  lesson_id INT NOT NULL,
  completed_at DATETIME NOT NULL,
  PRIMARY KEY (student_id, lesson_id),
  FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE
);

-- Insert sample courses
INSERT INTO courses (id, name) VALUES
(1, 'Mathematics'),
(2, 'Physics');

-- Insert sample lessons
INSERT INTO lessons (id, course_id, title) VALUES
(1, 1, 'Algebra'),
(2, 1, 'Calculus'),
(3, 2, 'Mechanics'),
(4, 2, 'Thermodynamics');

-- Insert sample progress
INSERT INTO progress (student_id, lesson_id, completed_at) VALUES
(101, 1, '2025-08-01 10:00:00'),
(101, 3, '2025-08-02 11:00:00'),
(102, 1, '2025-08-01 09:00:00'),
(102, 2, '2025-08-03 14:00:00'),
(102, 3, '2025-08-04 15:00:00');

-- Query 1: Calculate completion % per student per course
SELECT
  p.student_id,
  c.id AS course_id,
  c.name AS course_name,
  COUNT(DISTINCT p.lesson_id) AS lessons_completed,
  total_lessons.total AS total_lessons,
  ROUND(COUNT(DISTINCT p.lesson_id) / total_lessons.total * 100, 2) AS completion_percentage
FROM progress p
JOIN lessons l ON p.lesson_id = l.id
JOIN courses c ON l.course_id = c.id
JOIN (
  SELECT course_id, COUNT(*) AS total
  FROM lessons
  GROUP BY course_id
) total_lessons ON c.id = total_lessons.course_id
GROUP BY p.student_id, c.id, c.name, total_lessons.total
ORDER BY p.student_id, c.id;

