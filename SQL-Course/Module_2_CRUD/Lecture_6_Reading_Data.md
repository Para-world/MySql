# Lecture 6: Reading Data

## Basic SELECT
```sql
-- All columns (avoid in production)
SELECT * FROM products;

-- Specific columns (recommended)
SELECT name, price, stock FROM products;

-- With aliases
SELECT 
    name AS product_name,
    price * 1.1 AS price_with_tax,
    stock AS available_quantity
FROM products;
```

## Filtering with WHERE
```sql
-- Basic conditions
SELECT * FROM products WHERE price > 100;
SELECT * FROM products WHERE category = 'Electronics';

-- Multiple conditions
SELECT * FROM products 
WHERE price BETWEEN 50 AND 200 
    AND stock > 10 
    AND is_active = TRUE;

-- Pattern matching
SELECT * FROM users WHERE email LIKE '%@gmail.com';
SELECT * FROM products WHERE name REGEXP '^[A-M]';
```

## Professional Filtering
```sql
-- NULL handling
SELECT * FROM customers 
WHERE phone IS NOT NULL AND phone != '';

-- IN operator for multiple values
SELECT * FROM orders 
WHERE status IN ('pending', 'processing', 'shipped');

-- Date ranges
SELECT * FROM orders 
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Case-insensitive search (be mindful of performance)
SELECT * FROM products 
WHERE LOWER(name) LIKE LOWER('%laptop%');
```

## Advanced SELECT Features
```sql
-- DISTINCT values
SELECT DISTINCT category FROM products;

-- Row limiting (pagination)
SELECT * FROM products 
ORDER BY created_at DESC 
LIMIT 10 OFFSET 20;  -- Skip 20, take 10

-- Conditional columns
SELECT 
    name,
    price,
    CASE 
        WHEN stock = 0 THEN 'Out of Stock'
        WHEN stock < 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM products;
```

## Aggregate Functions
```sql
-- Basic aggregates
SELECT 
    COUNT(*) AS total_products,
    AVG(price) AS avg_price,
    MAX(price) AS highest_price,
    MIN(price) AS lowest_price,
    SUM(stock * price) AS total_inventory_value
FROM products;

-- With grouping
SELECT 
    category,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price
FROM products 
GROUP BY category
ORDER BY avg_price DESC;
```

## Performance Optimization
```sql
-- Use indexes efficiently
SELECT * FROM orders 
WHERE customer_id = 123  -- Ensure index on customer_id
    AND order_date >= '2024-01-01';  -- Index on order_date

-- Avoid functions in WHERE (unless functional index exists)
-- Bad: WHERE YEAR(order_date) = 2024
-- Good: WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'

-- EXPLAIN query plans
EXPLAIN SELECT * FROM orders WHERE customer_id = 123;
```

## Real-world Examples
```sql
-- E-commerce analytics
SELECT 
    DATE(order_date) AS order_day,
    COUNT(*) AS daily_orders,
    SUM(total_amount) AS daily_revenue,
    AVG(total_amount) AS avg_order_value
FROM orders 
WHERE order_date >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY DATE(order_date)
ORDER BY order_day DESC;

-- Customer insights
SELECT 
    c.customer_id,
    c.email,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.email
HAVING total_orders > 5
ORDER BY lifetime_value DESC
LIMIT 100;
```

---
**Next**: Updating & Deleting Data