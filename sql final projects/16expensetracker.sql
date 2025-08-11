-- Create database and use it
CREATE DATABASE IF NOT EXISTS expense_tracker;
USE expense_tracker;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create categories table
CREATE TABLE categories (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create expenses table
CREATE TABLE expenses (
  id INT PRIMARY KEY,
  user_id INT NOT NULL,
  category_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  date DATE NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- Insert sample data into users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample data into categories
INSERT INTO categories (id, name) VALUES
(1, 'Food'),
(2, 'Transport'),
(3, 'Entertainment');

-- Insert sample data into expenses
INSERT INTO expenses (id, user_id, category_id, amount, date) VALUES
(1, 1, 1, 15.50, '2025-08-01'),
(2, 1, 2, 7.25, '2025-08-01'),
(3, 2, 1, 20.00, '2025-08-02'),
(4, 1, 3, 50.00, '2025-08-10'),
(5, 2, 2, 10.00, '2025-08-15');

-- Query 1: Total expenses by category for a user (e.g., user_id = 1)
SELECT c.name AS category, SUM(e.amount) AS total_spent
FROM expenses e
JOIN categories c ON e.category_id = c.id
WHERE e.user_id = 1
GROUP BY c.name
ORDER BY total_spent DESC;

-- Query 2: Total expenses by month (all users)
SELECT DATE_FORMAT(e.date, '%Y-%m') AS month, SUM(e.amount) AS total_spent
FROM expenses e
GROUP BY month
ORDER BY month;

-- Query 3: Expenses for a user in a specific amount range
SELECT e.id, c.name AS category, e.amount, e.date
FROM expenses e
JOIN categories c ON e.category_id = c.id
WHERE e.user_id = 1 AND e.amount BETWEEN 10 AND 50
ORDER BY e.amount DESC;

