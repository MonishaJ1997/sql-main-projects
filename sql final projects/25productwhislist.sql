-- Create database and use it
CREATE DATABASE IF NOT EXISTS product_wishlist;
USE product_wishlist;

-- Create users table
CREATE TABLE users (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create products table
CREATE TABLE products (
  id INT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- Create wishlist table (many-to-many)
CREATE TABLE wishlist (
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  PRIMARY KEY (user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- Insert sample data into users
INSERT INTO users (id, name) VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

-- Insert sample data into products
INSERT INTO products (id, name) VALUES
(1, 'Laptop'),
(2, 'Smartphone'),
(3, 'Headphones'),
(4, 'Smartwatch');

-- Insert sample wishlist entries
INSERT INTO wishlist (user_id, product_id) VALUES
(1, 1),
(1, 3),
(2, 2),
(2, 3),
(3, 1),
(3, 4);

-- Query 1: List wishlist items for a user (e.g., user_id = 1)
SELECT p.id, p.name
FROM wishlist w
JOIN products p ON w.product_id = p.id
WHERE w.user_id = 1;

-- Query 2: Popular products by number of wishlists
SELECT p.id, p.name, COUNT(w.user_id) AS wish_count
FROM products p
LEFT JOIN wishlist w ON p.id = w.product_id
GROUP BY p.id, p.name
ORDER BY wish_count DESC;

