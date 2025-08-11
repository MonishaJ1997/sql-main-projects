-- Create database and use it
CREATE DATABASE IF NOT EXISTS loan_tracker;
USE loan_tracker;

-- Create users table (assuming users exist)
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create loans table
CREATE TABLE loans (
  id INT PRIMARY KEY,
  user_id INT NOT NULL,
  principal DECIMAL(15,2) NOT NULL,
  interest_rate DECIMAL(5,2) NOT NULL, -- percentage, e.g. 7.5
  start_date DATE NOT NULL,
  duration_months INT NOT NULL, -- loan duration in months
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Create payments table
CREATE TABLE payments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  loan_id INT NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  paid_on DATE NOT NULL,
  FOREIGN KEY (loan_id) REFERENCES loans(id) ON DELETE CASCADE
);

-- Insert sample users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample loans
INSERT INTO loans (id, user_id, principal, interest_rate, start_date, duration_months) VALUES
(1, 1, 10000.00, 7.5, '2025-01-01', 12),
(2, 2, 5000.00, 6.0, '2025-03-01', 6);

-- Insert sample payments
INSERT INTO payments (loan_id, amount, paid_on) VALUES
(1, 1000.00, '2025-02-01'),
(1, 1000.00, '2025-03-01'),
(2, 500.00, '2025-04-01');

-- Query 1: Total amount paid and remaining principal per loan
SELECT
  l.id AS loan_id,
  u.name AS borrower,
  l.principal,
  IFNULL(SUM(p.amount), 0) AS total_paid,
  (l.principal - IFNULL(SUM(p.amount), 0)) AS remaining_balance
FROM loans l
JOIN users u ON l.user_id = u.id
LEFT JOIN payments p ON l.id = p.loan_id
GROUP BY l.id, u.name, l.principal;

-- Query 2: Loans with next EMI due date (assuming monthly EMI starting from start_date)
SELECT
  l.id AS loan_id,
  u.name AS borrower,
  l.start_date,
  DATE_ADD(l.start_date, INTERVAL COUNT(p.id) MONTH) AS next_emi_due_date,
  l.duration_months,
  COUNT(p.id) AS payments_made
FROM loans l
JOIN users u ON l.user_id = u.id
LEFT JOIN payments p ON l.id = p.loan_id
GROUP BY l.id, u.name, l.start_date, l.duration_months;

