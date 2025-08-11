-- 0. CREATE DATABASE (only if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS payment_subscription_db;
USE payment_subscription_db;

-- 1. DROP TABLES (if already exist, to avoid conflicts)
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS users;

-- 2. CREATE TABLES

-- Users table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Subscriptions table
CREATE TABLE subscriptions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    plan_name VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    renewal_cycle VARCHAR(20) NOT NULL CHECK (renewal_cycle IN ('monthly', 'quarterly', 'yearly')),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO users (name) VALUES
('Alice Johnson'),
('Bob Smith'),
('Charlie Brown');

INSERT INTO subscriptions (user_id, plan_name, start_date, renewal_cycle) VALUES
(1, 'Premium Plan', '2025-01-10', 'monthly'),
(2, 'Basic Plan', '2025-04-05', 'quarterly'),
(3, 'Enterprise Plan', '2024-08-15', 'yearly');

-- 4. QUERY: Calculate auto-renewal date based on cycle
SELECT 
    s.id AS subscription_id,
    u.name AS user_name,
    s.plan_name,
    s.start_date,
    s.renewal_cycle,
    CASE 
        WHEN s.renewal_cycle = 'monthly' THEN DATE_ADD(s.start_date, INTERVAL 1 MONTH)
        WHEN s.renewal_cycle = 'quarterly' THEN DATE_ADD(s.start_date, INTERVAL 3 MONTH)
        WHEN s.renewal_cycle = 'yearly' THEN DATE_ADD(s.start_date, INTERVAL 1 YEAR)
    END AS next_renewal_date
FROM subscriptions s
JOIN users u ON s.user_id = u.id;

-- 5. QUERY: Find expired subscriptions (where renewal date is in the past)
SELECT 
    s.id AS subscription_id,
    u.name AS user_name,
    s.plan_name,
    s.start_date,
    s.renewal_cycle,
    CASE 
        WHEN s.renewal_cycle = 'monthly' THEN DATE_ADD(s.start_date, INTERVAL 1 MONTH)
        WHEN s.renewal_cycle = 'quarterly' THEN DATE_ADD(s.start_date, INTERVAL 3 MONTH)
        WHEN s.renewal_cycle = 'yearly' THEN DATE_ADD(s.start_date, INTERVAL 1 YEAR)
    END AS renewal_due_date
FROM subscriptions s
JOIN users u ON s.user_id = u.id
HAVING renewal_due_date < CURDATE();

-- 6. QUERY: Find active subscriptions (renewal date not passed yet)
SELECT 
    s.id AS subscription_id,
    u.name AS user_name,
    s.plan_name,
    s.start_date,
    s.renewal_cycle,
    CASE 
        WHEN s.renewal_cycle = 'monthly' THEN DATE_ADD(s.start_date, INTERVAL 1 MONTH)
        WHEN s.renewal_cycle = 'quarterly' THEN DATE_ADD(s.start_date, INTERVAL 3 MONTH)
        WHEN s.renewal_cycle = 'yearly' THEN DATE_ADD(s.start_date, INTERVAL 1 YEAR)
    END AS renewal_due_date
FROM subscriptions s
JOIN users u ON s.user_id = u.id
HAVING renewal_due_date >= CURDATE();
