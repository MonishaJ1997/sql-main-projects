-- Create database and use it
CREATE DATABASE IF NOT EXISTS hotel_booking;
USE hotel_booking;

-- Create rooms table
CREATE TABLE rooms (
  id INT PRIMARY KEY,
  number VARCHAR(10) NOT NULL,
  type VARCHAR(50) NOT NULL
);

-- Create guests table
CREATE TABLE guests (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create bookings table
CREATE TABLE bookings (
  id INT PRIMARY KEY AUTO_INCREMENT,
  room_id INT NOT NULL,
  guest_id INT NOT NULL,
  from_date DATE NOT NULL,
  to_date DATE NOT NULL,
  FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
  FOREIGN KEY (guest_id) REFERENCES guests(id) ON DELETE CASCADE,
  CHECK (to_date >= from_date)
);

-- Insert sample data into rooms
INSERT INTO rooms (id, number, type) VALUES
(1, '101', 'Single'),
(2, '102', 'Double'),
(3, '103', 'Suite');

-- Insert sample data into guests
INSERT INTO guests (id, name) VALUES
(1, 'Alice'),
(2, 'Bob');

-- Insert sample bookings
INSERT INTO bookings (room_id, guest_id, from_date, to_date) VALUES
(1, 1, '2025-08-01', '2025-08-05'),
(2, 2, '2025-08-03', '2025-08-07');

-- Query 1: Find rooms available for given dates (e.g., '2025-08-02' to '2025-08-04')
SELECT r.id, r.number, r.type
FROM rooms r
WHERE r.id NOT IN (
  SELECT b.room_id
  FROM bookings b
  WHERE NOT (b.to_date < '2025-08-02' OR b.from_date > '2025-08-04')
);

-- Explanation of overlap condition:
-- Booking overlaps if NOT (existing_booking_end < requested_start OR existing_booking_start > requested_end)

-- Query 2: Check for booking overlap before inserting a new booking (example for room_id=1 and dates)
SELECT *
FROM bookings
WHERE room_id = 1
  AND NOT (to_date < '2025-08-10' OR from_date > '2025-08-15');

-- If this query returns any row, the booking dates overlap with existing bookings.

