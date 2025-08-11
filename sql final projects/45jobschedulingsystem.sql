-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS job_scheduling_db;
USE job_scheduling_db;

-- 1. DROP TABLES IF EXIST
DROP TABLE IF EXISTS job_logs;
DROP TABLE IF EXISTS jobs;

-- 2. CREATE TABLES
CREATE TABLE jobs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    frequency VARCHAR(50) NOT NULL  -- e.g., "daily", "hourly"
);

CREATE TABLE job_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    job_id INT NOT NULL,
    run_time DATETIME NOT NULL,
    status ENUM('success', 'failed', 'running') NOT NULL,
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO jobs (name, frequency) VALUES
('Backup Database', 'daily'),
('Generate Reports', 'hourly'),
('Cleanup Temp Files', 'daily');

INSERT INTO job_logs (job_id, run_time, status) VALUES
(1, '2025-08-08 02:00:00', 'success'),
(1, '2025-08-09 02:00:00', 'failed'),
(1, '2025-08-10 02:00:00', 'success'),
(2, '2025-08-10 09:00:00', 'success'),
(2, '2025-08-10 10:00:00', 'running'),
(3, '2025-08-09 23:00:00', 'success');

-- 4. INDEXING for Faster Search
CREATE INDEX idx_job_logs_run_time ON job_logs(run_time);
CREATE INDEX idx_job_logs_status ON job_logs(status);

-- 5. QUERY: Last run time per job
SELECT j.id, j.name, MAX(l.run_time) AS last_run
FROM jobs j
LEFT JOIN job_logs l ON j.id = l.job_id
GROUP BY j.id, j.name;

-- 6. QUERY: Next run time (based on frequency and last run)
-- Example assumes daily = +1 day, hourly = +1 hour
SELECT j.id, j.name,
       CASE
           WHEN j.frequency = 'daily' THEN DATE_ADD(MAX(l.run_time), INTERVAL 1 DAY)
           WHEN j.frequency = 'hourly' THEN DATE_ADD(MAX(l.run_time), INTERVAL 1 HOUR)
           ELSE NULL
       END AS next_run
FROM jobs j
LEFT JOIN job_logs l ON j.id = l.job_id
GROUP BY j.id, j.name, j.frequency;

-- 7. QUERY: Status count per job
SELECT j.id, j.name, l.status, COUNT(*) AS status_count
FROM jobs j
JOIN job_logs l ON j.id = l.job_id
GROUP BY j.id, j.name, l.status
ORDER BY j.id, l.status;

-- 8. EXPLAIN Plan for "last run" query
EXPLAIN SELECT j.id, j.name, MAX(l.run_time) AS last_run
FROM jobs j
LEFT JOIN job_logs l ON j.id = l.job_id
GROUP BY j.id, j.name;

-- 9. SUBQUERY: Jobs that have failed at least once
SELECT DISTINCT j.id, j.name
FROM jobs j
WHERE j.id IN (
    SELECT job_id
    FROM job_logs
    WHERE status = 'failed'
);

-- 10. DENORMALIZED TABLE for quick reporting
DROP TABLE IF EXISTS job_report;
CREATE TABLE job_report AS
SELECT j.id AS job_id, j.name, j.frequency,
       MAX(l.run_time) AS last_run,
       SUM(l.status = 'success') AS total_success,
       SUM(l.status = 'failed') AS total_failed
FROM jobs j
LEFT JOIN job_logs l ON j.id = l.job_id
GROUP BY j.id, j.name, j.frequency;

SELECT * FROM job_report;
