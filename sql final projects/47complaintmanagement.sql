-- 0. CREATE DATABASE (if not exists)
CREATE DATABASE IF NOT EXISTS complaint_management_db;
USE complaint_management_db;

-- 1. DROP TABLES (if they already exist)
DROP TABLE IF EXISTS responses;
DROP TABLE IF EXISTS complaints;
DROP TABLE IF EXISTS departments;

-- 2. CREATE TABLES

-- Departments table
CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Complaints table
CREATE TABLE complaints (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    department_id INT NOT NULL,
    status ENUM('Open', 'In Progress', 'Resolved', 'Closed') DEFAULT 'Open',
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

-- Responses table
CREATE TABLE responses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    responder_id INT NOT NULL, -- could be staff/user ID in a real system
    message TEXT NOT NULL,
    responded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (complaint_id) REFERENCES complaints(id)
);

-- 3. INDEXING for performance
CREATE INDEX idx_department_id ON complaints(department_id);
CREATE INDEX idx_status ON complaints(status);
CREATE INDEX idx_complaint_id ON responses(complaint_id);

-- 4. SAMPLE DATA INSERTION

-- Departments
INSERT INTO departments (name) VALUES
('Water Supply'),
('Electricity'),
('Sanitation');

-- Complaints
INSERT INTO complaints (title, department_id, status) VALUES
('Water leakage in main street', 1, 'Open'),
('Frequent power cuts', 2, 'In Progress'),
('Garbage collection delay', 3, 'Resolved'),
('Low water pressure in Sector 5', 1, 'Open'),
('Street lights not working', 2, 'Closed');

-- Responses
INSERT INTO responses (complaint_id, responder_id, message) VALUES
(1, 101, 'Technician assigned to check leakage.'),
(2, 102, 'Transformer repair scheduled for tomorrow.'),
(3, 103, 'Garbage collection has been resumed.'),
(1, 104, 'Leakage fixed, awaiting inspection.');

-- 5. QUERIES

-- 5.1 Status Summary (count of complaints per status)
SELECT status, COUNT(*) AS total_complaints
FROM complaints
GROUP BY status;

-- 5.2 Department Workload (total complaints per department)
SELECT d.name AS department, COUNT(c.id) AS total_complaints
FROM departments d
LEFT JOIN complaints c ON d.id = c.department_id
GROUP BY d.id, d.name
ORDER BY total_complaints DESC;

-- 5.3 Complaints with latest response
SELECT c.id AS complaint_id, c.title, c.status, r.message, r.responded_at
FROM complaints c
LEFT JOIN responses r 
    ON r.id = (
        SELECT r2.id
        FROM responses r2
        WHERE r2.complaint_id = c.id
        ORDER BY r2.responded_at DESC
        LIMIT 1
    )
ORDER BY c.id;

-- 5.4 Find all open complaints in 'Water Supply' department
SELECT c.id, c.title, c.status
FROM complaints c
JOIN departments d ON c.department_id = d.id
WHERE d.name = 'Water Supply' AND c.status = 'Open';
