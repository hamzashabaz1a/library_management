

CREATE DATABASE IF NOT EXISTS library_management;
USE library_management;

CREATE TABLE authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    city VARCHAR(50),
    country VARCHAR(50),
    phone VARCHAR(15),
    email VARCHAR(100),
    website VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    author_id INT NOT NULL,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    publication_year INT,
    edition INT DEFAULT 1,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2),
    language VARCHAR(50) DEFAULT 'English',
    pages INT,
    description TEXT,
    rack_number VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE RESTRICT,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT,
    INDEX idx_title (title),
    INDEX idx_isbn (isbn),
    INDEX idx_author (author_id),
    INDEX idx_category (category_id)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    membership_number VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(255),
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(10),
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Other'),
    membership_type ENUM('Student', 'Faculty', 'Staff', 'General') NOT NULL,
    membership_date DATE NOT NULL,
    expiry_date DATE,
    status ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    outstanding_fees DECIMAL(10, 2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_membership_number (membership_number),
    INDEX idx_email (email),
    INDEX idx_status (status)
);

CREATE TABLE borrowing_records (
    borrow_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    status ENUM('Active', 'Returned', 'Overdue') DEFAULT 'Active',
    fine_amount DECIMAL(10, 2) DEFAULT 0,
    fine_paid BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    INDEX idx_member (member_id),
    INDEX idx_book (book_id),
    INDEX idx_status (status),
    INDEX idx_borrow_date (borrow_date)
);

CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    expected_availability_date DATE,
    status ENUM('Pending', 'Ready', 'Cancelled') DEFAULT 'Pending',
    priority INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    INDEX idx_member (member_id),
    INDEX idx_book (book_id),
    INDEX idx_status (status)
);

CREATE TABLE fines (
    fine_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    borrow_id INT,
    fine_amount DECIMAL(10, 2) NOT NULL,
    fine_type ENUM('Overdue', 'Damage', 'Loss', 'Other') DEFAULT 'Overdue',
    issue_date DATE NOT NULL,
    due_date DATE,
    paid_date DATE,
    status ENUM('Pending', 'Paid', 'Waived') DEFAULT 'Pending',
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (borrow_id) REFERENCES borrowing_records(borrow_id) ON DELETE SET NULL,
    INDEX idx_member (member_id),
    INDEX idx_status (status)
);

CREATE TABLE staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    position VARCHAR(50) NOT NULL,
    department VARCHAR(50),
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2),
    status ENUM('Active', 'Inactive', 'On Leave') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_position (position)
);

CREATE TABLE notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    notification_type ENUM('Due Reminder', 'Overdue Alert', 'Fine Notification', 'Reservation Ready', 'Other') NOT NULL,
    message TEXT NOT NULL,
    sent_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_status BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    INDEX idx_member (member_id),
    INDEX idx_type (notification_type)
);

INSERT INTO authors (first_name, last_name, birth_date, nationality) VALUES
('George', 'Orwell', '1903-06-25', 'British'),
('J.K.', 'Rowling', '1965-07-31', 'British'),
('J.R.R.', 'Tolkien', '1892-01-03', 'British'),
('Stephen', 'King', '1947-09-21', 'American'),
('Agatha', 'Christie', '1890-01-15', 'British');

INSERT INTO categories (category_name, description) VALUES
('Fiction', 'Fictional narratives and stories'),
('Science Fiction', 'Science fiction and futuristic narratives'),
('Mystery', 'Detective and mystery novels'),
('Biography', 'Life stories and biographies'),
('Reference', 'Reference materials and encyclopedias'),
('Self-Help', 'Self-improvement and personal development');

INSERT INTO publishers (publisher_name, city, country, phone, email) VALUES
('Penguin Books', 'London', 'UK', '+44-20-7139-3000', 'info@penguin.co.uk'),
('Bloomsbury', 'London', 'UK', '+44-20-7907-1111', 'contact@bloomsbury.com'),
('Harper Collins', 'New York', 'USA', '+1-212-207-7000', 'info@harpercollins.com'),
('Simon & Schuster', 'New York', 'USA', '+1-212-698-7000', 'contact@simonandschuster.com'),
('Oxford University Press', 'Oxford', 'UK', '+44-1865-556767', 'info@oup.com');

INSERT INTO books (isbn, title, author_id, publisher_id, category_id, publication_year, edition, total_copies, available_copies, price, pages) VALUES
('9780451524935', '1984', 1, 1, 1, 1949, 1, 5, 5, 12.99, 328),
('9780439708180', 'Harry Potter and the Philosopher''s Stone', 2, 2, 1, 1997, 1, 8, 8, 14.99, 309),
('9780547928227', 'The Lord of the Rings: The Fellowship of the Ring', 3, 3, 1, 1954, 1, 4, 4, 16.99, 455),
('9781501156915', 'The Shining', 4, 4, 3, 1977, 1, 3, 3, 13.99, 447),
('9780062693662', 'Murder on the Orient Express', 5, 1, 3, 1934, 1, 6, 6, 11.99, 256);

INSERT INTO members (membership_number, first_name, last_name, email, phone, address, city, membership_type, membership_date, expiry_date, status) VALUES
('M001', 'Ali', 'Ahmed', 'ali.ahmed@email.com', '03001234567', '123 Main Street', 'Islamabad', 'Student', '2024-01-15', '2025-01-15', 'Active'),
('M002', 'Fatima', 'Khan', 'fatima.khan@email.com', '03105678901', '456 Oak Avenue', 'Islamabad', 'Faculty', '2023-06-20', '2025-06-20', 'Active'),
('M003', 'Hassan', 'Ali', 'hassan.ali@email.com', '03209876543', '789 Elm Street', 'Islamabad', 'Student', '2024-03-10', '2025-03-10', 'Active'),
('M004', 'Ayesha', 'Malik', 'ayesha.malik@email.com', '03315551234', '321 Pine Road', 'Islamabad', 'General', '2023-11-05', '2025-11-05', 'Active'),
('M005', 'Muhammad', 'Hassan', 'muhammad.hassan@email.com', '03425559876', '654 Maple Lane', 'Islamabad', 'Staff', '2023-08-30', '2025-08-30', 'Active');

