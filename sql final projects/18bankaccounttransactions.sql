-- Create database and use it
CREATE DATABASE IF NOT EXISTS bank_transactions;
USE bank_transactions;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create accounts table
CREATE TABLE accounts (
  id INT PRIMARY KEY,
  user_id INT NOT NULL,
  balance DECIMAL(15,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Create transactions table
CREATE TABLE transactions (
  id INT PRIMARY KEY AUTO_INCREMENT,
  account_id INT NOT NULL,
  type ENUM('deposit', 'withdrawal') NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE
);

-- Insert sample data into users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample data into accounts
INSERT INTO accounts (id, user_id, balance) VALUES
(1, 1, 1000.00),
(2, 2, 500.00);

-- Insert sample transactions
INSERT INTO transactions (account_id, type, amount, timestamp) VALUES
(1, 'deposit', 500.00, '2025-08-01 09:00:00'),
(1, 'withdrawal', 200.00, '2025-08-02 14:30:00'),
(2, 'deposit', 300.00, '2025-08-01 10:00:00'),
(2, 'withdrawal', 100.00, '2025-08-03 15:00:00');

-- Query 1: Transaction log for an account (e.g., account_id=1)
SELECT id, type, amount, timestamp
FROM transactions
WHERE account_id = 1
ORDER BY timestamp;

-- Query 2: Calculate running balance using CTE for account_id=1
WITH running_balance AS (
  SELECT
    id,
    account_id,
    type,
    amount,
    timestamp,
    CASE WHEN type = 'deposit' THEN amount ELSE -amount END AS signed_amount,
    SUM(CASE WHEN type = 'deposit' THEN amount ELSE -amount END) 
      OVER (ORDER BY timestamp ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS balance
  FROM transactions
  WHERE account_id = 1
)
SELECT id, type, amount, timestamp, balance
FROM running_balance
ORDER BY timestamp;

