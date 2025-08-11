-- Create database and use it
CREATE DATABASE IF NOT EXISTS donation_management;
USE donation_management;

-- Create donors table
CREATE TABLE donors (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create causes table
CREATE TABLE causes (
  id INT PRIMARY KEY,
  title VARCHAR(255) NOT NULL
);

-- Create donations table
CREATE TABLE donations (
  id INT PRIMARY KEY AUTO_INCREMENT,
  donor_id INT NOT NULL,
  cause_id INT NOT NULL,
  amount DECIMAL(15,2) NOT NULL,
  donated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (donor_id) REFERENCES donors(id) ON DELETE CASCADE,
  FOREIGN KEY (cause_id) REFERENCES causes(id) ON DELETE CASCADE
);

-- Insert sample data into donors
INSERT INTO donors (id, name) VALUES
(1, 'Alice'),
(2, 'Bob'),
(3, 'Charlie');

-- Insert sample data into causes
INSERT INTO causes (id, title) VALUES
(1, 'Education Fund'),
(2, 'Health Care'),
(3, 'Disaster Relief');

-- Insert sample donations
INSERT INTO donations (donor_id, cause_id, amount, donated_at) VALUES
(1, 1, 100.00, '2025-08-01 10:00:00'),
(2, 1, 150.00, '2025-08-02 11:30:00'),
(3, 2, 200.00, '2025-08-03 09:00:00'),
(1, 3, 50.00, '2025-08-04 14:00:00'),
(2, 3, 75.00, '2025-08-05 15:45:00');

-- Query 1: Sum of donations per cause
SELECT c.title, SUM(d.amount) AS total_donated
FROM causes c
LEFT JOIN donations d ON c.id = d.cause_id
GROUP BY c.id, c.title
ORDER BY total_donated DESC;

-- Query 2: Rank causes by total donations
SELECT c.title, 
       SUM(d.amount) AS total_donated
FROM causes c
LEFT JOIN donations d ON c.id = d.cause_id
GROUP BY c.id, c.title
ORDER BY total_donated DESC;
