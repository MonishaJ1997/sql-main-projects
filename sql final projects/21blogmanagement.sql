-- Create database and use it
CREATE DATABASE IF NOT EXISTS blog_management;
USE blog_management;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create posts table
CREATE TABLE posts (
  id INT PRIMARY KEY,
  user_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  content TEXT NOT NULL,
  published_date DATE NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Create comments table
CREATE TABLE comments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  comment_text TEXT NOT NULL,
  commented_at DATETIME NOT NULL,
  FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Insert sample data into users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

-- Insert sample data into posts
INSERT INTO posts (id, user_id, title, content, published_date) VALUES
(1, 1, 'My First Blog', 'This is the content of my first blog.', '2025-07-01'),
(2, 2, 'Travel Tips', 'Here are some travel tips.', '2025-07-15'),
(3, 1, 'Cooking Recipes', 'Delicious recipes to try.', '2025-08-01');

-- Insert sample data into comments
INSERT INTO comments (post_id, user_id, comment_text, commented_at) VALUES
(1, 2, 'Great post!', '2025-07-02 10:00:00'),
(1, 3, 'Thanks for sharing.', '2025-07-03 14:30:00'),
(2, 1, 'Very helpful tips.', '2025-07-16 09:15:00');

-- Query 1: List posts with comments count
SELECT p.id, p.title, u.name AS author, p.published_date, COUNT(c.id) AS comment_count
FROM posts p
JOIN users u ON p.user_id = u.id
LEFT JOIN comments c ON p.id = c.post_id
GROUP BY p.id, p.title, u.name, p.published_date
ORDER BY p.published_date DESC;

-- Query 2: Get comments with post title and commenter name
SELECT c.comment_text, c.commented_at, p.title AS post_title, u.name AS commenter
FROM comments c
JOIN posts p ON c.post_id = p.id
JOIN users u ON c.user_id = u.id
ORDER BY c.commented_at DESC;

-- Query 3: Filter posts by user (e.g., user_id=1)
SELECT id, title, published_date
FROM posts
WHERE user_id = 1
ORDER BY published_date DESC;

-- Query 4: Filter posts published after a certain date
SELECT id, title, published_date
FROM posts
WHERE published_date >= '2025-07-15'
ORDER BY published_date;

