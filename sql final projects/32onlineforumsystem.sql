-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS online_forum_db;
USE online_forum_db;

-- 1. DROP TABLES IF EXIST (for fresh setup)
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS threads;
DROP TABLE IF EXISTS users;

-- 2. USERS TABLE
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. THREADS TABLE
CREATE TABLE threads (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. POSTS TABLE
CREATE TABLE posts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    thread_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    parent_post_id INT DEFAULT NULL,  -- NULL means this is a main post in the thread
    posted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (thread_id) REFERENCES threads(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_post_id) REFERENCES posts(id) ON DELETE CASCADE
);

-- 5. INDEXES FOR PERFORMANCE
CREATE INDEX idx_thread_id ON posts(thread_id);
CREATE INDEX idx_parent_post_id ON posts(parent_post_id);
CREATE INDEX idx_user_id ON posts(user_id);

-- 6. SAMPLE DATA

-- USERS
INSERT INTO users (username, email) VALUES
('Alice', 'alice@example.com'),
('Bob', 'bob@example.com'),
('Charlie', 'charlie@example.com');

-- THREADS
INSERT INTO threads (title, user_id) VALUES
('Best programming language?', 1),
('SQL tips and tricks', 2);

-- POSTS
-- Main post in Thread 1
INSERT INTO posts (thread_id, user_id, content, parent_post_id) VALUES
(1, 1, 'I think Python is the best.', NULL);

-- Replies to main post in Thread 1
INSERT INTO posts (thread_id, user_id, content, parent_post_id) VALUES
(1, 2, 'I prefer JavaScript.', 1),
(1, 3, 'C++ is great for performance.', 1);

-- Nested reply (self-join example)
INSERT INTO posts (thread_id, user_id, content, parent_post_id) VALUES
(1, 1, 'True, but Python is easier for beginners.', 2);

-- Main post in Thread 2
INSERT INTO posts (thread_id, user_id, content, parent_post_id) VALUES
(2, 2, 'Always use proper indexing for performance.', NULL);

-- Reply to Thread 2
INSERT INTO posts (thread_id, user_id, content, parent_post_id) VALUES
(2, 3, 'Also normalize your tables.', 6);

-- 7. QUERY: View all posts with reply chain using self-join
SELECT 
    p.id AS post_id,
    p.content AS post_content,
    p.posted_at,
    u.username AS posted_by,
    parent.content AS parent_content
FROM posts p
LEFT JOIN posts parent ON p.parent_post_id = parent.id
JOIN users u ON p.user_id = u.id
ORDER BY p.thread_id, p.parent_post_id, p.posted_at;

-- 8. QUERY: Thread view aggregation (number of posts per thread)
SELECT 
    t.id AS thread_id,
    t.title,
    u.username AS created_by,
    COUNT(p.id) AS total_posts
FROM threads t
JOIN users u ON t.user_id = u.id
LEFT JOIN posts p ON t.id = p.thread_id
GROUP BY t.id, t.title, u.username
ORDER BY total_posts DESC;

-- 9. QUERY: Nested replies for a specific thread (Thread 1 example)
SELECT 
    p.id AS post_id,
    p.content,
    u.username,
    p.parent_post_id
FROM posts p
JOIN users u ON p.user_id = u.id
WHERE p.thread_id = 1
ORDER BY p.parent_post_id, p.id;
