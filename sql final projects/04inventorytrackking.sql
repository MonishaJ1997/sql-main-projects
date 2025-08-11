-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS inventory_db;
USE inventory_db;

-- 2. Products table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0)
);

-- 3. Suppliers table
CREATE TABLE IF NOT EXISTS suppliers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- 4. Inventory logs table
CREATE TABLE IF NOT EXISTS inventory_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  supplier_id INT,
  action ENUM('add', 'remove') NOT NULL,
  qty INT NOT NULL CHECK (qty > 0),
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id),
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
);

-- 5. Trigger to update stock automatically after insert on inventory_logs

DELIMITER $$

CREATE TRIGGER trg_update_stock_after_insert
AFTER INSERT ON inventory_logs
FOR EACH ROW
BEGIN
  IF NEW.action = 'add' THEN
    UPDATE products SET stock = stock + NEW.qty WHERE id = NEW.product_id;
  ELSEIF NEW.action = 'remove' THEN
    UPDATE products SET stock = GREATEST(stock - NEW.qty, 0) WHERE id = NEW.product_id;
  END IF;
END$$

DELIMITER ;

-- 6. Sample data inserts

INSERT INTO products (name, stock) VALUES ('Laptop', 50), ('T-Shirt', 100);
INSERT INTO suppliers (name) VALUES ('Supplier A'), ('Supplier B');

-- 7. Insert inventory logs example

-- Adding 20 laptops
INSERT INTO inventory_logs (product_id, supplier_id, action, qty) VALUES (1, 1, 'add', 20);

-- Removing 5 T-Shirts (sold or damaged)
INSERT INTO inventory_logs (product_id, supplier_id, action, qty) VALUES (2, NULL, 'remove', 5);

-- 8. Query to get stock status with reorder suggestion

SELECT 
  p.id,
  p.name,
  p.stock,
  CASE
    WHEN p.stock = 0 THEN 'Out of Stock - Reorder immediately'
    WHEN p.stock < 10 THEN 'Low Stock - Reorder soon'
    ELSE 'Stock level sufficient'
  END AS stock_status
FROM products p;
