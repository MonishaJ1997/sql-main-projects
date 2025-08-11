-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS vehicle_rental_db;
USE vehicle_rental_db;

-- 1. DROP TABLES (to avoid conflicts)
DROP TABLE IF EXISTS rentals;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS customers;

-- 2. CREATE TABLES
CREATE TABLE vehicles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    type VARCHAR(50) NOT NULL,
    plate_number VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE rentals (
    id INT PRIMARY KEY AUTO_INCREMENT,
    vehicle_id INT NOT NULL,
    customer_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO vehicles (type, plate_number) VALUES
('Car', 'TN01AB1234'),
('Bike', 'TN02XY5678'),
('Van', 'TN03KL9101');

INSERT INTO customers (name) VALUES
('John Doe'),
('Alice Smith'),
('Robert Brown');

INSERT INTO rentals (vehicle_id, customer_id, start_date, end_date) VALUES
(1, 1, '2025-08-01', '2025-08-05'),
(2, 2, '2025-08-03', '2025-08-04');

-- 4. VEHICLE AVAILABILITY CHECK (e.g., for '2025-08-04')
SELECT v.id, v.type, v.plate_number
FROM vehicles v
WHERE v.id NOT IN (
    SELECT vehicle_id
    FROM rentals
    WHERE '2025-08-04' BETWEEN start_date AND end_date
);

-- 5. DURATION-BASED CHARGE CALCULATION
-- Assume per-day charges: Car=1000, Bike=500, Van=1500
SELECT r.id AS rental_id,
       c.name AS customer_name,
       v.type AS vehicle_type,
       DATEDIFF(r.end_date, r.start_date) + 1 AS rental_days,
       CASE 
           WHEN v.type = 'Car' THEN (DATEDIFF(r.end_date, r.start_date) + 1) * 1000
           WHEN v.type = 'Bike' THEN (DATEDIFF(r.end_date, r.start_date) + 1) * 500
           WHEN v.type = 'Van' THEN (DATEDIFF(r.end_date, r.start_date) + 1) * 1500
           ELSE 0
       END AS total_charge
FROM rentals r
JOIN vehicles v ON r.vehicle_id = v.id
JOIN customers c ON r.customer_id = c.id;

-- 6. LIST CURRENTLY RENTED VEHICLES
SELECT v.id, v.type, v.plate_number, c.name, r.start_date, r.end_date
FROM rentals r
JOIN vehicles v ON r.vehicle_id = v.id
JOIN customers c ON r.customer_id = c.id
WHERE CURDATE() BETWEEN r.start_date AND r.end_date;
