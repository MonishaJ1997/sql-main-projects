-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS product_return_db;
USE product_return_db;

-- 1. DROP TABLES if already exist
DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS orders;

-- 2. CREATE TABLES
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    order_date DATE NOT NULL
);

CREATE TABLE returns (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    status ENUM('Pending', 'Approved', 'Rejected', 'Processed') DEFAULT 'Pending',
    request_date DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA
INSERT INTO orders (user_id, product_id, order_date) VALUES
(1, 101, '2025-07-01'),
(2, 102, '2025-07-05'),
(3, 103, '2025-07-07'),
(1, 104, '2025-07-09');

INSERT INTO returns (order_id, reason, status, request_date) VALUES
(1, 'Damaged product', 'Pending', '2025-07-10'),
(2, 'Wrong size', 'Approved', '2025-07-12'),
(4, 'Defective item', 'Rejected', '2025-07-13');

-- 4. JOIN orders with returns (all returns with order details)
SELECT r.id AS return_id, o.id AS order_id, o.user_id, o.product_id,
       r.reason, r.status, o.order_date, r.request_date
FROM returns r
JOIN orders o ON r.order_id = o.id;

-- 5. Status reporting: count of returns per status
SELECT status, COUNT(*) AS total_returns
FROM returns
GROUP BY status;

-- 6. Find pending returns older than 7 days
SELECT r.id, o.id AS order_id, r.reason, r.status, r.request_date
FROM returns r
JOIN orders o ON r.order_id = o.id
WHERE r.status = 'Pending' 
  AND DATEDIFF(CURDATE(), r.request_date) > 7;
