-- ================================================================
-- HOTEL MANAGEMENT SYSTEM DATABASE SCHEMA
-- ================================================================
-- Author: Hotel Management System
-- Database: MySQL
-- Description: Complete hotel management system with rooms, guests, 
--              reservations, staff, billing, and services
-- ================================================================

-- Create database
CREATE DATABASE IF NOT EXISTS hotel_management_system;
USE hotel_management_system;

-- ================================================================
-- HOTEL INFORMATION
-- ================================================================

CREATE TABLE hotels (
    hotel_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_name VARCHAR(100) NOT NULL,
    address TEXT NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    star_rating TINYINT CHECK (star_rating BETWEEN 1 AND 5),
    total_rooms INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ================================================================
-- ROOM MANAGEMENT
-- ================================================================

CREATE TABLE room_types (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    base_price DECIMAL(10,2) NOT NULL,
    max_occupancy INT NOT NULL,
    amenities TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    type_id INT NOT NULL,
    floor_number INT,
    status ENUM('available', 'occupied', 'maintenance', 'out_of_order') DEFAULT 'available',
    price_per_night DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    FOREIGN KEY (type_id) REFERENCES room_types(type_id),
    UNIQUE KEY unique_room (hotel_id, room_number)
);

-- ================================================================
-- GUEST MANAGEMENT
-- ================================================================

CREATE TABLE guests (
    guest_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    date_of_birth DATE,
    nationality VARCHAR(50),
    id_type ENUM('passport', 'driver_license', 'national_id') NOT NULL,
    id_number VARCHAR(50) NOT NULL,
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_guest_email (email),
    INDEX idx_guest_phone (phone)
);

-- ================================================================
-- STAFF MANAGEMENT
-- ================================================================

CREATE TABLE departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    dept_id INT,
    position VARCHAR(50),
    salary DECIMAL(10,2),
    hire_date DATE NOT NULL,
    status ENUM('active', 'inactive', 'terminated') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- ================================================================
-- RESERVATION SYSTEM
-- ================================================================

CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    guest_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    adults INT NOT NULL DEFAULT 1,
    children INT DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL,
    paid_amount DECIMAL(10,2) DEFAULT 0,
    status ENUM('confirmed', 'checked_in', 'checked_out', 'cancelled', 'no_show') DEFAULT 'confirmed',
    special_requests TEXT,
    created_by INT, -- staff member who created reservation
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id),
    FOREIGN KEY (created_by) REFERENCES staff(staff_id),
    INDEX idx_check_in (check_in_date),
    INDEX idx_check_out (check_out_date),
    INDEX idx_status (status)
);

-- ================================================================
-- ADDITIONAL SERVICES
-- ================================================================

CREATE TABLE services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category ENUM('food', 'laundry', 'spa', 'transport', 'entertainment', 'other') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE guest_services (
    service_record_id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    service_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id)
);

-- ================================================================
-- BILLING SYSTEM
-- ================================================================

CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    total_room_charges DECIMAL(10,2) NOT NULL,
    total_service_charges DECIMAL(10,2) DEFAULT 0,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    grand_total DECIMAL(10,2) NOT NULL,
    invoice_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    due_date DATE,
    status ENUM('pending', 'paid', 'partially_paid', 'overdue') DEFAULT 'pending',
    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id) ON DELETE CASCADE,
    INDEX idx_invoice_number (invoice_number),
    INDEX idx_invoice_date (invoice_date)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_method ENUM('cash', 'credit_card', 'debit_card', 'bank_transfer', 'check') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    transaction_id VARCHAR(100),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_by INT, -- staff member
    notes TEXT,
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE,
    FOREIGN KEY (processed_by) REFERENCES staff(staff_id)
);

-- ================================================================
-- HOUSEKEEPING
-- ================================================================

