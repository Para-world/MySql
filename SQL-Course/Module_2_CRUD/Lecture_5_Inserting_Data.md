# Lecture 5: Inserting Data

## Basic INSERT
```sql
-- Single record
INSERT INTO users (username, email) 
VALUES ('john_doe', 'john@example.com');

-- Multiple records (efficient)
INSERT INTO users (username, email) VALUES
    ('alice_smith', 'alice@example.com'),
    ('bob_johnson', 'bob@example.com'),
    ('carol_white', 'carol@example.com');
```

## INSERT Variations
```sql
-- All columns (avoid in production)
INSERT INTO users VALUES (NULL, 'admin', 'admin@company.com', NOW());

-- With explicit defaults
INSERT INTO users (username, email, created_at) 
VALUES ('guest', 'guest@temp.com', DEFAULT);

-- Conditional insert
INSERT IGNORE INTO users (username, email)
VALUES ('john_doe', 'john@example.com');  -- Ignores duplicates
```

## Professional Patterns
```sql
-- Bulk insert with error handling
INSERT INTO products (name, price, stock) VALUES
    ('Laptop Pro', 1299.99, 50),
    ('Wireless Mouse', 29.99, 200),
    ('USB-C Hub', 79.99, 75)
ON DUPLICATE KEY UPDATE 
    stock = stock + VALUES(stock);

-- Insert from SELECT
INSERT INTO archived_orders 
SELECT * FROM orders 
WHERE order_date < '2023-01-01';
```

## Data Validation
```sql
-- Using stored procedures for complex validation
DELIMITER //
CREATE PROCEDURE InsertUser(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Validation logic here
    IF LENGTH(p_username) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username too short';
    END IF;
    
    INSERT INTO users (username, email) VALUES (p_username, p_email);
    
    COMMIT;
END//
DELIMITER ;
```

## Performance Tips
```sql
-- Disable autocommit for bulk operations
SET autocommit = 0;
START TRANSACTION;

INSERT INTO large_table VALUES (...);
-- ... many inserts ...

COMMIT;
SET autocommit = 1;

-- Use LOAD DATA for CSV imports
LOAD DATA INFILE '/path/to/data.csv' 
INTO TABLE products 
FIELDS TERMINATED BY ',' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
```

## Real-world Example
```sql
-- E-commerce order insertion
INSERT INTO orders (customer_id, total_amount, payment_method, shipping_address) 
VALUES (
    @customer_id,
    @calculated_total,
    'credit_card',
    CONCAT(@street, ', ', @city, ', ', @state, ' ', @zip)
);

-- Get the new order ID
SET @new_order_id = LAST_INSERT_ID();

-- Insert order items
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (@new_order_id, 101, 2, 29.99),
    (@new_order_id, 205, 1, 79.99);
```

---
**Next**: Reading Data