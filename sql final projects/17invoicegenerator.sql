-- Create database and use it
CREATE DATABASE IF NOT EXISTS invoice_generator;
USE invoice_generator;

-- Create clients table
CREATE TABLE clients (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create invoices table
CREATE TABLE invoices (
  id INT PRIMARY KEY,
  client_id INT NOT NULL,
  date DATE NOT NULL,
  FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
);

-- Create invoice_items table
CREATE TABLE invoice_items (
  id INT PRIMARY KEY AUTO_INCREMENT,
  invoice_id INT NOT NULL,
  description VARCHAR(255) NOT NULL,
  quantity INT NOT NULL,
  rate DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
);

-- Insert sample data into clients
INSERT INTO clients (id, name) VALUES
(1, 'Acme Corp'),
(2, 'Beta LLC');

-- Insert sample data into invoices
INSERT INTO invoices (id, client_id, date) VALUES
(1, 1, '2025-08-01'),
(2, 2, '2025-08-05');

-- Insert sample data into invoice_items
INSERT INTO invoice_items (invoice_id, description, quantity, rate) VALUES
(1, 'Web design services', 10, 50.00),
(1, 'Hosting (1 year)', 1, 100.00),
(2, 'Consulting', 5, 75.00),
(2, 'Software license', 2, 150.00);

-- Query 1: List invoice items with subtotal for a given invoice
SELECT ii.description, ii.quantity, ii.rate, (ii.quantity * ii.rate) AS subtotal
FROM invoice_items ii
WHERE ii.invoice_id = 1;

-- Query 2: Get total amount for each invoice with client info
SELECT i.id AS invoice_id, c.name AS client_name, i.date,
       SUM(ii.quantity * ii.rate) AS total_amount
FROM invoices i
JOIN clients c ON i.client_id = c.id
JOIN invoice_items ii ON i.id = ii.invoice_id
GROUP BY i.id, c.name, i.date;