CREATE TABLE housekeeping_tasks (
    task_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    task_type ENUM('cleaning', 'maintenance', 'inspection', 'setup') NOT NULL,
    assigned_to INT, -- staff member
    priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
    status ENUM('pending', 'in_progress', 'completed', 'cancelled') DEFAULT 'pending',
    description TEXT,
    scheduled_date DATE,
    completed_date TIMESTAMP NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_to) REFERENCES staff(staff_id)
);

-- ================================================================
-- SAMPLE DATA INSERTION
-- ================================================================

-- Insert sample hotel
INSERT INTO hotels (hotel_name, address, phone, email, star_rating, total_rooms) VALUES
('Grand Paradise Hotel', '123 Ocean View Drive, Miami, FL 33101', '+1-555-0123', 'info@grandparadise.com', 5, 200);

-- Insert room types
INSERT INTO room_types (type_name, description, base_price, max_occupancy, amenities) VALUES
('Standard Single', 'Comfortable single occupancy room with basic amenities', 89.99, 1, 'WiFi, TV, AC, Mini-fridge'),
('Standard Double', 'Spacious double occupancy room with two beds', 129.99, 2, 'WiFi, TV, AC, Mini-fridge, Coffee maker'),
('Deluxe Suite', 'Luxury suite with separate living area', 249.99, 4, 'WiFi, TV, AC, Mini-fridge, Coffee maker, Balcony, Room service'),
('Executive Suite', 'Premium executive suite with ocean view', 399.99, 6, 'WiFi, TV, AC, Mini-fridge, Coffee maker, Balcony, Room service, Jacuzzi'),
('Presidential Suite', 'Ultra-luxury presidential suite', 799.99, 8, 'All amenities plus private chef, concierge service');

-- Insert sample rooms
INSERT INTO rooms (hotel_id, room_number, type_id, floor_number, price_per_night) VALUES
(1, '101', 1, 1, 89.99),
(1, '102', 1, 1, 89.99),
(1, '103', 2, 1, 129.99),
(1, '201', 2, 2, 129.99),
(1, '202', 3, 2, 249.99),
(1, '301', 3, 3, 249.99),
(1, '401', 4, 4, 399.99),
(1, '501', 5, 5, 799.99);

-- Insert departments
INSERT INTO departments (dept_name, description) VALUES
('Front Desk', 'Customer service and check-in/check-out'),
('Housekeeping', 'Room cleaning and maintenance'),
('Food & Beverage', 'Restaurant and room service'),
('Maintenance', 'Building and equipment maintenance'),
('Management', 'Administrative and supervisory roles'),
('Security', 'Hotel security and safety');

-- Insert sample staff
INSERT INTO staff (hotel_id, first_name, last_name, email, phone, dept_id, position, salary, hire_date) VALUES
(1, 'John', 'Smith', 'j.smith@grandparadise.com', '+1-555-0201', 1, 'Front Desk Manager', 45000.00, '2023-01-15'),
(1, 'Sarah', 'Johnson', 's.johnson@grandparadise.com', '+1-555-0202', 1, 'Receptionist', 32000.00, '2023-02-01'),
(1, 'Maria', 'Garcia', 'm.garcia@grandparadise.com', '+1-555-0203', 2, 'Housekeeping Supervisor', 38000.00, '2023-01-20'),
(1, 'David', 'Wilson', 'd.wilson@grandparadise.com', '+1-555-0204', 4, 'Maintenance Technician', 42000.00, '2023-03-01'),
(1, 'Lisa', 'Brown', 'l.brown@grandparadise.com', '+1-555-0205', 5, 'General Manager', 75000.00, '2023-01-01');

-- Insert sample services
INSERT INTO services (service_name, description, price, category) VALUES
('Room Service Breakfast', 'Continental breakfast delivered to room', 25.00, 'food'),
('Laundry Service', 'Same-day laundry and pressing', 15.00, 'laundry'),
('Airport Shuttle', 'Round trip airport transportation', 35.00, 'transport'),
('Spa Massage', '60-minute relaxation massage', 120.00, 'spa'),
('Late Check-out', 'Check-out after standard time', 50.00, 'other');

