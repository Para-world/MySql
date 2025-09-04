# Lecture 14: Keys in MySQL

## Primary Keys
```sql
-- Single column primary key
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE
);

-- Composite primary key
CREATE TABLE order_items (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

-- Adding primary key to existing table
ALTER TABLE categories 
ADD PRIMARY KEY (category_id);
```

## Foreign Keys
```sql
-- Create with foreign key constraint
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Named foreign key constraint
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    product_name VARCHAR(255) NOT NULL,
    CONSTRAINT fk_product_category 
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Add foreign key to existing table
ALTER TABLE orders 
ADD CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;
```

## Unique Keys
```sql
-- Single column unique constraint
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) UNIQUE
);

-- Composite unique constraint
CREATE TABLE user_profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    platform VARCHAR(50),
    profile_name VARCHAR(100),
    UNIQUE KEY uk_user_platform (user_id, platform)
);

-- Add unique constraint
ALTER TABLE products 
ADD CONSTRAINT uk_product_sku UNIQUE (sku);
```

## Key Management
```sql
-- View table constraints
SHOW CREATE TABLE orders;

-- List all indexes (including keys)
SHOW INDEX FROM products;

-- Drop constraints
ALTER TABLE orders DROP FOREIGN KEY fk_orders_customer;
ALTER TABLE products DROP INDEX uk_product_sku;

-- Drop primary key (rarely needed)
ALTER TABLE temp_table DROP PRIMARY KEY;
```

## Referential Actions
```sql
-- CASCADE: Automatically update/delete related records
CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE,  -- Delete items when order is deleted
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON UPDATE CASCADE   -- Update product_id if changed in products table
);

-- RESTRICT: Prevent deletion/update if referenced
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE RESTRICT  -- Cannot delete category if products exist
);

-- SET NULL: Set foreign key to NULL
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    manager_id INT,
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
        ON DELETE SET NULL  -- Set manager_id to NULL if manager is deleted
);

-- SET DEFAULT: Set to default value (limited support)
-- NO ACTION: Same as RESTRICT (default behavior)
```

## Professional Key Design Patterns
```sql
-- E-commerce schema with proper keys
CREATE TABLE customers (
    customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    parent_category_id SMALLINT UNSIGNED,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id)
        ON DELETE SET NULL
);

CREATE TABLE products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    category_id SMALLINT UNSIGNED,
    supplier_id INT UNSIGNED,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT UNSIGNED DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
        
    INDEX idx_category_active (category_id, is_active),
    INDEX idx_sku_active (sku, is_active)
);

CREATE TABLE orders (
    order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    order_status ENUM('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
    total_amount DECIMAL(12,2) NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
        
    INDEX idx_customer_date (customer_id, order_date),
    INDEX idx_status_date (order_status, order_date)
);

CREATE TABLE order_items (
    order_id BIGINT UNSIGNED,
    product_id INT UNSIGNED,
    quantity SMALLINT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(12,2) AS (quantity * unit_price) STORED,
    
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);
```

## Surrogate vs Natural Keys
```sql
-- Surrogate key (recommended for most cases)
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,  -- Surrogate key
    email VARCHAR(255) NOT NULL UNIQUE,          -- Natural key as unique constraint
    customer_name VARCHAR(255) NOT NULL
);

-- Natural key (use when truly immutable and unique)
CREATE TABLE countries (
    country_code CHAR(2) PRIMARY KEY,  -- ISO country code (natural key)
    country_name VARCHAR(100) NOT NULL
);

-- Composite natural key
CREATE TABLE currency_rates (
    from_currency CHAR(3),
    to_currency CHAR(3),
    rate_date DATE,
    exchange_rate DECIMAL(15,6),
    PRIMARY KEY (from_currency, to_currency, rate_date)
);
```

## Key Performance Considerations
```sql
-- Primary key clustering (InnoDB default)
-- Data is physically ordered by primary key
-- Choose primary keys that support common query patterns

-- Good: Sequential primary key
CREATE TABLE logs (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,  -- Sequential, good for inserts
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    log_message TEXT
);

-- Consider: UUID primary keys (pros/cons)
CREATE TABLE distributed_entities (
    entity_id CHAR(36) PRIMARY KEY,  -- UUID: good for distributed systems
    entity_data JSON                 -- Bad: random order, page splits
);

-- Better UUID approach: Use separate auto-increment PK
CREATE TABLE distributed_entities (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,  -- Clustered index
    entity_uuid CHAR(36) NOT NULL UNIQUE,  -- Business identifier
    entity_data JSON,
    INDEX idx_uuid (entity_uuid)
);
```

## Advanced Key Features
```sql
-- Functional dependencies (MySQL 8.0+)
-- Allow non-aggregate columns in GROUP BY when functionally dependent
CREATE TABLE sales_data (
    sale_id INT PRIMARY KEY,
    product_id INT,
    sale_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- This query is valid because product_name is functionally dependent on product_id
SELECT 
    p.product_id,
    p.product_name,  -- OK: functionally dependent on product_id
    SUM(s.amount)
FROM products p
JOIN sales_data s ON p.product_id = s.product_id
GROUP BY p.product_id;  -- Only need to group by PK

-- Invisible indexes (MySQL 8.0+)
CREATE TABLE test_performance (
    id INT PRIMARY KEY,
    indexed_col VARCHAR(100),
    INDEX idx_test (indexed_col) INVISIBLE  -- Index exists but not used by optimizer
);

-- Make index visible
ALTER TABLE test_performance ALTER INDEX idx_test VISIBLE;
```

## Key Validation and Troubleshooting
```sql
-- Check foreign key constraints
SELECT 
    CONSTRAINT_NAME,
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME,
    DELETE_RULE,
    UPDATE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS rc
JOIN information_schema.KEY_COLUMN_USAGE kcu
    ON rc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE rc.CONSTRAINT_SCHEMA = 'your_database_name';

-- Find orphaned records
SELECT o.* FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Disable/Enable foreign key checks (use carefully)
SET FOREIGN_KEY_CHECKS = 0;
-- Perform operations that might violate FK constraints
SET FOREIGN_KEY_CHECKS = 1;
```

---
**Next**: Constraints