-- Create database and use it
CREATE DATABASE IF NOT EXISTS recruitment_portal;
USE recruitment_portal;

-- Create jobs table
CREATE TABLE jobs (
  id INT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  company VARCHAR(255) NOT NULL
);

-- Create candidates table
CREATE TABLE candidates (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create applications table
CREATE TABLE applications (
  job_id INT NOT NULL,
  candidate_id INT NOT NULL,
  status ENUM('applied', 'interview', 'hired', 'rejected') NOT NULL DEFAULT 'applied',
  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (job_id, candidate_id),
  FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
  FOREIGN KEY (candidate_id) REFERENCES candidates(id) ON DELETE CASCADE
);

-- Insert sample data into jobs
INSERT INTO jobs (id, title, company) VALUES
(1, 'Software Engineer', 'TechCorp'),
(2, 'Data Analyst', 'DataWorks');

-- Insert sample data into candidates
INSERT INTO candidates (id, name) VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

-- Insert sample data into applications
INSERT INTO applications (job_id, candidate_id, status, applied_at) VALUES
(1, 1, 'applied', '2025-07-01 10:00:00'),
(1, 2, 'interview', '2025-07-02 11:00:00'),
(2, 3, 'applied', '2025-07-03 09:30:00'),
(2, 1, 'hired', '2025-07-04 14:00:00');

-- Query 1: Filter candidates by status (e.g., 'applied')
SELECT c.id, c.name, j.title, j.company, a.status, a.applied_at
FROM applications a
JOIN candidates c ON a.candidate_id = c.id
JOIN jobs j ON a.job_id = j.id
WHERE a.status = 'applied'
ORDER BY a.applied_at DESC;

-- Query 2: Job-wise applicant count
SELECT j.id, j.title, j.company, COUNT(a.candidate_id) AS applicant_count
FROM jobs j
LEFT JOIN applications a ON j.id = a.job_id
GROUP BY j.id, j.title, j.company
ORDER BY applicant_count DESC;

