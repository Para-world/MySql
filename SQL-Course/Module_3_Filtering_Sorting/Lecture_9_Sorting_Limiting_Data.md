# Lecture 9: Sorting & Limiting Data

## Basic ORDER BY
```sql
-- Single column sorting
SELECT * FROM products ORDER BY price;                    -- Ascending (default)
SELECT * FROM products ORDER BY price DESC;               -- Descending
SELECT * FROM customers ORDER BY last_name ASC;

-- Multiple column sorting
SELECT * FROM products 
ORDER BY category ASC, price DESC, name ASC;

-- Sorting by column position (avoid in production)
SELECT name, price FROM products ORDER BY 2 DESC;        -- Sort by price
```

## Advanced Sorting
```sql
-- Sorting with expressions
SELECT 
    name,
    price,
    stock,
    (price * stock) AS inventory_value
FROM products 
ORDER BY inventory_value DESC;

-- Conditional sorting with CASE
SELECT * FROM customers
ORDER BY 
    CASE 
        WHEN membership_level = 'premium' THEN 1
        WHEN membership_level = 'gold' THEN 2
        WHEN membership_level = 'silver' THEN 3
        ELSE 4
    END,
    last_name;

-- Sorting with functions
SELECT * FROM users 
ORDER BY CHAR_LENGTH(username), username;

-- NULL handling in sorting
SELECT * FROM customers 
ORDER BY last_login_date DESC NULLS LAST;  -- Standard SQL
-- MySQL equivalent:
SELECT * FROM customers 
ORDER BY ISNULL(last_login_date), last_login_date DESC;
```

## LIMIT and Pagination
```sql
-- Basic limiting
SELECT * FROM products ORDER BY created_at DESC LIMIT 10;

-- Pagination with OFFSET
SELECT * FROM products 
ORDER BY id 
LIMIT 20 OFFSET 40;  -- Skip 40, take 20 (page 3, 20 per page)

-- MySQL shorthand
SELECT * FROM products 
ORDER BY id 
LIMIT 40, 20;  -- Same as above
```

## Professional Pagination Patterns
```sql
-- Cursor-based pagination (more efficient for large datasets)
-- First page
SELECT * FROM orders 
WHERE id > 0 
ORDER BY id 
LIMIT 50;

-- Next page (using last ID from previous result)
SELECT * FROM orders 
WHERE id > 12345  -- Last ID from previous page
ORDER BY id 
LIMIT 50;

-- Date-based cursor pagination
SELECT * FROM logs 
WHERE created_at < '2024-01-15 10:30:00'  -- Last timestamp
ORDER BY created_at DESC 
LIMIT 100;
```

## Sorting Performance Optimization
```sql
-- Use indexes for sorting
-- Index on commonly sorted columns
CREATE INDEX idx_products_category_price ON products(category, price DESC);

-- Query that uses the index efficiently
SELECT * FROM products 
WHERE category = 'Electronics'
ORDER BY price DESC 
LIMIT 10;

-- Composite index for complex sorting
CREATE INDEX idx_orders_status_date ON orders(status, order_date DESC);

SELECT * FROM orders 
WHERE status = 'pending'
ORDER BY order_date DESC;
```

## Sorting with Aggregations
```sql
-- Sorting aggregated results
SELECT 
    category,
    COUNT(*) as product_count,
    AVG(price) as avg_price
FROM products 
GROUP BY category
ORDER BY avg_price DESC, product_count DESC;

-- HAVING with ORDER BY
SELECT 
    customer_id,
    COUNT(*) as order_count,
    SUM(total_amount) as total_spent
FROM orders 
GROUP BY customer_id
HAVING order_count >= 5
ORDER BY total_spent DESC
LIMIT 100;
```

## Random and Special Sorting
```sql
-- Random order (use sparingly - performance impact)
SELECT * FROM products ORDER BY RAND() LIMIT 5;

-- Better approach for random selection with large tables
SELECT * FROM products 
WHERE id >= (SELECT FLOOR(RAND() * (SELECT MAX(id) FROM products)))
ORDER BY id 
LIMIT 1;

-- Sorting by FIELD (custom order)
SELECT * FROM tasks 
ORDER BY FIELD(priority, 'high', 'medium', 'low');

-- Natural sorting (for alphanumeric data)
SELECT * FROM products 
ORDER BY 
    CAST(REGEXP_SUBSTR(product_code, '[0-9]+') AS UNSIGNED),
    product_code;
```

## Real-World Examples
```sql
-- E-commerce product listing with filters
SELECT 
    p.id,
    p.name,
    p.price,
    p.rating,
    p.stock,
    c.name as category_name
FROM products p
JOIN categories c ON p.category_id = c.id
WHERE p.price BETWEEN 50 AND 500
    AND p.stock > 0
    AND p.is_active = TRUE
ORDER BY 
    p.rating DESC,
    p.price ASC
LIMIT 24 OFFSET 0;  -- First page, 24 items per page

-- Recent customer activity
SELECT 
    c.customer_id,
    c.email,
    c.last_login_date,
    COUNT(o.order_id) as recent_orders,
    MAX(o.order_date) as last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
WHERE c.status = 'active'
GROUP BY c.customer_id, c.email, c.last_login_date
ORDER BY 
    recent_orders DESC,
    last_order_date DESC,
    c.last_login_date DESC
LIMIT 50;

-- Sales leaderboard
SELECT 
    DATE(order_date) as sale_date,
    COUNT(*) as orders_count,
    SUM(total_amount) as daily_revenue,
    AVG(total_amount) as avg_order_value
FROM orders 
WHERE order_date >= DATE_SUB(NOW(), INTERVAL 7 DAY)
    AND status = 'completed'
GROUP BY DATE(order_date)
ORDER BY daily_revenue DESC;
```

## Best Practices
- Always use ORDER BY with LIMIT for predictable results
- Create indexes on frequently sorted columns
- Use cursor-based pagination for large datasets
- Avoid ORDER BY RAND() on large tables
- Consider query complexity vs. performance trade-offs

---
**Next**: Aggregate Functions