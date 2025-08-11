-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS timesheet_db;
USE timesheet_db;

-- 2. Employees table
CREATE TABLE IF NOT EXISTS employees (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  dept VARCHAR(100)
);

-- 3. Projects table
CREATE TABLE IF NOT EXISTS projects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- 4. Timesheets table
CREATE TABLE IF NOT EXISTS timesheets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  emp_id INT NOT NULL,
  project_id INT NOT NULL,
  hours DECIMAL(5,2) NOT NULL CHECK (hours > 0),
  date DATE NOT NULL,
  FOREIGN KEY (emp_id) REFERENCES employees(id),
  FOREIGN KEY (project_id) REFERENCES projects(id)
);

-- 5. Sample data inserts
INSERT INTO employees (name, dept) VALUES
('Alice', 'Engineering'),
('Bob', 'Marketing');

INSERT INTO projects (name) VALUES
('Project Apollo'),
('Project Zeus');

INSERT INTO timesheets (emp_id, project_id, hours, date) VALUES
(1, 1, 8.5, '2025-08-01'),
(1, 1, 7.0, '2025-08-02'),
(1, 2, 4.0, '2025-08-02'),
(2, 1, 6.0, '2025-08-01'),
(2, 2, 5.5, '2025-08-03');

-- 6. Query: Fetch timesheet entries with employee and project names
SELECT
  t.id,
  e.name AS employee_name,
  p.name AS project_name,
  t.hours,
  t.date
FROM timesheets t
JOIN employees e ON t.emp_id = e.id
JOIN projects p ON t.project_id = p.id
ORDER BY t.date DESC;

-- 7. Query: Total hours worked by each employee on each project (GROUP BY)
SELECT
  e.id AS employee_id,
  e.name AS employee_name,
  p.id AS project_id,
  p.name AS project_name,
  SUM(t.hours) AS total_hours
FROM timesheets t
JOIN employees e ON t.emp_id = e.id
JOIN projects p ON t.project_id = p.id
GROUP BY e.id, p.id
ORDER BY e.name, p.name;

-- 8. Query: Total hours worked by each employee in a specific month (e.g. August 2025)
SELECT
  e.id AS employee_id,
  e.name AS employee_name,
  SUM(t.hours) AS total_hours_in_month
FROM timesheets t
JOIN employees e ON t.emp_id = e.id
WHERE t.date BETWEEN '2025-08-01' AND '2025-08-31'
GROUP BY e.id
ORDER BY total_hours_in_month DESC;

-- 9. Query: Total hours worked by each employee in a specific week (e.g. week starting 2025-08-01)
SELECT
  e.id AS employee_id,
  e.name AS employee_name,
  SUM(t.hours) AS total_hours_in_week
FROM timesheets t
JOIN employees e ON t.emp_id = e.id
WHERE t.date BETWEEN '2025-08-01' AND '2025-08-07'
GROUP BY e.id
ORDER BY total_hours_in_week DESC;
