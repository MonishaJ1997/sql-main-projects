-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS leave_management_db;
USE leave_management_db;

-- 2. Employees table
CREATE TABLE IF NOT EXISTS employees (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- 3. Leave types table
CREATE TABLE IF NOT EXISTS leave_types (
  id INT AUTO_INCREMENT PRIMARY KEY,
  type_name VARCHAR(100) NOT NULL UNIQUE
);

-- 4. Leave requests table
CREATE TABLE IF NOT EXISTS leave_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  emp_id INT NOT NULL,
  leave_type_id INT NOT NULL,
  from_date DATE NOT NULL,
  to_date DATE NOT NULL,
  status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
  CHECK (to_date >= from_date),
  FOREIGN KEY (emp_id) REFERENCES employees(id),
  FOREIGN KEY (leave_type_id) REFERENCES leave_types(id)
);

-- 5. Prevent overlapping leave requests per employee (only for approved or pending requests)
-- MySQL doesn't support complex CHECK constraints, so use a trigger for this

DELIMITER $$

CREATE TRIGGER trg_no_overlapping_leaves BEFORE INSERT ON leave_requests
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM leave_requests
    WHERE emp_id = NEW.emp_id
      AND status IN ('pending', 'approved')
      AND NOT (NEW.to_date < from_date OR NEW.from_date > to_date)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overlapping leave request exists for this employee';
  END IF;
END$$

CREATE TRIGGER trg_no_overlapping_leaves_update BEFORE UPDATE ON leave_requests
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM leave_requests
    WHERE emp_id = NEW.emp_id
      AND status IN ('pending', 'approved')
      AND id <> NEW.id
      AND NOT (NEW.to_date < from_date OR NEW.from_date > to_date)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overlapping leave request exists for this employee';
  END IF;
END$$

DELIMITER ;

-- 6. Sample data inserts

INSERT INTO employees (name) VALUES ('Alice'), ('Bob');
INSERT INTO leave_types (type_name) VALUES ('Sick Leave'), ('Casual Leave'), ('Earned Leave');

INSERT INTO leave_requests (emp_id, leave_type_id, from_date, to_date, status) VALUES
(1, 1, '2025-08-01', '2025-08-03', 'approved'),
(1, 2, '2025-08-10', '2025-08-12', 'pending'),
(2, 3, '2025-08-05', '2025-08-06', 'approved');

-- 7. Query: Aggregate total leave days taken by each employee (only approved leaves)

SELECT 
  e.id AS employee_id,
  e.name,
  SUM(DATEDIFF(to_date, from_date) + 1) AS total_leave_days
FROM leave_requests lr
JOIN employees e ON lr.emp_id = e.id
WHERE lr.status = 'approved'
GROUP BY e.id, e.name
ORDER BY total_leave_days DESC;

-- 8. Query: Get all leave requests with employee and leave type names

SELECT
  lr.id,
  e.name AS employee_name,
  lt.type_name AS leave_type,
  lr.from_date,
  lr.to_date,
  lr.status
FROM leave_requests lr
JOIN employees e ON lr.emp_id = e.id
JOIN leave_types lt ON lr.leave_type_id = lt.id
ORDER BY lr.from_date DESC;
