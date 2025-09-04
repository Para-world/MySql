# Lecture 4: Tables in MySQL

## Table Creation
```sql
-- Basic table structure
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Data Types (Professional Focus)
```sql
-- Optimized data types
CREATE TABLE products (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,        -- Exact precision
    stock_quantity SMALLINT UNSIGNED,     -- Space efficient
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

## Table Management
```sql
-- Show tables
SHOW TABLES;

-- Table structure
DESCRIBE products;
-- or
SHOW COLUMNS FROM products;

-- Creation statement
SHOW CREATE TABLE products;
```

## Table Modification
```sql
-- Add column
ALTER TABLE products 
ADD COLUMN category_id INT AFTER name;

-- Modify column
ALTER TABLE products 
MODIFY COLUMN name VARCHAR(300);

-- Drop column
ALTER TABLE products 
DROP COLUMN old_column;

-- Rename table
RENAME TABLE old_name TO new_name;
```

## Storage Engines
```sql
-- InnoDB (default, recommended)
CREATE TABLE orders (
    id INT PRIMARY KEY
) ENGINE=InnoDB;

-- Check engine
SHOW TABLE STATUS LIKE 'orders';
```

## Professional Example
```sql
CREATE TABLE customer_orders (
    order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    order_total DECIMAL(12,2) NOT NULL,
    order_status ENUM('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
    shipping_address TEXT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_customer_id (customer_id),
    INDEX idx_order_date (order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

## Table Cleanup
```sql
-- Remove all data (keep structure)
TRUNCATE TABLE temp_table;

-- Delete table entirely
DROP TABLE IF EXISTS old_table;
```

---
**Next**: Module 2 - CRUD Operations