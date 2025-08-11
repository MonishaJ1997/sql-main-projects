-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS course_feedback_db;
USE course_feedback_db;

-- 1. DROP TABLES IF THEY EXIST
DROP TABLE IF EXISTS feedback;
DROP TABLE IF EXISTS courses;

-- 2. CREATE TABLES
CREATE TABLE courses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL
);

CREATE TABLE feedback (
    id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    user_id INT NOT NULL,
    rating DECIMAL(2,1) CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO courses (title) VALUES
('Introduction to SQL'),
('Advanced Python Programming'),
('Web Development Bootcamp');

INSERT INTO feedback (course_id, user_id, rating, comments) VALUES
(1, 101, 4.5, 'Great course, very informative!'),
(1, 102, 4.0, 'Good content but could use more examples.'),
(2, 103, 5.0, 'Excellent explanations and practical examples.'),
(3, 104, 3.5, 'Decent course, but pace was too fast.'),
(3, 105, 4.2, 'Learned a lot, especially about responsive design.');

-- 4. JOIN courses with feedback
SELECT c.title, f.user_id, f.rating, f.comments
FROM courses c
JOIN feedback f ON c.id = f.course_id;

-- 5. AVG rating per course
SELECT c.title, ROUND(AVG(f.rating), 2) AS avg_rating
FROM courses c
JOIN feedback f ON c.id = f.course_id
GROUP BY c.id, c.title
ORDER BY avg_rating DESC;

-- 6. Sentiment Tracking (simple version based on keywords)
SELECT 
    c.title,
    f.comments,
    CASE
        WHEN f.comments LIKE '%excellent%' OR f.comments LIKE '%great%' OR f.comments LIKE '%good%' THEN 'Positive'
        WHEN f.comments LIKE '%bad%' OR f.comments LIKE '%poor%' OR f.comments LIKE '%slow%' THEN 'Negative'
        ELSE 'Neutral'
    END AS sentiment
FROM courses c
JOIN feedback f ON c.id = f.course_id;
