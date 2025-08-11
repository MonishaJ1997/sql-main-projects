-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS product_reviews_db;
USE product_reviews_db;

-- 2. Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- 3. Products table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL
);

-- 4. Reviews table
CREATE TABLE IF NOT EXISTS reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  review TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (product_id) REFERENCES products(id),
  UNIQUE KEY uniq_user_product (user_id, product_id) -- prevent duplicate reviews
);

-- 5. Sample data inserts

INSERT INTO users (name) VALUES ('Alice'), ('Bob');
INSERT INTO products (name) VALUES ('Laptop'), ('T-Shirt');

INSERT INTO reviews (user_id, product_id, rating, review) VALUES
(1, 1, 5, 'Excellent laptop!'),
(2, 1, 4, 'Good performance but battery life could be better.'),
(1, 2, 3, 'T-shirt is okay for the price.');

-- 6. Query: Average rating per product

SELECT 
  p.id,
  p.name,
  AVG(r.rating) AS average_rating,
  COUNT(r.id) AS review_count
FROM products p
LEFT JOIN reviews r ON p.id = r.product_id
GROUP BY p.id, p.name
ORDER BY average_rating DESC;

-- 7. Query: Top-rated products with at least 1 review (top 5)

SELECT 
  p.id,
  p.name,
  AVG(r.rating) AS average_rating,
  COUNT(r.id) AS review_count
FROM products p
JOIN reviews r ON p.id = r.product_id
GROUP BY p.id, p.name
HAVING review_count > 0
ORDER BY average_rating DESC, review_count DESC
LIMIT 5;
