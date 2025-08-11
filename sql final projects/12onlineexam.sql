

-- 0. CREATE DATABASE (only if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS online_exam_db;
USE online_exam_db;

-- 1. DROP TABLES (if already exist, to avoid conflicts)
DROP TABLE IF EXISTS student_answers;
DROP TABLE IF EXISTS questions;
DROP TABLE IF EXISTS exams;

-- 2. CREATE TABLES
CREATE TABLE exams (
    id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    date DATE NOT NULL
);

CREATE TABLE questions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    exam_id INT NOT NULL,
    text VARCHAR(255) NOT NULL,
    correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
);

CREATE TABLE student_answers (
    student_id INT NOT NULL,
    question_id INT NOT NULL,
    selected_option CHAR(1) NOT NULL CHECK (selected_option IN ('A','B','C','D')),
    PRIMARY KEY (student_id, question_id),
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
);

-- 3. INDEXES (for faster joins)
CREATE INDEX idx_questions_exam ON questions(exam_id);
CREATE INDEX idx_answers_question ON student_answers(question_id);

-- 4. INSERT SAMPLE DATA
-- Exams
INSERT INTO exams (course_id, date) VALUES
(101, '2025-08-01'),
(102, '2025-08-02');

-- Questions
INSERT INTO questions (exam_id, text, correct_option) VALUES
(1, 'What is the capital of France?', 'B'),
(1, '2 + 2 = ?', 'A'),
(1, 'Which is a programming language?', 'C'),
(2, 'What is H2O commonly called?', 'A'),
(2, 'Sun rises in the?', 'D');

-- Student Answers
INSERT INTO student_answers (student_id, question_id, selected_option) VALUES
(1, 1, 'B'),
(1, 2, 'A'),
(1, 3, 'C'),
(2, 1, 'A'),
(2, 2, 'A'),
(2, 3, 'D'),
(1, 4, 'A'),
(1, 5, 'D'),
(2, 4, 'B'),
(2, 5, 'D');

-- 5. QUERY: Join exams with answers (show each student's response)
SELECT 
    e.id AS exam_id,
    e.course_id,
    q.text AS question_text,
    sa.student_id,
    sa.selected_option,
    q.correct_option
FROM exams e
JOIN questions q ON e.id = q.exam_id
JOIN student_answers sa ON q.id = sa.question_id
ORDER BY e.id, sa.student_id, q.id;

-- 6. QUERY: Calculate scores for each student per exam
SELECT 
    sa.student_id,
    q.exam_id,
    COUNT(*) AS total_questions,
    SUM(CASE WHEN sa.selected_option = q.correct_option THEN 1 ELSE 0 END) AS score
FROM student_answers sa
JOIN questions q ON sa.question_id = q.id
GROUP BY sa.student_id, q.exam_id
ORDER BY q.exam_id, sa.student_id;

-- 7. QUERY: Find students who scored full marks
SELECT 
    sa.student_id,
    q.exam_id,
    COUNT(*) AS total_questions,
    SUM(CASE WHEN sa.selected_option = q.correct_option THEN 1 ELSE 0 END) AS score
FROM student_answers sa
JOIN questions q ON sa.question_id = q.id
GROUP BY sa.student_id, q.exam_id
HAVING score = total_questions;

-- 8. EXPLAIN: Check performance of score calculation query
EXPLAIN SELECT 
    sa.student_id,
    q.exam_id,
    COUNT(*) AS total_questions,
    SUM(CASE WHEN sa.selected_option = q.correct_option THEN 1 ELSE 0 END) AS score
FROM student_answers sa
JOIN questions q ON sa.question_id = q.id
GROUP BY sa.student_id, q.exam_id;
