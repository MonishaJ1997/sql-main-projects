-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS fitness_tracker_db;
USE fitness_tracker_db;

-- 1. DROP TABLES (if exist to avoid conflicts)
DROP TABLE IF EXISTS workout_logs;
DROP TABLE IF EXISTS workouts;
DROP TABLE IF EXISTS users;

-- 2. CREATE TABLES
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE workouts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(50) NOT NULL
);

CREATE TABLE workout_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    workout_id INT NOT NULL,
    duration INT NOT NULL, -- duration in minutes
    log_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (workout_id) REFERENCES workouts(id),
    INDEX (log_date),
    INDEX (user_id),
    INDEX (workout_id)
);

-- 3. INSERT SAMPLE DATA
INSERT INTO users (name) VALUES
('Alice'), ('Bob'), ('Charlie');

INSERT INTO workouts (name, type) VALUES
('Morning Run', 'Cardio'),
('Cycling', 'Cardio'),
('Bench Press', 'Strength'),
('Yoga', 'Flexibility');

INSERT INTO workout_logs (user_id, workout_id, duration, log_date) VALUES
(1, 1, 30, '2025-08-01'),
(1, 2, 45, '2025-08-02'),
(2, 3, 40, '2025-08-01'),
(2, 4, 25, '2025-08-03'),
(3, 1, 50, '2025-08-02'),
(1, 3, 35, '2025-08-05'),
(3, 2, 60, '2025-08-05'),
(2, 1, 30, '2025-08-06');

-- 4. WEEKLY SUMMARY PER USER (total workout duration in a week)
SELECT 
    u.name AS user_name,
    YEARWEEK(wl.log_date, 1) AS week_number,
    SUM(wl.duration) AS total_minutes
FROM workout_logs wl
JOIN users u ON wl.user_id = u.id
GROUP BY u.name, YEARWEEK(wl.log_date, 1)
ORDER BY u.name, week_number;

-- 5. JOIN TO GET WORKOUT TYPE FOR EACH LOG
SELECT 
    wl.id AS log_id,
    u.name AS user_name,
    w.name AS workout_name,
    w.type AS workout_type,
    wl.duration,
    wl.log_date
FROM workout_logs wl
JOIN users u ON wl.user_id = u.id
JOIN workouts w ON wl.workout_id = w.id
ORDER BY wl.log_date;

-- 6. FILTER BY DATE RANGE (Example: logs from 2025-08-02 to 2025-08-05)
SELECT 
    u.name AS user_name,
    w.name AS workout_name,
    wl.duration,
    wl.log_date
FROM workout_logs wl
JOIN users u ON wl.user_id = u.id
JOIN workouts w ON wl.workout_id = w.id
WHERE wl.log_date BETWEEN '2025-08-02' AND '2025-08-05'
ORDER BY wl.log_date;

-- 7. INDEX OPTIMIZATION CHECK
EXPLAIN SELECT * FROM workout_logs WHERE log_date BETWEEN '2025-08-02' AND '2025-08-05';
