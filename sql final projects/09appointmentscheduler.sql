-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS appointment_scheduler_db;
USE appointment_scheduler_db;

-- 2. Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- 3. Services table
CREATE TABLE IF NOT EXISTS services (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- 4. Appointments table
CREATE TABLE IF NOT EXISTS appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  service_id INT NOT NULL,
  appointment_time DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30, -- assuming default appointment duration
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (service_id) REFERENCES services(id)
);

-- 5. Prevent time clashes for same service and overlapping appointment times
-- MySQL does not support CHECK constraints with complex logic, so use triggers

DELIMITER $$

CREATE TRIGGER trg_prevent_appointment_overlap BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
  DECLARE overlap_count INT;

  SELECT COUNT(*) INTO overlap_count
  FROM appointments
  WHERE service_id = NEW.service_id
    AND NOT (
      NEW.appointment_time >= DATE_ADD(appointment_time, INTERVAL duration_minutes MINUTE) OR
      DATE_ADD(NEW.appointment_time, INTERVAL NEW.duration_minutes MINUTE) <= appointment_time
    );

  IF overlap_count > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Appointment time clashes with an existing booking for this service';
  END IF;
END$$

CREATE TRIGGER trg_prevent_appointment_overlap_update BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
  DECLARE overlap_count INT;

  SELECT COUNT(*) INTO overlap_count
  FROM appointments
  WHERE service_id = NEW.service_id
    AND id <> OLD.id
    AND NOT (
      NEW.appointment_time >= DATE_ADD(appointment_time, INTERVAL duration_minutes MINUTE) OR
      DATE_ADD(NEW.appointment_time, INTERVAL NEW.duration_minutes MINUTE) <= appointment_time
    );

  IF overlap_count > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Appointment time clashes with an existing booking for this service';
  END IF;
END$$

DELIMITER ;

-- 6. Sample data inserts

INSERT INTO users (name) VALUES ('Alice'), ('Bob');
INSERT INTO services (name) VALUES ('Massage'), ('Haircut');

INSERT INTO appointments (user_id, service_id, appointment_time, duration_minutes) VALUES
(1, 1, '2025-08-10 10:00:00', 60),
(2, 2, '2025-08-10 10:30:00', 30);

-- 7. Query: Get appointments filtered by date and service

SELECT
  a.id,
  u.name AS user_name,
  s.name AS service_name,
  a.appointment_time,
  a.duration_minutes
FROM appointments a
JOIN users u ON a.user_id = u.id
JOIN services s ON a.service_id = s.id
WHERE DATE(a.appointment_time) = '2025-08-10'
  AND s.name = 'Massage'
ORDER BY a.appointment_time;
