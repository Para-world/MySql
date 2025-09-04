# Lecture 12: Joins in MySQL

## JOIN Types Overview
```sql
-- Visual representation:
-- INNER JOIN: Only matching records from both tables
-- LEFT JOIN: All records from left table + matching from right
-- RIGHT JOIN: All records from right table + matching from left  
-- CROSS JOIN: Cartesian product of both tables
```

## INNER JOIN
```sql
-- Basic INNER JOIN
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    c.email
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

-- Multiple table INNER JOIN
SELECT 
    o.order_id,
    c.customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id;
```

## LEFT JOIN (Most Common)
```sql
-- All customers, with their orders (if any)
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- Find customers without orders
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.customer_id IS NULL;
```

## RIGHT JOIN
```sql
-- All products with sales data (less commonly used)
SELECT 
    p.product_name,
    COALESCE(SUM(oi.quantity), 0) AS total_sold
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name;
```

## CROSS JOIN
```sql
-- Generate all combinations (use with caution)
SELECT 
    c.category_name,
    b.brand_name
FROM categories c
CROSS JOIN brands b
WHERE c.category_id <= 5 AND b.brand_id <= 3;
```

## Advanced JOIN Techniques
```sql
-- Self JOIN (hierarchical data)
SELECT 
    e1.employee_name AS employee,
    e2.employee_name AS manager
FROM employees e1
LEFT JOIN employees e2 ON e1.manager_id = e2.employee_id;

-- JOIN with multiple conditions
SELECT 
    o.order_id,
    c.customer_name,
    o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id 
    AND c.status = 'active' 
    AND c.region = 'North America';

-- JOIN with date ranges
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS recent_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY c.customer_id, c.customer_name;
```

## Performance Optimization
```sql
-- Proper indexing for JOINs
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- Efficient JOIN order (smaller tables first)
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_sold
FROM products p  -- Smaller table first
INNER JOIN order_items oi ON p.product_id = oi.product_id
WHERE p.category = 'Electronics'  -- Filter early
GROUP BY p.product_id, p.product_name
HAVING total_sold > 100;

-- Using STRAIGHT_JOIN to force join order (MySQL specific)
SELECT STRAIGHT_JOIN 
    c.customer_name,
    o.order_total
FROM small_customers_table c
JOIN large_orders_table o ON c.customer_id = o.customer_id;
```

## Complex JOIN Patterns
```sql
-- Lateral JOIN equivalent (MySQL 8.0+)
SELECT 
    c.customer_id,
    c.customer_name,
    recent_orders.latest_order_date,
    recent_orders.order_count
FROM customers c
CROSS JOIN LATERAL (
    SELECT 
        MAX(order_date) AS latest_order_date,
        COUNT(*) AS order_count
    FROM orders o 
    WHERE o.customer_id = c.customer_id
        AND o.order_date >= DATE_SUB(NOW(), INTERVAL 90 DAY)
) recent_orders;

-- Conditional JOINs
SELECT 
    c.customer_name,
    o.order_id,
    p.payment_method
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
    AND (
        CASE 
            WHEN o.total_amount > 1000 THEN p.payment_method = 'wire_transfer'
            ELSE p.payment_method IN ('credit_card', 'paypal')
        END
    );
```

## Real-World JOIN Examples
```sql
-- E-commerce order analysis
SELECT 
    c.customer_name,
    c.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT oi.product_id) AS unique_products_bought,
    SUM(oi.quantity * oi.unit_price) AS total_spent,
    AVG(o.total_amount) AS avg_order_value,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE c.registration_date >= '2023-01-01'
GROUP BY c.customer_id, c.customer_name, c.email
HAVING total_orders > 0
ORDER BY total_spent DESC;

-- Product performance with supplier info
SELECT 
    s.supplier_name,
    c.category_name,
    p.product_name,
    p.current_stock,
    COALESCE(sales_data.units_sold, 0) AS units_sold_30d,
    COALESCE(sales_data.revenue, 0) AS revenue_30d,
    p.cost_price,
    sales_data.avg_selling_price
FROM products p
INNER JOIN suppliers s ON p.supplier_id = s.supplier_id
INNER JOIN categories c ON p.category_id = c.category_id
LEFT JOIN (
    SELECT 
        oi.product_id,
        SUM(oi.quantity) AS units_sold,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        AVG(oi.unit_price) AS avg_selling_price
    FROM order_items oi
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        AND o.status = 'completed'
    GROUP BY oi.product_id
) sales_data ON p.product_id = sales_data.product_id
WHERE p.is_active = TRUE
ORDER BY revenue_30d DESC;

-- Customer lifetime value with referral data
SELECT 
    c.customer_id,
    c.customer_name,
    c.registration_date,
    referee.customer_name AS referred_by,
    COUNT(DISTINCT o.order_id) AS lifetime_orders,
    SUM(o.total_amount) AS lifetime_value,
    COUNT(DISTINCT referrals.referred_customer_id) AS customers_referred,
    DATE(MIN(o.order_date)) AS first_order_date,
    DATE(MAX(o.order_date)) AS last_order_date
FROM customers c
LEFT JOIN customers referee ON c.referred_by = referee.customer_id
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
LEFT JOIN customers referrals ON c.customer_id = referrals.referred_by
GROUP BY 
    c.customer_id, 
    c.customer_name, 
    c.registration_date,
    referee.customer_name
HAVING lifetime_value > 500
ORDER BY lifetime_value DESC, customers_referred DESC;
```

## JOIN Anti-Patterns (Avoid These)
```sql
-- Bad: Implicit joins (old syntax)
-- SELECT * FROM orders o, customers c WHERE o.customer_id = c.customer_id;

-- Good: Explicit JOIN syntax
SELECT * FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

-- Bad: Cartesian product by mistake
-- SELECT * FROM products, categories;  -- Missing JOIN condition

-- Good: Proper JOIN condition
SELECT * FROM products p
INNER JOIN categories c ON p.category_id = c.category_id;

-- Bad: Unnecessary JOINs
SELECT c.customer_name FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.status = 'active';  -- JOIN not needed for this query

-- Good: Direct table access when possible
SELECT customer_name FROM customers WHERE status = 'active';
```

## JOIN Troubleshooting
```sql
-- Check for missing indexes
EXPLAIN SELECT * FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Identify duplicate rows from incorrect JOINs
SELECT customer_id, COUNT(*) as row_count
FROM (
    SELECT DISTINCT c.customer_id
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
) customer_orders
GROUP BY customer_id
HAVING row_count > 1;
```

---
**Next**: Subqueries