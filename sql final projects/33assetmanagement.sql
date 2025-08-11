-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS asset_management_db;
USE asset_management_db;

-- 1. DROP TABLES IF EXIST (for fresh setup)
DROP TABLE IF EXISTS assignments;
DROP TABLE IF EXISTS assets;
DROP TABLE IF EXISTS users;

-- 2. USERS TABLE
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. ASSETS TABLE
CREATE TABLE assets (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    purchase_date DATE,
    status ENUM('Available', 'In Use', 'Maintenance', 'Retired') DEFAULT 'Available'
);

-- 4. ASSIGNMENTS TABLE
CREATE TABLE assignments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    asset_id INT NOT NULL,
    user_id INT NOT NULL,
    assigned_date DATE NOT NULL,
    returned_date DATE DEFAULT NULL,
    FOREIGN KEY (asset_id) REFERENCES assets(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. INDEXES FOR PERFORMANCE
CREATE INDEX idx_asset_id ON assignments(asset_id);
CREATE INDEX idx_user_id ON assignments(user_id);
CREATE INDEX idx_returned_date ON assignments(returned_date);

-- 6. SAMPLE DATA

-- USERS
INSERT INTO users (name, department) VALUES
('Alice', 'IT'),
('Bob', 'Finance'),
('Charlie', 'HR');

-- ASSETS
INSERT INTO assets (name, category, purchase_date, status) VALUES
('Dell Laptop', 'Electronics', '2023-02-15', 'Available'),
('HP Printer', 'Office Equipment', '2022-06-10', 'Available'),
('iPhone 14', 'Electronics', '2023-08-01', 'Available'),
('Projector', 'Office Equipment', '2021-11-20', 'Available');

-- ASSIGNMENTS
-- Assign Dell Laptop to Alice (still in use)
INSERT INTO assignments (asset_id, user_id, assigned_date, returned_date) VALUES
(1, 1, '2024-01-05', NULL);

-- Assign HP Printer to Bob (returned)
INSERT INTO assignments (asset_id, user_id, assigned_date, returned_date) VALUES
(2, 2, '2024-02-01', '2024-04-10');

-- Assign iPhone to Charlie (still in use)
INSERT INTO assignments (asset_id, user_id, assigned_date, returned_date) VALUES
(3, 3, '2024-03-15', NULL);

-- 7. QUERY: Current assets in use
SELECT 
    a.id AS asset_id,
    a.name AS asset_name,
    u.name AS assigned_to,
    asn.assigned_date
FROM assignments asn
JOIN assets a ON asn.asset_id = a.id
JOIN users u ON asn.user_id = u.id
WHERE asn.returned_date IS NULL
ORDER BY asn.assigned_date;

-- 8. QUERY: Historical assignments (including returned assets)
SELECT 
    a.name AS asset_name,
    u.name AS user_name,
    asn.assigned_date,
    asn.returned_date,
    CASE 
        WHEN asn.returned_date IS NULL THEN 'Currently in use'
        ELSE 'Returned'
    END AS status
FROM assignments asn
JOIN assets a ON asn.asset_id = a.id
JOIN users u ON asn.user_id = u.id
ORDER BY asn.assigned_date DESC;

-- 9. QUERY: Assets that are currently available
SELECT 
    a.id AS asset_id,
    a.name AS asset_name,
    a.category
FROM assets a
WHERE a.id NOT IN (
    SELECT asset_id FROM assignments WHERE returned_date IS NULL
)
AND a.status = 'Available';

-- 10. QUERY: Asset usage count (total number of times each asset was assigned)
SELECT 
    a.name AS asset_name,
    COUNT(asn.id) AS times_assigned
FROM assets a
LEFT JOIN assignments asn ON a.id = asn.asset_id
GROUP BY a.id, a.name
ORDER BY times_assigned DESC;
