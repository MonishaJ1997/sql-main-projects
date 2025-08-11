-- Create database and use it
CREATE DATABASE IF NOT EXISTS voting_system;
USE voting_system;

-- Create polls table
CREATE TABLE polls (
  id INT PRIMARY KEY,
  question VARCHAR(255) NOT NULL
);

-- Create options table
CREATE TABLE options (
  id INT PRIMARY KEY,
  poll_id INT NOT NULL,
  option_text VARCHAR(255) NOT NULL,
  FOREIGN KEY (poll_id) REFERENCES polls(id) ON DELETE CASCADE
);

-- Create votes table with UNIQUE constraint to prevent duplicate votes by user on same poll
CREATE TABLE votes (
  user_id INT NOT NULL,
  option_id INT NOT NULL,
  voted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, option_id),
  FOREIGN KEY (option_id) REFERENCES options(id) ON DELETE CASCADE
);

-- Insert sample data into polls
INSERT INTO polls (id, question) VALUES
(1, 'What is your favorite programming language?'),
(2, 'Best season of the year?');

-- Insert sample data into options
INSERT INTO options (id, poll_id, option_text) VALUES
(1, 1, 'Python'),
(2, 1, 'JavaScript'),
(3, 1, 'Java'),
(4, 2, 'Spring'),
(5, 2, 'Summer'),
(6, 2, 'Winter');

-- Insert sample votes
INSERT INTO votes (user_id, option_id, voted_at) VALUES
(1, 1, '2025-08-01 10:00:00'),
(2, 2, '2025-08-01 10:05:00'),
(3, 1, '2025-08-01 10:10:00'),
(1, 5, '2025-08-02 12:00:00');

-- Query 1: Count votes per option for a poll (e.g., poll_id=1)
SELECT o.option_text, COUNT(v.user_id) AS vote_count
FROM options o
LEFT JOIN votes v ON o.id = v.option_id
WHERE o.poll_id = 1
GROUP BY o.id, o.option_text
ORDER BY vote_count DESC;

-- Query 2: Check if a user has already voted in a poll (e.g., user_id=1, poll_id=1)
SELECT COUNT(*) AS has_voted
FROM votes v
JOIN options o ON v.option_id = o.id
WHERE v.user_id = 1 AND o.poll_id = 1;

