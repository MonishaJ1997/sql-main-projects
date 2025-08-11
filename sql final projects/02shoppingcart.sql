-- 1. Create a new database and use it
CREATE DATABASE IF NOT EXISTS shopping_cart_db;
USE shopping_cart_db;

-- 2. Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL
);

-- 3. Products table (simplified for this example)
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL CHECK (stock >= 0)
);

-- 4. Carts table
CREATE TABLE IF NOT EXISTS carts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 5. Cart Items table with composite primary key
CREATE TABLE IF NOT EXISTS cart_items (
  cart_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (cart_id, product_id),
  FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 6. Sample data inserts

-- Insert users
INSERT INTO users (name, email) VALUES
('Alice', 'alice@example.com'),
('Bob', 'bob@example.com');

-- Insert products
INSERT INTO products (name, price, stock) VALUES
('Laptop', 1200.00, 10),
('T-Shirt', 20.00, 100),
('Headphones', 150.00, 50);

-- Insert carts (one per user)
INSERT INTO carts (user_id) VALUES
(1),
(2);

-- Insert cart items
INSERT INTO cart_items (cart_id, product_id, quantity) VALUES
(1, 1, 1),  -- Alice has 1 Laptop
(1, 3, 2),  -- Alice has 2 Headphones
(2, 2, 5);  -- Bob has 5 T-Shirts

-- 7. Queries

-- a) Get all products in a user’s cart (for user_id = 1)
SELECT p.id, p.name, p.price, ci.quantity, (p.price * ci.quantity) AS total_price
FROM cart_items ci
JOIN carts c ON ci.cart_id = c.id
JOIN products p ON ci.product_id = p.id
WHERE c.user_id = 1;

-- b) Calculate total cart value for user_id = 1
SELECT SUM(p.price * ci.quantity) AS cart_total
FROM cart_items ci
JOIN carts c ON ci.cart_id = c.id
JOIN products p ON ci.product_id = p.id
WHERE c.user_id = 1;

-- c) Add product to cart (for user_id = 1, product_id = 2, quantity = 3)

-- Step 1: Get cart_id for user_id = 1
SET @cart_id = (SELECT id FROM carts WHERE user_id = 1);

-- Step 2: Insert or update cart item
INSERT INTO cart_items (cart_id, product_id, quantity)
VALUES (@cart_id, 2, 3)
ON DUPLICATE KEY UPDATE quantity = quantity + 3;

-- d) Update quantity of a product in cart
UPDATE cart_items
SET quantity = 4
WHERE cart_id = @cart_id AND product_id = 3;

-- e) Remove a product from cart
DELETE FROM cart_items
WHERE cart_id = @cart_id AND product_id = 1;

-- f) Clear entire cart for user_id = 2
DELETE ci FROM cart_items ci
JOIN carts c ON ci.cart_id = c.id
WHERE c.user_id = 2;
