-- Create database and use it
CREATE DATABASE IF NOT EXISTS salary_management;
USE salary_management;

-- Create employees table
CREATE TABLE employees (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create salaries table
CREATE TABLE salaries (
  emp_id INT NOT NULL,
  month DATE NOT NULL, -- store first day of month for simplicity
  base DECIMAL(10,2) NOT NULL,
  bonus DECIMAL(10,2) DEFAULT 0,
  PRIMARY KEY (emp_id, month),
  FOREIGN KEY (emp_id) REFERENCES employees(id) ON DELETE CASCADE
);

-- Create deductions table
CREATE TABLE deductions (
  id INT PRIMARY KEY AUTO_INCREMENT,
  emp_id INT NOT NULL,
  month DATE NOT NULL,
  reason VARCHAR(255),
  amount DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (emp_id) REFERENCES employees(id) ON DELETE CASCADE
);

-- Insert sample data into employees
INSERT INTO employees (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample data into salaries
INSERT INTO salaries (emp_id, month, base, bonus) VALUES
(1, '2025-07-01', 3000.00, 500.00),
(2, '2025-07-01', 2800.00, 0.00),
(1, '2025-08-01', 3000.00, 0.00),
(2, '2025-08-01', 2800.00, 300.00);

-- Insert sample data into deductions
INSERT INTO deductions (emp_id, month, reason, amount) VALUES
(1, '2025-07-01', 'Late arrival', 50.00),
(2, '2025-07-01', 'Absent', 100.00),
(1, '2025-08-01', 'Health insurance', 150.00);

-- Query 1: Calculate net salary (base + bonus - deductions) for each employee by month
SELECT
  e.name,
  s.month,
  s.base,
  s.bonus,
  IFNULL(SUM(d.amount), 0) AS total_deductions,
  (s.base + s.bonus - IFNULL(SUM(d.amount), 0)) AS net_salary
FROM salaries s
JOIN employees e ON s.emp_id = e.id
LEFT JOIN deductions d ON s.emp_id = d.emp_id AND s.month = d.month
GROUP BY e.name, s.month, s.base, s.bonus
ORDER BY s.month, e.name;

-- Query 2: List employees who received bonus greater than 0 in a specific month (e.g., August 2025)
SELECT e.name, s.month, s.bonus
FROM salaries s
JOIN employees e ON s.emp_id = e.id
WHERE s.month = '2025-08-01' AND s.bonus > 0;

