-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS survey_collection_db;
USE survey_collection_db;

-- 1. DROP TABLES IF EXIST (fresh setup)
DROP TABLE IF EXISTS responses;
DROP TABLE IF EXISTS questions;
DROP TABLE IF EXISTS surveys;

-- 2. SURVEYS TABLE
CREATE TABLE surveys (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL
);

-- 3. QUESTIONS TABLE
CREATE TABLE questions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    survey_id INT NOT NULL,
    question_text VARCHAR(500) NOT NULL,
    FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE
);

-- 4. RESPONSES TABLE
CREATE TABLE responses (
    user_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_text VARCHAR(500) NOT NULL,
    PRIMARY KEY (user_id, question_id),
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
);

-- 5. SAMPLE DATA

-- SURVEYS
INSERT INTO surveys (title) VALUES
('Customer Satisfaction Survey'),
('Employee Feedback Survey');

-- QUESTIONS
INSERT INTO questions (survey_id, question_text) VALUES
(1, 'How satisfied are you with our service?'),
(1, 'Would you recommend us to a friend?'),
(2, 'How do you rate your work-life balance?'),
(2, 'Do you feel valued at work?');

-- RESPONSES
INSERT INTO responses (user_id, question_id, answer_text) VALUES
(1, 1, 'Very Satisfied'),
(1, 2, 'Yes'),
(2, 1, 'Satisfied'),
(2, 2, 'Yes'),
(3, 1, 'Neutral'),
(3, 2, 'No'),
(4, 1, 'Very Satisfied'),
(4, 2, 'Yes'),

(1, 3, 'Good'),
(1, 4, 'Yes'),
(2, 3, 'Average'),
(2, 4, 'No'),
(3, 3, 'Poor'),
(3, 4, 'No');

-- 6. QUERY: Count responses per answer for each question
SELECT 
    q.question_text,
    r.answer_text,
    COUNT(*) AS total_responses
FROM responses r
JOIN questions q ON r.question_id = q.id
GROUP BY q.question_text, r.answer_text
ORDER BY q.question_text, total_responses DESC;

-- 7. QUERY: Count total participants per survey
SELECT 
    s.title AS survey_title,
    COUNT(DISTINCT r.user_id) AS participants
FROM surveys s
JOIN questions q ON s.id = q.survey_id
JOIN responses r ON q.id = r.question_id
GROUP BY s.id, s.title;

-- 8. PIVOT-STYLE SUMMARY: Responses for "Would you recommend us to a friend?"
SELECT
    SUM(CASE WHEN answer_text = 'Yes' THEN 1 ELSE 0 END) AS Yes_Count,
    SUM(CASE WHEN answer_text = 'No' THEN 1 ELSE 0 END) AS No_Count
FROM responses
WHERE question_id = 2;

-- 9. PIVOT-STYLE SUMMARY: Customer Satisfaction ratings
SELECT
    SUM(CASE WHEN answer_text = 'Very Satisfied' THEN 1 ELSE 0 END) AS Very_Satisfied,
    SUM(CASE WHEN answer_text = 'Satisfied' THEN 1 ELSE 0 END) AS Satisfied,
    SUM(CASE WHEN answer_text = 'Neutral' THEN 1 ELSE 0 END) AS Neutral,
    SUM(CASE WHEN answer_text = 'Dissatisfied' THEN 1 ELSE 0 END) AS Dissatisfied
FROM responses
WHERE question_id = 1;