-- Insert sample guest
INSERT INTO guests (first_name, last_name, email, phone, date_of_birth, nationality, id_type, id_number, address) VALUES
('Robert', 'Anderson', 'r.anderson@email.com', '+1-555-9001', '1985-07-15', 'American', 'passport', 'US123456789', '456 Main Street, New York, NY 10001'),
('Emma', 'Thompson', 'e.thompson@email.com', '+1-555-9002', '1990-03-22', 'Canadian', 'passport', 'CA987654321', '789 Maple Avenue, Toronto, ON M5V 3A1');

-- Insert sample reservation
INSERT INTO reservations (hotel_id, guest_id, room_id, check_in_date, check_out_date, adults, children, total_amount, status, created_by) VALUES
(1, 1, 3, '2024-02-15', '2024-02-18', 2, 0, 389.97, 'confirmed', 1);

-- ================================================================
-- USEFUL VIEWS FOR REPORTING
-- ================================================================

-- Room occupancy view
CREATE VIEW room_occupancy_view AS
SELECT 
    r.room_number,
    rt.type_name,
    r.status,
    CASE 
        WHEN res.reservation_id IS NOT NULL THEN CONCAT(g.first_name, ' ', g.last_name)
        ELSE NULL
    END as current_guest,
    res.check_in_date,
    res.check_out_date
FROM rooms r
LEFT JOIN room_types rt ON r.type_id = rt.type_id
LEFT JOIN reservations res ON r.room_id = res.room_id 
    AND res.status = 'checked_in' 
    AND CURDATE() BETWEEN res.check_in_date AND res.check_out_date
LEFT JOIN guests g ON res.guest_id = g.guest_id;

-- Revenue summary view
CREATE VIEW revenue_summary_view AS
SELECT 
    DATE(r.created_at) as booking_date,
    COUNT(r.reservation_id) as total_bookings,
    SUM(r.total_amount) as total_revenue,
    AVG(r.total_amount) as average_booking_value
FROM reservations r
WHERE r.status != 'cancelled'
GROUP BY DATE(r.created_at)
ORDER BY booking_date DESC;

-- Guest stay history view
CREATE VIEW guest_history_view AS
SELECT 
    CONCAT(g.first_name, ' ', g.last_name) as guest_name,
    g.email,
    g.phone,
    COUNT(r.reservation_id) as total_stays,
    SUM(r.total_amount) as total_spent,
    MAX(r.check_out_date) as last_stay,
    AVG(DATEDIFF(r.check_out_date, r.check_in_date)) as avg_stay_duration
FROM guests g
LEFT JOIN reservations r ON g.guest_id = r.guest_id
WHERE r.status IN ('checked_out', 'checked_in')
GROUP BY g.guest_id, g.first_name, g.last_name, g.email, g.phone;

-- ================================================================
-- STORED PROCEDURES
-- ================================================================

DELIMITER //

-- Procedure to check room availability
CREATE PROCEDURE CheckRoomAvailability(
    IN p_hotel_id INT,
    IN p_check_in DATE,
    IN p_check_out DATE,
    IN p_room_type INT
)
BEGIN
    SELECT 
        r.room_id,
        r.room_number,
        rt.type_name,
        r.price_per_night
    FROM rooms r
    JOIN room_types rt ON r.type_id = rt.type_id
    WHERE r.hotel_id = p_hotel_id
        AND r.type_id = IFNULL(p_room_type, r.type_id)
        AND r.status = 'available'
        AND r.room_id NOT IN (
            SELECT room_id 
            FROM reservations 
            WHERE status IN ('confirmed', 'checked_in')
                AND NOT (check_out_date <= p_check_in OR check_in_date >= p_check_out)
        );
END //

