-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS restaurant_reservation_db;
USE restaurant_reservation_db;

-- 1. DROP TABLES IF ALREADY EXIST
DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS tables;

-- 2. CREATE TABLES

-- Tables in the restaurant
CREATE TABLE tables (
    id INT PRIMARY KEY AUTO_INCREMENT,
    table_number INT NOT NULL UNIQUE,
    capacity INT NOT NULL CHECK (capacity > 0)
);

-- Guests
CREATE TABLE guests (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Reservations
CREATE TABLE reservations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT NOT NULL,
    table_id INT NOT NULL,
    date DATE NOT NULL,
    time_slot TIME NOT NULL,
    FOREIGN KEY (guest_id) REFERENCES guests(id) ON DELETE CASCADE,
    FOREIGN KEY (table_id) REFERENCES tables(id) ON DELETE CASCADE
);

-- 3. INDEXING (improves overlap detection and daily summary speed)
CREATE INDEX idx_reservation_date_time ON reservations(date, time_slot);
CREATE INDEX idx_reservation_table ON reservations(table_id);

-- 4. SAMPLE DATA
INSERT INTO tables (table_number, capacity) VALUES
(1, 2),
(2, 4),
(3, 6),
(4, 4);

INSERT INTO guests (name) VALUES
('Alice Johnson'),
('Bob Smith'),
('Charlie Brown'),
('Diana Prince');

INSERT INTO reservations (guest_id, table_id, date, time_slot) VALUES
(1, 1, '2025-08-10', '18:00:00'),
(2, 2, '2025-08-10', '18:00:00'),
(3, 1, '2025-08-10', '19:00:00'),
(4, 3, '2025-08-10', '18:00:00');

-- 5. OVERLAP DETECTION
-- Detect if a table has multiple bookings at the same date/time slot
SELECT 
    r1.id AS reservation_id_1,
    r2.id AS reservation_id_2,
    r1.table_id,
    t.table_number,
    r1.date,
    r1.time_slot
FROM reservations r1
JOIN reservations r2
    ON r1.table_id = r2.table_id
    AND r1.date = r2.date
    AND r1.time_slot = r2.time_slot
    AND r1.id < r2.id
JOIN tables t ON r1.table_id = t.id;

-- 6. DAILY SUMMARY
-- Count total reservations per date and table
SELECT 
    date,
    table_id,
    COUNT(*) AS total_reservations
FROM reservations
GROUP BY date, table_id
ORDER BY date, table_id;

-- 7. FIND AVAILABLE TABLES FOR A DATE/TIME
-- Example: check which tables are free on '2025-08-10' at '18:00'
SELECT *
FROM tables
WHERE id NOT IN (
    SELECT table_id
    FROM reservations
    WHERE date = '2025-08-10'
      AND time_slot = '18:00:00'
);
