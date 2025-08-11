-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS food_delivery_tracker_db;
USE food_delivery_tracker_db;

-- 1. DROP TABLES (to avoid conflicts during re-run)
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS delivery_agents;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS users;

-- 2. CREATE TABLES

-- Users Table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Restaurants Table
CREATE TABLE restaurants (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Orders Table
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT NOT NULL,
    user_id INT NOT NULL,
    placed_at DATETIME NOT NULL,
    delivered_at DATETIME,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_placed_at (placed_at),
    INDEX idx_delivered_at (delivered_at)
);

-- Delivery Agents Table
CREATE TABLE delivery_agents (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

-- Deliveries Table (Mapping orders to delivery agents)
CREATE TABLE deliveries (
    order_id INT PRIMARY KEY,
    agent_id INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (agent_id) REFERENCES delivery_agents(id)
);

-- 3. INSERT SAMPLE DATA

INSERT INTO users (name) VALUES 
('Alice'), ('Bob'), ('Charlie');

INSERT INTO restaurants (name) VALUES 
('Pizza Palace'), ('Burger Town'), ('Sushi World');

INSERT INTO delivery_agents (name) VALUES 
('David'), ('Emma'), ('Frank');

INSERT INTO orders (restaurant_id, user_id, placed_at, delivered_at) VALUES
(1, 1, '2025-08-01 12:00:00', '2025-08-01 12:30:00'),
(2, 2, '2025-08-01 13:00:00', '2025-08-01 13:45:00'),
(3, 3, '2025-08-01 14:15:00', '2025-08-01 14:50:00'),
(1, 2, '2025-08-02 10:00:00', '2025-08-02 10:35:00');

INSERT INTO deliveries (order_id, agent_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 1);

-- 4. QUERIES

-- A. Delivery Time Analysis (average delivery time in minutes)
SELECT 
    r.name AS restaurant_name,
    AVG(TIMESTAMPDIFF(MINUTE, o.placed_at, o.delivered_at)) AS avg_delivery_time_minutes
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.id
GROUP BY r.name;

-- B. Agent Workload (number of orders handled by each agent)
SELECT 
    da.name AS agent_name,
    COUNT(d.order_id) AS total_orders
FROM deliveries d
JOIN delivery_agents da ON d.agent_id = da.id
GROUP BY da.name;

-- C. Find orders delivered in under 30 minutes
SELECT 
    o.id AS order_id,
    u.name AS customer_name,
    r.name AS restaurant_name,
    TIMESTAMPDIFF(MINUTE, o.placed_at, o.delivered_at) AS delivery_time_minutes
FROM orders o
JOIN users u ON o.user_id = u.id
JOIN restaurants r ON o.restaurant_id = r.id
WHERE TIMESTAMPDIFF(MINUTE, o.placed_at, o.delivered_at) < 30;

-- 5. DENORMALIZED TABLE (For reporting purposes)
CREATE TABLE denorm_orders AS
SELECT 
    o.id AS order_id,
    u.name AS customer_name,
    r.name AS restaurant_name,
    da.name AS agent_name,
    o.placed_at,
    o.delivered_at,
    TIMESTAMPDIFF(MINUTE, o.placed_at, o.delivered_at) AS delivery_time_minutes
FROM orders o
JOIN users u ON o.user_id = u.id
JOIN restaurants r ON o.restaurant_id = r.id
JOIN deliveries d ON o.id = d.order_id
JOIN delivery_agents da ON d.agent_id = da.id;

-- 6. PAGINATION EXAMPLE (Get orders in pages of 2)
SELECT * FROM orders
ORDER BY placed_at DESC
LIMIT 2 OFFSET 0; -- Page 1

SELECT * FROM orders
ORDER BY placed_at DESC
LIMIT 2 OFFSET 2; -- Page 2
