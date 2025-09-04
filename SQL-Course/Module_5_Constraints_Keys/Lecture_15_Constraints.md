# Lecture 15: Constraints

## NOT NULL Constraints
```sql
-- Define at table creation
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),  -- Optional field
    registration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Add NOT NULL to existing column
ALTER TABLE products 
MODIFY COLUMN product_name VARCHAR(255) NOT NULL;

-- Remove NOT NULL constraint
ALTER TABLE customers 
MODIFY COLUMN phone VARCHAR(20) NULL;
```

## CHECK Constraints (MySQL 8.0.16+)
```sql
-- Basic CHECK constraints
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0,
    
    CONSTRAINT chk_positive_price CHECK (price > 0),
    CONSTRAINT chk_non_negative_stock CHECK (stock_quantity >= 0),
    CONSTRAINT chk_valid_discount CHECK (discount_percentage >= 0 AND discount_percentage <= 100)
);

-- Complex CHECK constraints
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    hire_date DATE NOT NULL,
    birth_date DATE NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    department ENUM('HR','IT','Sales','Finance','Marketing') NOT NULL,
    
    CONSTRAINT chk_adult_employee CHECK (birth_date <= DATE_SUB(hire_date, INTERVAL 18 YEAR)),
    CONSTRAINT chk_realistic_salary CHECK (salary >= 30000 AND salary <= 500000),
    CONSTRAINT chk_valid_email CHECK (email REGEXP '^[A-Za-z0-9._%-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}$')
);

-- Add CHECK constraint to existing table
ALTER TABLE orders 
ADD CONSTRAINT chk_positive_amount CHECK (total_amount > 0);

-- Drop CHECK constraint
ALTER TABLE products DROP CONSTRAINT chk_positive_price;
```

## UNIQUE Constraints
```sql
-- Single column unique
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE
);

-- Multi-column unique constraint
CREATE TABLE user_sessions (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    device_type VARCHAR(50) NOT NULL,
    session_start TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_user_device (user_id, device_type),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Case-insensitive unique constraint
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    
    UNIQUE KEY uk_category_name (category_name),
    CHECK (category_name = TRIM(category_name))  -- Prevent leading/trailing spaces
);
```

## DEFAULT Constraints
```sql
-- Various DEFAULT values
CREATE TABLE orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_status ENUM('pending','confirmed','processing','shipped','delivered','cancelled') 
        DEFAULT 'pending',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    shipping_date TIMESTAMP NULL DEFAULT NULL,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(12,2) DEFAULT 0.00,
    is_gift BOOLEAN DEFAULT FALSE,
    priority TINYINT DEFAULT 1,  -- 1=normal, 2=high, 3=urgent
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Expression-based defaults (MySQL 8.0+)
CREATE TABLE audit_log (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    action_type ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    record_id BIGINT NOT NULL,
    old_values JSON,
    new_values JSON,
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_id INT DEFAULT (CONNECTION_ID()),  -- Expression default
    session_info JSON DEFAULT (JSON_OBJECT('user', USER(), 'host', @@hostname))
);

-- Modify default values
ALTER TABLE products ALTER COLUMN is_active SET DEFAULT TRUE;
ALTER TABLE products ALTER COLUMN stock_quantity DROP DEFAULT;
```

## Auto Increment Constraints
```sql
-- Basic auto increment
CREATE TABLE sequences (
    seq_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sequence_name VARCHAR(100) NOT NULL UNIQUE
);

-- Custom starting value
CREATE TABLE custom_sequence (
    id INT AUTO_INCREMENT PRIMARY KEY,
    data VARCHAR(255)
) AUTO_INCREMENT = 1000;

-- Reset auto increment
ALTER TABLE sequences AUTO_INCREMENT = 1;

-- Get current auto increment value
SHOW TABLE STATUS LIKE 'sequences';

-- Multi-column auto increment (rare use case)
CREATE TABLE compound_key_table (
    group_id INT NOT NULL,
    item_sequence INT AUTO_INCREMENT,
    item_data VARCHAR(255),
    
    PRIMARY KEY (group_id, item_sequence),
    KEY (item_sequence)
);
```

