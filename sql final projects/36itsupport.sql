-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS it_support_ticket_db;
USE it_support_ticket_db;

-- 1. DROP TABLES IF EXISTS (to avoid conflicts when rerunning)
DROP TABLE IF EXISTS assignments;
DROP TABLE IF EXISTS tickets;
DROP TABLE IF EXISTS support_staff;
DROP TABLE IF EXISTS users;

-- 2. CREATE TABLES

-- Users Table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

-- Support Staff Table
CREATE TABLE support_staff (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Tickets Table
CREATE TABLE tickets (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    issue VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    status ENUM('Open', 'In Progress', 'Resolved', 'Closed') DEFAULT 'Open',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Assignments Table (linking tickets to support staff)
CREATE TABLE assignments (
    ticket_id INT NOT NULL,
    staff_id INT NOT NULL,
    PRIMARY KEY (ticket_id, staff_id),
    FOREIGN KEY (ticket_id) REFERENCES tickets(id),
    FOREIGN KEY (staff_id) REFERENCES support_staff(id)
);

-- 3. INSERT SAMPLE DATA

INSERT INTO users (name, email) VALUES
('Alice Johnson', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com');

INSERT INTO support_staff (name) VALUES
('David Miller'),
('Eva Wilson'),
('Frank Thomas');

INSERT INTO tickets (user_id, issue, category, status, created_at, resolved_at) VALUES
(1, 'Cannot login to email', 'Login Issues', 'Resolved', '2025-08-01 09:00:00', '2025-08-01 10:30:00'),
(2, 'Printer not working', 'Hardware', 'In Progress', '2025-08-02 11:15:00', NULL),
(3, 'VPN connection failed', 'Network', 'Resolved', '2025-08-03 08:45:00', '2025-08-03 09:15:00'),
(1, 'Forgot password', 'Login Issues', 'Closed', '2025-08-04 13:20:00', '2025-08-04 13:50:00');

INSERT INTO assignments (ticket_id, staff_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 1);

-- 4. QUERIES

-- (a) Average resolution time for resolved tickets
SELECT 
    AVG(TIMESTAMPDIFF(MINUTE, created_at, resolved_at)) AS avg_resolution_minutes
FROM tickets
WHERE resolved_at IS NOT NULL;

-- (b) Ticket volume by category
SELECT 
    category,
    COUNT(*) AS total_tickets
FROM tickets
GROUP BY category
ORDER BY total_tickets DESC;

-- (c) View tickets with assigned support staff
SELECT 
    t.id AS ticket_id,
    t.issue,
    t.category,
    t.status,
    u.name AS user_name,
    s.name AS staff_name
FROM tickets t
JOIN users u ON t.user_id = u.id
LEFT JOIN assignments a ON t.id = a.ticket_id
LEFT JOIN support_staff s ON a.staff_id = s.id;

-- (d) Tickets still open
SELECT * 
FROM tickets
WHERE status IN ('Open', 'In Progress');

-- (e) Resolved tickets in last 7 days
SELECT * 
FROM tickets
WHERE resolved_at >= DATE_SUB(NOW(), INTERVAL 7 DAY);

-- 5. INDEXING for performance
CREATE INDEX idx_ticket_category ON tickets(category);
CREATE INDEX idx_ticket_status ON tickets(status);
CREATE INDEX idx_ticket_created ON tickets(created_at);