INSERT INTO borrowing_records (member_id, book_id, borrow_date, due_date, return_date, status) VALUES
(1, 1, '2026-05-15', '2026-05-29', NULL, 'Active'),
(2, 2, '2026-05-10', '2026-05-24', '2026-05-23', 'Returned'),
(3, 3, '2026-05-20', '2026-06-03', NULL, 'Active'),
(4, 4, '2026-05-05', '2026-05-19', '2026-05-18', 'Returned'),
(1, 5, '2026-04-25', '2026-05-09', NULL, 'Overdue');

INSERT INTO staff (first_name, last_name, email, phone, position, department, hire_date, status) VALUES
('Ibrahim', 'Khan', 'ibrahim.khan@library.com', '03001111111', 'Librarian', 'Reference', '2020-05-15', 'Active'),
('Zainab', 'Ahmed', 'zainab.ahmed@library.com', '03002222222', 'Library Assistant', 'Circulation', '2021-08-20', 'Active'),
('Tariq', 'Hassan', 'tariq.hassan@library.com', '03003333333', 'Senior Librarian', 'Administration', '2018-01-10', 'Active');

CREATE VIEW active_borrowings AS
SELECT 
    br.borrow_id,
    m.membership_number,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    b.title AS book_title,
    br.borrow_date,
    br.due_date,
    DATEDIFF(br.due_date, CURDATE()) AS days_remaining,
    br.status
FROM borrowing_records br
JOIN members m ON br.member_id = m.member_id
JOIN books b ON br.book_id = b.book_id
WHERE br.status = 'Active'
ORDER BY br.due_date;

CREATE VIEW overdue_books AS
SELECT 
    br.borrow_id,
    m.membership_number,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    b.title AS book_title,
    br.due_date,
    DATEDIFF(CURDATE(), br.due_date) AS days_overdue,
    DATEDIFF(CURDATE(), br.due_date) * 2 AS estimated_fine
FROM borrowing_records br
JOIN members m ON br.member_id = m.member_id
JOIN books b ON br.book_id = b.book_id
WHERE br.status = 'Overdue' AND br.return_date IS NULL;

CREATE VIEW book_availability AS
SELECT 
    b.book_id,
    b.isbn,
    b.title,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    b.total_copies,
    b.available_copies,
    (b.total_copies - b.available_copies) AS copies_borrowed,
    ROUND((b.available_copies / b.total_copies) * 100, 2) AS availability_percentage
FROM books b
JOIN authors a ON b.author_id = a.author_id;

CREATE VIEW member_borrowing_history AS
SELECT 
    m.membership_number,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    COUNT(br.borrow_id) AS total_borrowings,
    SUM(CASE WHEN br.status = 'Returned' THEN 1 ELSE 0 END) AS returned_books,
    SUM(CASE WHEN br.status = 'Active' THEN 1 ELSE 0 END) AS currently_borrowed,
    MAX(br.borrow_date) AS last_borrow_date
FROM members m
LEFT JOIN borrowing_records br ON m.member_id = br.member_id
GROUP BY m.member_id;

CREATE INDEX idx_books_author_category ON books(author_id, category_id);
CREATE INDEX idx_borrowing_status_date ON borrowing_records(status, due_date);
CREATE INDEX idx_members_status_type ON members(status, membership_type);
CREATE INDEX idx_fines_member_status ON fines(member_id, status);
CREATE INDEX idx_reservations_member_book ON reservations(member_id, book_id);

DELIMITER //
CREATE PROCEDURE check_book_availability(IN p_book_id INT)
BEGIN
    SELECT 
        book_id,
        title,
        total_copies,
        available_copies,
        (total_copies - available_copies) AS copies_borrowed
    FROM books
    WHERE book_id = p_book_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE calculate_member_fines(IN p_member_id INT)
BEGIN
    SELECT 
        f.fine_id,
        f.fine_amount,
        f.fine_type,
        f.status,
        DATEDIFF(CURDATE(), f.issue_date) AS days_pending
    FROM fines f
    WHERE f.member_id = p_member_id AND f.status = 'Pending';
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE register_member(
    IN p_membership_number VARCHAR(20),
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_membership_type VARCHAR(20)
)
BEGIN
    INSERT INTO members (
        membership_number,
        first_name,
        last_name,
        email,
        phone,
        membership_type,
        membership_date,
        expiry_date,
        status
    ) VALUES (
        p_membership_number,
        p_first_name,
        p_last_name,
        p_email,
        p_phone,
        p_membership_type,
        CURDATE(),
        DATE_ADD(CURDATE(), INTERVAL 1 YEAR),
        'Active'
    );
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER update_available_copies_on_borrow
AFTER INSERT ON borrowing_records
FOR EACH ROW
BEGIN
    UPDATE books
    SET available_copies = available_copies - 1
    WHERE book_id = NEW.book_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER update_available_copies_on_return
AFTER UPDATE ON borrowing_records
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
        UPDATE books
        SET available_copies = available_copies + 1
        WHERE book_id = NEW.book_id;
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER check_overdue_status
BEFORE UPDATE ON borrowing_records
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NULL AND CURDATE() > NEW.due_date THEN
        SET NEW.status = 'Overdue';
    END IF;
END //
DELIMITER ;
