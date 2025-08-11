-- 1. Create database and use it
CREATE DATABASE IF NOT EXISTS sales_crm_db;
USE sales_crm_db;

-- 2. Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- 3. Leads table
CREATE TABLE IF NOT EXISTS leads (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  source VARCHAR(255)
);

-- 4. Deals table
CREATE TABLE IF NOT EXISTS deals (
  id INT AUTO_INCREMENT PRIMARY KEY,
  lead_id INT NOT NULL,
  user_id INT NOT NULL,
  stage ENUM('new', 'contacted', 'qualified', 'proposal', 'won', 'lost') NOT NULL DEFAULT 'new',
  amount DECIMAL(12, 2) NOT NULL CHECK (amount >= 0),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (lead_id) REFERENCES leads(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 5. Sample data inserts
INSERT INTO users (name) VALUES ('Alice'), ('Bob');
INSERT INTO leads (name, source) VALUES ('Acme Corp', 'Website'), ('Beta LLC', 'Referral');

INSERT INTO deals (lead_id, user_id, stage, amount) VALUES
(1, 1, 'new', 5000.00),
(1, 1, 'contacted', 5000.00),
(1, 1, 'proposal', 4500.00),
(2, 2, 'qualified', 3000.00),
(2, 2, 'won', 3000.00);

-- 6. Query: Show latest stage per deal (assuming deal progresses through stages with increasing id)

WITH ranked_deals AS (
  SELECT
    d.*,
    ROW_NUMBER() OVER (PARTITION BY d.lead_id ORDER BY d.created_at DESC) AS rn
  FROM deals d
)
SELECT
  rd.id,
  rd.lead_id,
  l.name AS lead_name,
  rd.user_id,
  u.name AS user_name,
  rd.stage,
  rd.amount,
  rd.created_at
FROM ranked_deals rd
JOIN leads l ON rd.lead_id = l.id
JOIN users u ON rd.user_id = u.id
WHERE rd.rn = 1
ORDER BY rd.created_at DESC;

-- 7. Query: Total deal amount by user and stage

SELECT
  u.id AS user_id,
  u.name AS user_name,
  d.stage,
  COUNT(d.id) AS deal_count,
  SUM(d.amount) AS total_amount
FROM deals d
JOIN users u ON d.user_id = u.id
GROUP BY u.id, d.stage
ORDER BY u.name, d.stage;

-- 8. Query: Filter deals created in last 30 days and in specific stages

SELECT
  d.id,
  l.name AS lead_name,
  u.name AS user_name,
  d.stage,
  d.amount,
  d.created_at
FROM deals d
JOIN leads l ON d.lead_id = l.id
JOIN users u ON d.user_id = u.id
WHERE d.created_at >= CURDATE() - INTERVAL 30 DAY
  AND d.stage IN ('proposal', 'won')
ORDER BY d.created_at DESC;
