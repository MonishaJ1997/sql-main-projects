-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS project_management_db;
USE project_management_db;

-- 2. Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- 3. Projects table
CREATE TABLE IF NOT EXISTS projects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- 4. Tasks table
CREATE TABLE IF NOT EXISTS tasks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  project_id INT NOT NULL,
  name VARCHAR(255) NOT NULL,
  status ENUM('todo', 'in_progress', 'done') NOT NULL DEFAULT 'todo',
  FOREIGN KEY (project_id) REFERENCES projects(id)
);

-- 5. Task assignments table (many-to-many between tasks and users)
CREATE TABLE IF NOT EXISTS task_assignments (
  task_id INT NOT NULL,
  user_id INT NOT NULL,
  PRIMARY KEY (task_id, user_id),
  FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 6. Sample data inserts
INSERT INTO users (name) VALUES ('Alice'), ('Bob'), ('Charlie');
INSERT INTO projects (name) VALUES ('Project Apollo'), ('Project Zeus');

INSERT INTO tasks (project_id, name, status) VALUES
(1, 'Design UI', 'todo'),
(1, 'Develop Backend', 'in_progress'),
(2, 'Write Documentation', 'done'),
(2, 'Deploy to Server', 'todo');

INSERT INTO task_assignments (task_id, user_id) VALUES
(1, 1),
(2, 1),
(2, 2),
(3, 3);

-- 7. Query: List all tasks with project name, assigned users, and status

SELECT
  t.id AS task_id,
  t.name AS task_name,
  p.name AS project_name,
  t.status,
  GROUP_CONCAT(u.name ORDER BY u.name SEPARATOR ', ') AS assigned_users
FROM tasks t
JOIN projects p ON t.project_id = p.id
LEFT JOIN task_assignments ta ON t.id = ta.task_id
LEFT JOIN users u ON ta.user_id = u.id
GROUP BY t.id, t.name, p.name, t.status
ORDER BY p.name, t.status, t.name;

-- 8. Query: Count tasks by status per project

SELECT
  p.id AS project_id,
  p.name AS project_name,
  t.status,
  COUNT(t.id) AS task_count
FROM projects p
LEFT JOIN tasks t ON p.id = t.project_id
GROUP BY p.id, t.status
ORDER BY p.name, t.status;

-- 9. Query: Get tasks assigned to a specific user (e.g., user_id = 1)

SELECT
  t.id AS task_id,
  t.name AS task_name,
  p.name AS project_name,
  t.status
FROM task_assignments ta
JOIN tasks t ON ta.task_id = t.id
JOIN projects p ON t.project_id = p.id
WHERE ta.user_id = 1
ORDER BY t.status, t.name;