-- Procedure to calculate total bill
CREATE PROCEDURE CalculateTotalBill(
    IN p_reservation_id INT,
    OUT p_total_amount DECIMAL(10,2)
)
BEGIN
    DECLARE room_charges DECIMAL(10,2) DEFAULT 0;
    DECLARE service_charges DECIMAL(10,2) DEFAULT 0;
    
    -- Calculate room charges
    SELECT 
        DATEDIFF(check_out_date, check_in_date) * rm.price_per_night
    INTO room_charges
    FROM reservations res
    JOIN rooms rm ON res.room_id = rm.room_id
    WHERE res.reservation_id = p_reservation_id;
    
    -- Calculate service charges
    SELECT IFNULL(SUM(total_price), 0)
    INTO service_charges
    FROM guest_services
    WHERE reservation_id = p_reservation_id;
    
    SET p_total_amount = room_charges + service_charges;
END //

DELIMITER ;

-- ================================================================
-- TRIGGERS
-- ================================================================

DELIMITER //

-- Update room status when reservation is made
CREATE TRIGGER update_room_status_on_checkin
    AFTER UPDATE ON reservations
    FOR EACH ROW
BEGIN
    IF NEW.status = 'checked_in' AND OLD.status != 'checked_in' THEN
        UPDATE rooms SET status = 'occupied' WHERE room_id = NEW.room_id;
    ELSEIF NEW.status = 'checked_out' AND OLD.status != 'checked_out' THEN
        UPDATE rooms SET status = 'available' WHERE room_id = NEW.room_id;
    END IF;
END //

-- Auto-generate invoice number
CREATE TRIGGER generate_invoice_number
    BEFORE INSERT ON invoices
    FOR EACH ROW
BEGIN
    DECLARE next_number INT;
    SELECT IFNULL(MAX(CAST(SUBSTRING(invoice_number, 4) AS UNSIGNED)), 0) + 1
    INTO next_number
    FROM invoices
    WHERE invoice_number LIKE 'INV%';
    
    SET NEW.invoice_number = CONCAT('INV', LPAD(next_number, 6, '0'));
END //

DELIMITER ;

-- ================================================================
-- INDEXES FOR PERFORMANCE
-- ================================================================

CREATE INDEX idx_reservations_dates ON reservations(check_in_date, check_out_date);
CREATE INDEX idx_rooms_hotel_status ON rooms(hotel_id, status);
CREATE INDEX idx_guests_email ON guests(email);
CREATE INDEX idx_staff_hotel ON staff(hotel_id);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);

-- ================================================================
-- SAMPLE QUERIES FOR TESTING
-- ================================================================

/*
-- Check room availability for specific dates
CALL CheckRoomAvailability(1, '2024-03-01', '2024-03-05', NULL);

-- View current room occupancy
SELECT * FROM room_occupancy_view;

-- Get revenue summary
SELECT * FROM revenue_summary_view LIMIT 10;

-- Find guest history
SELECT * FROM guest_history_view;

-- Get all reservations for a specific date range
SELECT 
    res.reservation_id,
    CONCAT(g.first_name, ' ', g.last_name) as guest_name,
    r.room_number,
    rt.type_name,
    res.check_in_date,
    res.check_out_date,
    res.status,
    res.total_amount
FROM reservations res
JOIN guests g ON res.guest_id = g.guest_id
JOIN rooms r ON res.room_id = r.room_id
JOIN room_types rt ON r.type_id = rt.type_id
WHERE res.check_in_date BETWEEN '2024-02-01' AND '2024-02-28'
ORDER BY res.check_in_date;

-- Get monthly revenue report
SELECT 
    YEAR(created_at) as year,
    MONTH(created_at) as month,
    COUNT(*) as total_reservations,
    SUM(total_amount) as total_revenue
FROM reservations
WHERE status != 'cancelled'
GROUP BY YEAR(created_at), MONTH(created_at)
ORDER BY year DESC, month DESC;
*/

-- ================================================================
-- END OF HOTEL MANAGEMENT SYSTEM DATABASE
-- ================================================================

SHOW TABLES;