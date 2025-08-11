

-- 0. CREATE DATABASE (only if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS library_management_db;
USE library_management_db;

-- 1. DROP TABLES (if already exist, to avoid conflicts)
DROP TABLE IF EXISTS borrows;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;

-- 2. CREATE TABLES
CREATE TABLE books (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    author VARCHAR(100) NOT NULL
);

CREATE TABLE members (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE borrows (
    id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE DEFAULT NULL,
    FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
);

-- 3. INDEXES
CREATE INDEX idx_borrows_member ON borrows(member_id);
CREATE INDEX idx_borrows_book ON borrows(book_id);

-- 4. INSERT SAMPLE DATA
INSERT INTO books (title, author) VALUES
('The Great Gatsby', 'F. Scott Fitzgerald'),
('To Kill a Mockingbird', 'Harper Lee'),
('1984', 'George Orwell'),
('The Catcher in the Rye', 'J.D. Salinger');

INSERT INTO members (name) VALUES
('Aarav Patel'),
('Isha Verma'),
('Rohan Singh');

INSERT INTO borrows (member_id, book_id, borrow_date, return_date) VALUES
(1, 1, '2025-07-01', '2025-07-10'),
(1, 2, '2025-07-05', '2025-07-20'),
(2, 3, '2025-07-03', NULL), -- Not yet returned
(3, 4, '2025-07-04', '2025-07-15');

-- 5. QUERY: List all borrowed books with member names
SELECT 
    b.id AS borrow_id,
    m.name AS member_name,
    bk.title AS book_title,
    b.borrow_date,
    b.return_date
FROM borrows b
JOIN members m ON b.member_id = m.id
JOIN books bk ON b.book_id = bk.id
ORDER BY b.borrow_date;

-- 6. QUERY: Find books not yet returned
SELECT 
    m.name AS member_name,
    bk.title AS book_title,
    b.borrow_date
FROM borrows b
JOIN members m ON b.member_id = m.id
JOIN books bk ON b.book_id = bk.id
WHERE b.return_date IS NULL;

-- 7. QUERY: Calculate fine (assume 14-day allowed period, Rs. 5/day late)
SELECT 
    m.name AS member_name,
    bk.title AS book_title,
    b.borrow_date,
    b.return_date,
    CASE
        WHEN b.return_date IS NULL THEN 0
        WHEN DATEDIFF(b.return_date, b.borrow_date) > 14 
            THEN (DATEDIFF(b.return_date, b.borrow_date) - 14) * 5
        ELSE 0
    END AS fine_amount
FROM borrows b
JOIN members m ON b.member_id = m.id
JOIN books bk ON b.book_id = bk.id;

-- 8. QUERY: Current borrowed count per member
SELECT 
    m.name AS member_name,
    COUNT(*) AS borrowed_books_count
FROM borrows b
JOIN members m ON b.member_id = m.id
WHERE b.return_date IS NULL
GROUP BY m.id, m.name;

-- 9. EXPLAIN: Performance check for books not returned query
EXPLAIN SELECT 
    m.name AS member_name,
    bk.title AS book_title,
    b.borrow_date
FROM borrows b
JOIN members m ON b.member_id = m.id
JOIN books bk ON b.book_id = bk.id
WHERE b.return_date IS NULL;
