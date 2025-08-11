-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS order_management_db;
USE order_management_db;

-- 2. Users table (assuming you want a fresh one here)
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL
);


-- 3. Products table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL CHECK (stock >= 0)
);

-- 4. Orders table
CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  status ENUM('pending', 'processing', 'shipped', 'delivered', 'cancelled') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 5. Order items table
CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 6. Sample data inserts

INSERT INTO users (name, email) VALUES
('Alice', 'alice@example.com'),
('Bob', 'bob@example.com');

INSERT INTO products (name, price, stock) VALUES
('Laptop', 1200.00, 10),
('T-Shirt', 20.00, 100),
('Headphones', 150.00, 50);

-- 7. Transaction example: Place an order for user_id = 1 with 2 products

START TRANSACTION;

-- Insert order
INSERT INTO orders (user_id, status) VALUES (1, 'pending');
SET @order_id = LAST_INSERT_ID();

-- Insert order items
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(@order_id, 1, 1, 1200.00),
(@order_id, 3, 2, 150.00);

-- Update product stock
UPDATE products SET stock = stock - 1 WHERE id = 1;
UPDATE products SET stock = stock - 2 WHERE id = 3;

COMMIT;

-- 8. Query: Get order history with item details for user_id = 1

SELECT
  o.id AS order_id,
  o.status,
  o.created_at,
  oi.product_id,
  p.name AS product_name,
  oi.quantity,
  oi.price,
  (oi.quantity * oi.price) AS total_item_price
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE o.user_id = 1
ORDER BY o.created_at DESC;

-- 9. Query: Get summary order total per order for user_id = 1

SELECT
  o.id AS order_id,
  o.status,
  o.created_at,
  SUM(oi.quantity * oi.price) AS order_total
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
WHERE o.user_id = 1
GROUP BY o.id, o.status, o.created_at
ORDER BY o.created_at DESC;
