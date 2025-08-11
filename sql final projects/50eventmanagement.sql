-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS event_management_db;
USE event_management_db;

-- 1. DROP TABLES (to avoid conflicts if rerunning)
DROP TABLE IF EXISTS attendees;
DROP TABLE IF EXISTS events;

-- 2. CREATE TABLES
CREATE TABLE events (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    max_capacity INT NOT NULL
);

CREATE TABLE attendees (
    event_id INT,
    user_id INT,
    registered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (event_id, user_id),
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO events (title, max_capacity) VALUES
('Tech Conference 2025', 3),
('Music Festival', 5),
('Startup Pitch Day', 2);

INSERT INTO attendees (event_id, user_id, registered_at) VALUES
(1, 101, '2025-08-01 10:00:00'),
(1, 102, '2025-08-01 10:15:00'),
(1, 103, '2025-08-01 10:30:00'),
(2, 201, '2025-08-02 09:00:00'),
(2, 202, '2025-08-02 09:10:00'),
(3, 301, '2025-08-03 14:00:00');

-- 4. EVENT-WISE PARTICIPANT COUNT
SELECT e.id, e.title, COUNT(a.user_id) AS participant_count
FROM events e
LEFT JOIN attendees a ON e.id = a.event_id
GROUP BY e.id, e.title;

-- 5. CAPACITY ALERTS (events that are full or over capacity)
SELECT e.id, e.title, COUNT(a.user_id) AS current_count, e.max_capacity,
       CASE 
           WHEN COUNT(a.user_id) >= e.max_capacity THEN 'Capacity Reached'
           ELSE 'Seats Available'
       END AS status
FROM events e
LEFT JOIN attendees a ON e.id = a.event_id
GROUP BY e.id, e.title, e.max_capacity;

-- 6. INDEXES for faster lookups
CREATE INDEX idx_event_title ON events(title);
CREATE INDEX idx_attendee_event ON attendees(event_id);

-- 7. SUBQUERY: Events with most attendees
SELECT id, title, max_capacity
FROM events
WHERE id = (
    SELECT event_id
    FROM attendees
    GROUP BY event_id
    ORDER BY COUNT(user_id) DESC
    LIMIT 1
);

-- 8. VIEW: Event Summary
CREATE OR REPLACE VIEW event_summary AS
SELECT e.id, e.title, e.max_capacity, COUNT(a.user_id) AS current_attendees
FROM events e
LEFT JOIN attendees a ON e.id = a.event_id
GROUP BY e.id, e.title, e.max_capacity;
