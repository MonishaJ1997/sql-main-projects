-- Create database and use it
CREATE DATABASE IF NOT EXISTS messaging_system;
USE messaging_system;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create conversations table
CREATE TABLE conversations (
  id INT PRIMARY KEY
);

-- Create messages table
CREATE TABLE messages (
  id INT PRIMARY KEY AUTO_INCREMENT,
  conversation_id INT NOT NULL,
  sender_id INT NOT NULL,
  message_text TEXT NOT NULL,
  sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Insert sample data into users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

-- Insert sample conversations
INSERT INTO conversations (id) VALUES
(1),
(2);

-- Insert sample messages
INSERT INTO messages (conversation_id, sender_id, message_text, sent_at) VALUES
(1, 1, 'Hey Bob, how are you?', '2025-08-01 09:00:00'),
(1, 2, 'I am good Alice, thanks!', '2025-08-01 09:05:00'),
(1, 1, 'Want to meet later?', '2025-08-01 09:10:00'),
(2, 3, 'Hi Alice, can you send me the report?', '2025-08-02 10:00:00');

-- Query 1: Get recent messages in a conversation (e.g., conversation_id=1)
SELECT m.id, u.name AS sender, m.message_text, m.sent_at
FROM messages m
JOIN users u ON m.sender_id = u.id
WHERE m.conversation_id = 1
ORDER BY m.sent_at DESC
LIMIT 10;

-- Query 2: Get latest message for each conversation
SELECT m1.conversation_id, m1.message_text, m1.sent_at, u.name AS sender
FROM messages m1
JOIN users u ON m1.sender_id = u.id
JOIN (
  SELECT conversation_id, MAX(sent_at) AS max_sent_at
  FROM messages
  GROUP BY conversation_id
) m2 ON m1.conversation_id = m2.conversation_id AND m1.sent_at = m2.max_sent_at
ORDER BY m1.sent_at DESC;

