-- 0. CREATE DATABASE (only if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS inventory_expiry_db;
USE inventory_expiry_db;

-- 1. DROP TABLES (if already exist, to avoid conflicts)
DROP TABLE IF EXISTS batches;
DROP TABLE IF EXISTS products;

-- 2. CREATE TABLES
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE batches (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    expiry_date DATE NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 3. INDEXING (for faster searches by expiry date and product)
CREATE INDEX idx_expiry_date ON batches(expiry_date);
CREATE INDEX idx_product_id ON batches(product_id);

-- 4. INSERT SAMPLE DATA
INSERT INTO products (name) VALUES
('Milk'),
('Bread'),
('Yogurt');

INSERT INTO batches (product_id, quantity, expiry_date) VALUES
(1, 50, '2025-08-05'), -- expired
(1, 30, '2025-08-15'), -- soon to expire
(2, 100, '2025-08-20'),
(3, 20, '2025-07-30'), -- expired
(3, 40, '2025-09-10');

-- 5. QUERY: Expired stock alert (expired before today)
SELECT 
    p.name AS product_name,
    b.id AS batch_id,
    b.quantity,
    b.expiry_date
FROM batches b
JOIN products p ON b.product_id = p.id
WHERE b.expiry_date < CURDATE()
ORDER BY b.expiry_date ASC;

-- 6. QUERY: Stock expiring within next 7 days
SELECT 
    p.name AS product_name,
    b.id AS batch_id,
    b.quantity,
    b.expiry_date
FROM batches b
JOIN products p ON b.product_id = p.id
WHERE b.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
ORDER BY b.expiry_date ASC;

-- 7. QUERY: Remaining stock per product
SELECT 
    p.name AS product_name,
    SUM(b.quantity) AS total_quantity
FROM batches b
JOIN products p ON b.product_id = p.id
WHERE b.expiry_date >= CURDATE()
GROUP BY p.id, p.name
ORDER BY total_quantity DESC;

-- 8. EXPLAIN expired stock query (performance check)
EXPLAIN SELECT 
    p.name,
    b.quantity,
    b.expiry_date
FROM batches b
JOIN products p ON b.product_id = p.id
WHERE b.expiry_date < CURDATE();

-- 9. OPTIONAL: View for quick expired stock check
CREATE OR REPLACE VIEW expired_stock AS
SELECT 
    p.name AS product_name,
    b.id AS batch_id,
    b.quantity,
    b.expiry_date
FROM batches b
JOIN products p ON b.product_id = p.id
WHERE b.expiry_date < CURDATE();
