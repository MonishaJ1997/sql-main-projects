-- Create the database if not exists and use it
CREATE DATABASE IF NOT EXISTS product_catalog;
USE product_catalog;

-- 1. Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL
);

-- 2. Create brands table
CREATE TABLE IF NOT EXISTS brands (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL
);

-- 3. Create products table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL CHECK (stock >= 0),
  image_url VARCHAR(500),
  category_id INT NOT NULL,
  brand_id INT NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (brand_id) REFERENCES brands(id)
);

-- 4. Indexes to speed up filtering queries
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_brand ON products(brand_id);
CREATE INDEX idx_products_price ON products(price);

-- 5. Sample queries

-- a) List products by category name (e.g., Electronics)
SELECT p.id, p.name, p.price, p.stock, p.image_url, c.name AS category, b.name AS brand
FROM products p
JOIN categories c ON p.category_id = c.id
JOIN brands b ON p.brand_id = b.id
WHERE c.name = 'Electronics'
ORDER BY p.price ASC;

-- b) List products by brand name (e.g., Apple)
SELECT p.id, p.name, p.price, p.stock, p.image_url, c.name AS category, b.name AS brand
FROM products p
JOIN categories c ON p.category_id = c.id
JOIN brands b ON p.brand_id = b.id
WHERE b.name = 'Apple'
ORDER BY p.price DESC;

-- c) Filter products by price range, category, and brand
SELECT p.id, p.name, p.price, p.stock, p.image_url, c.name AS category, b.name AS brand
FROM products p
JOIN categories c ON p.category_id = c.id
JOIN brands b ON p.brand_id = b.id
WHERE p.price BETWEEN 100 AND 500
  AND c.name = 'Apparel'
  AND b.name = 'Nike'
ORDER BY p.price ASC;
