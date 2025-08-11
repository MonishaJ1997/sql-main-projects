-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS qr_code_entry_db;
USE qr_code_entry_db;

-- 1. DROP TABLES (for re-run safety)
DROP TABLE IF EXISTS entry_logs;
DROP TABLE IF EXISTS locations;
DROP TABLE IF EXISTS users;

-- 2. CREATE TABLES

-- Users table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Locations table
CREATE TABLE locations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL
);

-- Entry logs table
CREATE TABLE entry_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    location_id INT NOT NULL,
    entry_time DATETIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (location_id) REFERENCES locations(id)
);

-- 3. INDEXES for performance
CREATE INDEX idx_entry_time ON entry_logs(entry_time);
CREATE INDEX idx_location_id ON entry_logs(location_id);

-- 4. SAMPLE DATA INSERTION

-- Users
INSERT INTO users (name) VALUES
('Alice'), 
('Bob'), 
('Charlie');

-- Locations
INSERT INTO locations (name) VALUES
('Main Office'),
('Warehouse'),
('Conference Hall');

-- Entry Logs
INSERT INTO entry_logs (user_id, location_id, entry_time) VALUES
(1, 1, '2025-08-10 08:30:00'),
(2, 1, '2025-08-10 08:45:00'),
(1, 2, '2025-08-10 09:15:00'),
(3, 3, '2025-08-10 10:00:00'),
(2, 2, '2025-08-11 11:30:00'),
(1, 1, '2025-08-11 12:00:00');

-- 5. QUERIES

-- 5.1 Count entries per location
SELECT l.name AS location_name, COUNT(e.id) AS total_entries
FROM entry_logs e
JOIN locations l ON e.location_id = l.id
GROUP BY l.name
ORDER BY total_entries DESC;

-- 5.2 Filter entries by date (Example: only entries on 2025-08-10)
SELECT u.name AS user_name, l.name AS location_name, e.entry_time
FROM entry_logs e
JOIN users u ON e.user_id = u.id
JOIN locations l ON e.location_id = l.id
WHERE DATE(e.entry_time) = '2025-08-10'
ORDER BY e.entry_time;

-- 5.3 Filter by date range (Example: between 2025-08-10 and 2025-08-11)
SELECT u.name AS user_name, l.name AS location_name, e.entry_time
FROM entry_logs e
JOIN users u ON e.user_id = u.id
JOIN locations l ON e.location_id = l.id
WHERE e.entry_time BETWEEN '2025-08-10 00:00:00' AND '2025-08-11 23:59:59'
ORDER BY e.entry_time;

-- 5.4 Top user with most entries
SELECT u.name AS user_name, COUNT(e.id) AS total_entries
FROM entry_logs e
JOIN users u ON e.user_id = u.id
GROUP BY u.name
ORDER BY total_entries DESC
LIMIT 1;

-- 6. EXPLAIN Example (to check index usage)
EXPLAIN
SELECT l.name, COUNT(e.id)
FROM entry_logs e
JOIN locations l ON e.location_id = l.id
WHERE DATE(e.entry_time) = '2025-08-10'
GROUP BY l.name;