## Professional Constraint Patterns
```sql
-- E-commerce order validation
CREATE TABLE orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_status ENUM('draft','pending','confirmed','processing','shipped','delivered','cancelled','refunded') 
        DEFAULT 'draft',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    required_date DATE,
    shipped_date TIMESTAMP NULL,
    delivery_date TIMESTAMP NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    shipping_cost DECIMAL(8,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    payment_method ENUM('credit_card','debit_card','paypal','bank_transfer','cash_on_delivery'),
    
    -- Business rule constraints
    CONSTRAINT chk_positive_total CHECK (total_amount > 0),
    CONSTRAINT chk_non_negative_tax CHECK (tax_amount >= 0),
    CONSTRAINT chk_non_negative_shipping CHECK (shipping_cost >= 0),
    CONSTRAINT chk_non_negative_discount CHECK (discount_amount >= 0),
    CONSTRAINT chk_discount_not_exceed_total CHECK (discount_amount <= total_amount),
    CONSTRAINT chk_required_date_future CHECK (required_date >= DATE(order_date)),
    CONSTRAINT chk_shipped_after_confirmed CHECK (
        shipped_date IS NULL OR 
        (order_status IN ('shipped','delivered') AND shipped_date >= order_date)
    ),
    CONSTRAINT chk_delivered_after_shipped CHECK (
        delivery_date IS NULL OR 
        (shipped_date IS NOT NULL AND delivery_date >= shipped_date)
    ),
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    
    INDEX idx_customer_date (customer_id, order_date),
    INDEX idx_status_date (order_status, order_date)
);

-- Product inventory constraints
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(255) NOT NULL,
    category_id SMALLINT,
    brand_id SMALLINT,
    cost_price DECIMAL(10,2) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    min_stock_level INT NOT NULL DEFAULT 0,
    max_stock_level INT NOT NULL DEFAULT 1000,
    weight_kg DECIMAL(8,3),
    dimensions_cm VARCHAR(50),  -- "L x W x H"
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Business constraints
    CONSTRAINT chk_positive_cost CHECK (cost_price > 0),
    CONSTRAINT chk_positive_selling_price CHECK (selling_price > 0),
    CONSTRAINT chk_profitable_pricing CHECK (selling_price >= cost_price),
    CONSTRAINT chk_non_negative_stock CHECK (stock_quantity >= 0),
    CONSTRAINT chk_valid_stock_levels CHECK (min_stock_level <= max_stock_level),
    CONSTRAINT chk_stock_within_limits CHECK (
        stock_quantity <= max_stock_level AND 
        (stock_quantity >= min_stock_level OR stock_quantity = 0)
    ),
    CONSTRAINT chk_positive_weight CHECK (weight_kg IS NULL OR weight_kg > 0),
    CONSTRAINT chk_valid_sku_format CHECK (sku REGEXP '^[A-Z0-9\\-]{6,20}$'),
    
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE SET NULL,
    
    INDEX idx_sku_active (sku, is_active),
    INDEX idx_category_active (category_id, is_active),
    INDEX idx_stock_levels (stock_quantity, min_stock_level)
);
```

## Constraint Validation and Monitoring
```sql
-- Check constraint violations during bulk operations
-- Temporarily disable constraints (use with extreme caution)
SET FOREIGN_KEY_CHECKS = 0;
SET sql_mode = '';  -- Disable strict mode temporarily

-- Bulk insert/update operations here

-- Re-enable constraints and validate
SET FOREIGN_KEY_CHECKS = 1;
SET sql_mode = 'STRICT_TRANS_TABLES,NO_ZERO_DATE,NO_ZERO_IN_DATE,ERROR_FOR_DIVISION_BY_ZERO';

-- Find constraint violations
SELECT * FROM products WHERE selling_price < cost_price;  -- Pricing constraint
SELECT * FROM orders WHERE total_amount <= 0;  -- Amount constraint

-- Constraint information queries
SELECT 
    CONSTRAINT_NAME,
    TABLE_NAME,
    CONSTRAINT_TYPE,
    CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
LEFT JOIN information_schema.CHECK_CONSTRAINTS cc
    ON tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'your_database_name'
    AND tc.TABLE_NAME = 'products';
```

## Performance Impact of Constraints
```sql
-- Constraints add validation overhead on INSERT/UPDATE
-- Design efficient constraints

-- Good: Simple range check
CONSTRAINT chk_valid_age CHECK (age >= 0 AND age <= 150)

-- Avoid: Complex subqueries in CHECK constraints
-- CONSTRAINT chk_valid_customer CHECK (
--     customer_id IN (SELECT customer_id FROM active_customers)
-- )

-- Use triggers for complex business rules instead
DELIMITER $$
CREATE TRIGGER tr_validate_order_total
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    DECLARE calculated_total DECIMAL(12,2);
    
    SELECT SUM(quantity * unit_price) INTO calculated_total
    FROM order_items 
    WHERE order_id = NEW.order_id;
    
    IF NEW.total_amount != COALESCE(calculated_total, 0) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Order total does not match item totals';
    END IF;
END$$
DELIMITER ;
```

## Best Practices
- Use meaningful constraint names for easier maintenance
- Implement constraints at the database level for data integrity
- Document business rules behind each constraint
- Test constraint violations in development
- Consider performance impact of complex constraints
- Use appropriate data types to naturally enforce constraints
- Regularly review constraint effectiveness

---
**Next**: Module 6 - Database Management