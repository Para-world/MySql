# Lecture 11: GROUP BY & HAVING

## Basic GROUP BY
```sql
-- Simple grouping
SELECT category, COUNT(*) AS product_count
FROM products 
GROUP BY category;

-- Multiple column grouping
SELECT 
    category, 
    brand, 
    COUNT(*) AS products,
    AVG(price) AS avg_price
FROM products 
GROUP BY category, brand
ORDER BY category, brand;
```

## GROUP BY with Expressions
```sql
-- Grouping by calculated fields
SELECT 
    YEAR(order_date) AS year,
    MONTH(order_date) AS month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS monthly_revenue
FROM orders 
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY year DESC, month DESC;

-- Price ranges
SELECT 
    CASE 
        WHEN price < 50 THEN 'Budget'
        WHEN price < 200 THEN 'Standard'
        ELSE 'Premium'
    END AS price_range,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price
FROM products 
GROUP BY 
    CASE 
        WHEN price < 50 THEN 'Budget'
        WHEN price < 200 THEN 'Standard'
        ELSE 'Premium'
    END;
```

## HAVING Clause
```sql
-- Filter groups after aggregation
SELECT 
    customer_id,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_spent
FROM orders 
GROUP BY customer_id
HAVING COUNT(*) >= 5 
    AND SUM(total_amount) > 1000;

-- Complex HAVING conditions
SELECT 
    category,
    COUNT(*) AS product_count,
    AVG(price) AS avg_price,
    MAX(price) AS max_price
FROM products 
GROUP BY category
HAVING AVG(price) > 100 
    OR (COUNT(*) > 10 AND MAX(price) > 500);
```

## Advanced GROUP BY Features
```sql
-- GROUP BY with ROLLUP (MySQL)
SELECT 
    category,
    brand,
    COUNT(*) AS products,
    SUM(price * stock) AS inventory_value
FROM products 
GROUP BY category, brand WITH ROLLUP;

-- Multiple aggregation levels
SELECT 
    COALESCE(category, 'ALL CATEGORIES') AS category,
    COALESCE(brand, 'ALL BRANDS') AS brand,
    COUNT(*) AS product_count
FROM products 
GROUP BY category, brand WITH ROLLUP;
```

## Window Functions vs GROUP BY
```sql
-- GROUP BY: Reduces rows
SELECT 
    customer_id,
    COUNT(*) AS order_count,
    AVG(total_amount) AS avg_order
FROM orders 
GROUP BY customer_id;

-- Window Function: Keeps all rows
SELECT 
    order_id,
    customer_id,
    total_amount,
    COUNT(*) OVER (PARTITION BY customer_id) AS customer_order_count,
    AVG(total_amount) OVER (PARTITION BY customer_id) AS customer_avg_order
FROM orders;
```

## Performance Optimization
```sql
-- Efficient GROUP BY with proper indexing
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);

-- Query uses index efficiently
SELECT 
    customer_id,
    DATE(order_date) AS order_day,
    COUNT(*) AS daily_orders
FROM orders 
WHERE order_date >= '2024-01-01'
GROUP BY customer_id, DATE(order_date);

-- Avoid unnecessary columns in GROUP BY
-- Less efficient
SELECT customer_id, email, COUNT(*)
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY customer_id, email;

-- More efficient (if email not needed for grouping logic)
SELECT customer_id, MAX(email) AS email, COUNT(*)
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY customer_id;
```

## Common Patterns
```sql
-- Top N per group
SELECT 
    category,
    product_name,
    sales_count,
    category_rank
FROM (
    SELECT 
        p.category,
        p.name AS product_name,
        COUNT(oi.product_id) AS sales_count,
        ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY COUNT(oi.product_id) DESC) AS category_rank
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id, p.name
) ranked_products
WHERE category_rank <= 3;

-- Cohort analysis
SELECT 
    DATE_FORMAT(first_order_date, '%Y-%m') AS cohort_month,
    DATEDIFF(order_date, first_order_date) DIV 30 AS period_number,
    COUNT(DISTINCT customer_id) AS customers
FROM (
    SELECT 
        customer_id,
        order_date,
        MIN(order_date) OVER (PARTITION BY customer_id) AS first_order_date
    FROM orders
) customer_orders
GROUP BY 
    DATE_FORMAT(first_order_date, '%Y-%m'),
    DATEDIFF(order_date, first_order_date) DIV 30
ORDER BY cohort_month, period_number;
```

## Real-World Examples
```sql
-- Sales performance by region and time
SELECT 
    c.region,
    QUARTER(o.order_date) AS quarter,
    YEAR(o.order_date) AS year,
    COUNT(DISTINCT o.customer_id) AS active_customers,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue,
    AVG(o.total_amount) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date >= DATE_SUB(NOW(), INTERVAL 2 YEAR)
GROUP BY c.region, YEAR(o.order_date), QUARTER(o.order_date)
HAVING total_revenue > 10000
ORDER BY year DESC, quarter DESC, total_revenue DESC;

-- Product category analysis with inventory alerts
SELECT 
    category,
    COUNT(*) AS total_products,
    COUNT(CASE WHEN stock > 0 THEN 1 END) AS products_in_stock,
    COUNT(CASE WHEN stock = 0 THEN 1 END) AS out_of_stock,
    COUNT(CASE WHEN stock < 10 THEN 1 END) AS low_stock,
    SUM(price * stock) AS inventory_value,
    AVG(price) AS avg_price
FROM products 
WHERE is_active = TRUE
GROUP BY category
HAVING out_of_stock > 0 OR low_stock > total_products * 0.2
ORDER BY inventory_value DESC;

-- Customer segmentation
SELECT 
    customer_segment,
    COUNT(*) AS customer_count,
    AVG(order_frequency) AS avg_orders_per_month,
    AVG(total_spent) AS avg_lifetime_value,
    AVG(avg_order_value) AS avg_order_size
FROM (
    SELECT 
        c.customer_id,
        CASE 
            WHEN order_stats.total_spent >= 5000 THEN 'VIP'
            WHEN order_stats.total_spent >= 1000 THEN 'Premium'
            WHEN order_stats.order_count >= 10 THEN 'Loyal'
            ELSE 'Regular'
        END AS customer_segment,
        order_stats.order_count / 12.0 AS order_frequency,
        order_stats.total_spent,
        order_stats.total_spent / order_stats.order_count AS avg_order_value
    FROM customers c
    JOIN (
        SELECT 
            customer_id,
            COUNT(*) AS order_count,
            SUM(total_amount) AS total_spent
        FROM orders 
        WHERE order_date >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
        GROUP BY customer_id
    ) order_stats ON c.customer_id = order_stats.customer_id
) segmented_customers
GROUP BY customer_segment
ORDER BY avg_lifetime_value DESC;
```

## Common Mistakes to Avoid
```sql
-- Error: Non-aggregate column not in GROUP BY
-- SELECT customer_id, email, COUNT(*) FROM orders GROUP BY customer_id;

-- Correct approaches:
-- Option 1: Include in GROUP BY
SELECT customer_id, email, COUNT(*) 
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY customer_id, email;

-- Option 2: Use aggregate function
SELECT customer_id, MAX(email) AS email, COUNT(*) 
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY customer_id;

-- Option 3: Use window function if you need detail rows
SELECT 
    customer_id,
    email,
    COUNT(*) OVER (PARTITION BY customer_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;
```

---
**Next**: Joins in MySQL