# Lecture 7: Updating & Deleting Data

## Basic UPDATE
```sql
-- Single record update
UPDATE products 
SET price = 89.99 
WHERE id = 5;

-- Multiple columns
UPDATE products 
SET price = price * 1.1, 
    updated_at = NOW() 
WHERE category = 'Electronics';
```

## Safe UPDATE Practices
```sql
-- Always use WHERE clause (avoid accidental mass updates)
-- Enable safe mode
SET SQL_SAFE_UPDATES = 1;

-- Conditional updates
UPDATE orders 
SET status = 'shipped',
    shipped_at = NOW()
WHERE status = 'processing' 
    AND payment_status = 'completed';

-- Update with calculations
UPDATE products 
SET stock = stock - 5 
WHERE id = 10 AND stock >= 5;  -- Prevent negative stock
```

## Advanced UPDATE Patterns
```sql
-- Update with JOIN
UPDATE orders o
JOIN customers c ON o.customer_id = c.customer_id
SET o.discount_applied = 10
WHERE c.membership_level = 'premium';

-- Update with subquery
UPDATE products 
SET category = 'Bestseller'
WHERE id IN (
    SELECT product_id 
    FROM order_items 
    GROUP BY product_id 
    HAVING SUM(quantity) > 100
);

-- CASE-based updates
UPDATE employees 
SET salary = CASE 
    WHEN performance_rating >= 4.5 THEN salary * 1.15
    WHEN performance_rating >= 3.5 THEN salary * 1.08
    WHEN performance_rating >= 2.5 THEN salary * 1.03
    ELSE salary
END
WHERE review_date >= '2024-01-01';
```

## Basic DELETE
```sql
-- Delete specific records
DELETE FROM products 
WHERE stock = 0 AND discontinued = TRUE;

-- Delete with conditions
DELETE FROM temp_sessions 
WHERE created_at < DATE_SUB(NOW(), INTERVAL 24 HOUR);
```

## Safe DELETE Practices
```sql
-- Use SELECT first to verify
SELECT * FROM products 
WHERE discontinued = TRUE AND stock = 0;

-- Then DELETE
DELETE FROM products 
WHERE discontinued = TRUE AND stock = 0;

-- Limit DELETE operations
DELETE FROM error_logs 
ORDER BY created_at ASC 
LIMIT 1000;
```

## Advanced DELETE Operations
```sql
-- Delete with JOIN
DELETE o FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.status = 'inactive' 
    AND o.order_date < DATE_SUB(NOW(), INTERVAL 2 YEAR);

-- Delete duplicates (keep latest)
DELETE t1 FROM products t1
JOIN products t2 
WHERE t1.name = t2.name 
    AND t1.created_at < t2.created_at;

-- Multi-table delete
DELETE orders, order_items 
FROM orders 
JOIN order_items ON orders.id = order_items.order_id
WHERE orders.status = 'cancelled' 
    AND orders.created_at < DATE_SUB(NOW(), INTERVAL 1 YEAR);
```

## Transaction Safety
```sql
-- Always use transactions for critical operations
START TRANSACTION;

UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

-- Verify the changes
SELECT balance FROM accounts WHERE id IN (1, 2);

-- If everything looks good
COMMIT;
-- If something is wrong
-- ROLLBACK;
```

## Performance & Monitoring
```sql
-- Check affected rows
UPDATE products SET price = price * 1.1 WHERE category = 'Electronics';
SELECT ROW_COUNT() AS rows_updated;

-- Batch processing for large updates
DELIMITER //
CREATE PROCEDURE UpdatePricesInBatches()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE batch_size INT DEFAULT 1000;
    
    REPEAT
        UPDATE products 
        SET price = price * 1.1 
        WHERE category = 'Electronics' 
        LIMIT batch_size;
        
        SET done = (ROW_COUNT() < batch_size);
    UNTIL done END REPEAT;
END//
DELIMITER ;
```

## Real-world Examples
```sql
-- Inventory management
UPDATE products p
JOIN (
    SELECT product_id, SUM(quantity) as total_sold
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
        AND o.order_date >= DATE_SUB(NOW(), INTERVAL 7 DAY)
    GROUP BY product_id
) sales ON p.id = sales.product_id
SET p.stock = p.stock - sales.total_sold,
    p.last_updated = NOW();

-- Cleanup operations
DELETE FROM session_data 
WHERE expires_at < NOW();

DELETE FROM audit_logs 
WHERE created_at < DATE_SUB(NOW(), INTERVAL 90 DAY)
ORDER BY created_at ASC 
LIMIT 10000;
```

---
**Next**: Module 3 - Filtering & Sorting