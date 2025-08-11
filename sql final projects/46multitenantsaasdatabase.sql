-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS multi_tenant_saas_db;
USE multi_tenant_saas_db;

-- 1. DROP TABLES (if exist, to avoid conflicts)
DROP TABLE IF EXISTS data;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS tenants;

-- 2. CREATE TABLES

-- Tenants table (stores each client's account)
CREATE TABLE tenants (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Users table (users belong to a tenant)
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    tenant_id INT NOT NULL,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
        ON DELETE CASCADE
);

-- Data table (records stored per tenant)
CREATE TABLE data (
    id INT PRIMARY KEY AUTO_INCREMENT,
    tenant_id INT NOT NULL,
    content TEXT NOT NULL,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
        ON DELETE CASCADE
);

-- 3. INSERT SAMPLE DATA

INSERT INTO tenants (name) VALUES
('Tenant Alpha'),
('Tenant Beta');

INSERT INTO users (name, tenant_id) VALUES
('Alice', 1),
('Bob', 1),
('Charlie', 2),
('David', 2);

INSERT INTO data (tenant_id, content) VALUES
(1, 'Alpha report Q1'),
(1, 'Alpha sales data'),
(2, 'Beta report Q1'),
(2, 'Beta support ticket');

-- 4. QUERIES

-- 4.1 Retrieve all data for a specific tenant (Tenant Alpha)
SELECT d.*
FROM data d
JOIN tenants t ON d.tenant_id = t.id
WHERE t.name = 'Tenant Alpha';

-- 4.2 Get all users for a specific tenant (Tenant Beta)
SELECT u.*
FROM users u
JOIN tenants t ON u.tenant_id = t.id
WHERE t.name = 'Tenant Beta';

-- 4.3 Count number of data records per tenant
SELECT t.name AS tenant_name, COUNT(d.id) AS data_count
FROM tenants t
LEFT JOIN data d ON t.id = d.tenant_id
GROUP BY t.id, t.name;

-- 4.4 Query partitioning: retrieve data by tenant_id = 1
SELECT * FROM data
WHERE tenant_id = 1;

-- 5. INDEXING (for performance on tenant-based queries)
CREATE INDEX idx_data_tenant_id ON data(tenant_id);
CREATE INDEX idx_users_tenant_id ON users(tenant_id);
