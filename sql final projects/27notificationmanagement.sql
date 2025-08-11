-- Create database and use it
CREATE DATABASE IF NOT EXISTS notification_system;
USE notification_system;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create notifications table
CREATE TABLE notifications (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  message VARCHAR(255) NOT NULL,
  status ENUM('unread', 'read') NOT NULL DEFAULT 'unread',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Insert sample users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample notifications
INSERT INTO notifications (user_id, message, status, created_at) VALUES
(1, 'Welcome to the system!', 'unread', '2025-08-01 09:00:00'),
(1, 'Your profile has been updated.', 'read', '2025-08-02 10:00:00'),
(2, 'New message received.', 'unread', '2025-08-03 11:00:00');

-- Query 1: Count unread notifications per user (e.g., user_id=1)
SELECT user_id, COUNT(*) AS unread_count
FROM notifications
WHERE user_id = 1 AND status = 'unread'
GROUP BY user_id;

-- Query 2: Mark notifications as read for a user (e.g., user_id=1)
UPDATE notifications
SET status = 'read'
WHERE user_id = 1 AND status = 'unread';

-- Query 3: Get all notifications for a user ordered by date
SELECT id, message, status, created_at
FROM notifications
WHERE user_id = 1
ORDER BY created_at DESC;

