-- Create database and use it
CREATE DATABASE IF NOT EXISTS health_records;
USE health_records;

-- Create patients table
CREATE TABLE patients (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  dob DATE
);

-- Create medications table
CREATE TABLE medications (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create prescriptions table
CREATE TABLE prescriptions (
  id INT PRIMARY KEY,
  patient_id INT NOT NULL,
  date DATE NOT NULL,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE
);

-- Create prescription_details table
CREATE TABLE prescription_details (
  prescription_id INT NOT NULL,
  medication_id INT NOT NULL,
  dosage VARCHAR(100),
  PRIMARY KEY (prescription_id, medication_id),
  FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE,
  FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE CASCADE
);

-- Insert sample data into patients
INSERT INTO patients (id, name, dob) VALUES
(1, 'John Doe', '1980-05-15'),
(2, 'Jane Smith', '1990-07-22');

-- Insert sample data into medications
INSERT INTO medications (id, name) VALUES
(1, 'Paracetamol'),
(2, 'Ibuprofen'),
(3, 'Amoxicillin');

-- Insert sample data into prescriptions
INSERT INTO prescriptions (id, patient_id, date) VALUES
(1, 1, '2025-08-01'),
(2, 2, '2025-08-03');

-- Insert sample data into prescription_details
INSERT INTO prescription_details (prescription_id, medication_id, dosage) VALUES
(1, 1, '500mg twice daily'),
(1, 2, '200mg once daily'),
(2, 3, '250mg thrice daily');

-- Query 1: Get all prescriptions for a patient by name
SELECT pr.id AS prescription_id, pr.date, m.name AS medication_name, pd.dosage
FROM prescriptions pr
JOIN patients p ON pr.patient_id = p.id
JOIN prescription_details pd ON pr.id = pd.prescription_id
JOIN medications m ON pd.medication_id = m.id
WHERE p.name = 'John Doe'
ORDER BY pr.date;

-- Query 2: Get all prescriptions on a specific date
SELECT p.name AS patient_name, m.name AS medication_name, pd.dosage
FROM prescriptions pr
JOIN patients p ON pr.patient_id = p.id
JOIN prescription_details pd ON pr.id = pd.prescription_id
JOIN medications m ON pd.medication_id = m.id
WHERE pr.date = '2025-08-01';

