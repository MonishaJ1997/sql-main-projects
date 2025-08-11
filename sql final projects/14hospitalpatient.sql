-- Create the database
CREATE DATABASE IF NOT EXISTS hospital_tracker;
USE hospital_tracker;

-- Create patients table
CREATE TABLE patients (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  dob DATE NOT NULL
);

-- Create doctors table
CREATE TABLE doctors (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  specialization VARCHAR(100) NOT NULL
);

-- Create visits table
CREATE TABLE visits (
  id INT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  visit_time DATETIME NOT NULL,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- Sample data for patients
INSERT INTO patients (id, name, dob) VALUES
(1, 'John Doe', '1980-05-15'),
(2, 'Jane Smith', '1990-07-22'),
(3, 'Alice Johnson', '1975-11-30');

-- Sample data for doctors
INSERT INTO doctors (id, name, specialization) VALUES
(1, 'Dr. Smith', 'Cardiology'),
(2, 'Dr. Brown', 'Neurology'),
(3, 'Dr. Green', 'Orthopedics');

-- Sample data for visits
INSERT INTO visits (id, patient_id, doctor_id, visit_time) VALUES
(1, 1, 1, '2025-08-09 09:00:00'),
(2, 2, 1, '2025-08-09 10:00:00'),
(3, 3, 2, '2025-08-10 11:30:00'),
(4, 1, 3, '2025-08-11 14:00:00');

-- Useful Queries:

-- 1. List patients visited by a specific doctor (e.g., doctor id 1)
SELECT p.id AS patient_id, p.name AS patient_name, v.visit_time
FROM visits v
JOIN patients p ON v.patient_id = p.id
WHERE v.doctor_id = 1
ORDER BY v.visit_time;

-- 2. List visits on a specific date (e.g., 2025-08-09)
SELECT p.name AS patient_name, d.name AS doctor_name, v.visit_time
FROM visits v
JOIN patients p ON v.patient_id = p.id
JOIN doctors d ON v.doctor_id = d.id
WHERE DATE(v.visit_time) = '2025-08-09'
ORDER BY v.visit_time;

-- 3. Find all visits for a patient (e.g., patient id 1)
SELECT d.name AS doctor_name, v.visit_time
FROM visits v
JOIN doctors d ON v.doctor_id = d.id
WHERE v.patient_id = 1
ORDER BY v.visit_time;

-- 4. Find doctors and their specializations
SELECT * FROM doctors;

-- 5. Find patients born before a certain date
SELECT * FROM patients WHERE dob < '1985-01-01';

