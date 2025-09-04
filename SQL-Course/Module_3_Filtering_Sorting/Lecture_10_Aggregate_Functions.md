# Lecture 10: Aggregate Functions

## Core Aggregate Functions
```sql
-- Basic aggregates
SELECT 
    COUNT(*) AS total_records,
    COUNT(email) AS non_null_emails,
    COUNT(DISTINCT category) AS unique_categories
FROM products;

SELECT 
    SUM(price * stock) AS total_inventory_value,
    AVG(price) AS average_price,
    MIN(price) AS lowest_price,
    MAX(price) AS highest_price
FROM products;
```

## COUNT Variations
```sql
-- Count all rows
SELECT COUNT(*) FROM orders;

-- Count non-NULL values
SELECT COUNT(shipped_date) FROM orders;  -- Only shipped orders

-- Count distinct values
SELECT COUNT(DISTINCT customer_id) AS unique_customers FROM orders;

-- Conditional counting
SELECT 
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN status = 'completed' THEN 1 END) AS completed_orders,
    COUNT(CASE WHEN total_amount > 100 THEN 1 END) AS high_value_orders
FROM orders;
```

## Mathematical Aggregates
```sql
-- Advanced calculations
SELECT 
    category,
    COUNT(*) AS product_count,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(STDDEV(price), 2) AS price_std_dev,
    ROUND(VARIANCE(price), 2) AS price_variance
FROM products 
GROUP BY category;

-- Percentile calculations (MySQL 8.0+)
SELECT 
    category,
    AVG(price) AS avg_price,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price) AS median_price,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY price) AS p75_price
FROM products 
GROUP BY category;
```

## String Aggregation
```sql
-- GROUP_CONCAT (MySQL specific)
SELECT 
    category,
    GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') AS products,
    GROUP_CONCAT(DISTINCT brand SEPARATOR ' | ') AS brands
FROM products 
GROUP BY category;

-- With limits and ordering
SELECT 
    customer_id,
    GROUP_CONCAT(
        CONCAT(product_name, ' (', quantity, ')') 
        ORDER BY order_date DESC 
        SEPARATOR '; '
    ) AS recent_purchases
FROM order_history 
WHERE order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY customer_id;
```

## Window Functions (Advanced Aggregates)
```sql
-- Running totals
SELECT 
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        ORDER BY order_date 
        ROWS UNBOUNDED PRECEDING
    ) AS running_total
FROM daily_sales;

-- Moving averages
SELECT 
    order_date,
    daily_revenue,
    AVG(daily_revenue) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS seven_day_avg
FROM daily_sales;

-- Ranking with aggregates
SELECT 
    category,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank,
    PERCENT_RANK() OVER (ORDER BY total_sales) AS percentile_rank
FROM (
    SELECT 
        category,
        SUM(price * quantity_sold) AS total_sales
    FROM product_sales 
    GROUP BY category
) category_sales;
```

## Conditional Aggregation
```sql
-- Using CASE in aggregates
SELECT 
    YEAR(order_date) AS year,
    SUM(CASE WHEN QUARTER(order_date) = 1 THEN total_amount ELSE 0 END) AS q1_sales,
    SUM(CASE WHEN QUARTER(order_date) = 2 THEN total_amount ELSE 0 END) AS q2_sales,
    SUM(CASE WHEN QUARTER(order_date) = 3 THEN total_amount ELSE 0 END) AS q3_sales,
    SUM(CASE WHEN QUARTER(order_date) = 4 THEN total_amount ELSE 0 END) AS q4_sales
FROM orders 
GROUP BY YEAR(order_date);

-- Filtering aggregates
SELECT 
    customer_id,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_spent,
    AVG(CASE WHEN status = 'completed' THEN total_amount END) AS avg_completed_order
FROM orders 
GROUP BY customer_id
HAVING COUNT(*) >= 5;
```

## Performance Optimization
```sql
-- Use appropriate indexes for grouped columns
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_products_category ON products(category);

-- Efficient aggregate queries
SELECT 
    customer_id,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_spent,
    MAX(order_date) AS last_order
FROM orders 
WHERE order_date >= '2024-01-01'  -- Filter before grouping
GROUP BY customer_id
HAVING total_spent > 1000;        -- Filter after grouping

-- Pre-aggregated tables for heavy reporting
CREATE TABLE daily_sales_summary AS
SELECT 
    DATE(order_date) AS sale_date,
    COUNT(*) AS order_count,
    SUM(total_amount) AS daily_revenue,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM orders 
WHERE status = 'completed'
GROUP BY DATE(order_date);
```

## Real-World Examples
```sql
-- Customer analytics dashboard
SELECT 
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    AVG(customer_stats.order_count) AS avg_orders_per_customer,
    AVG(customer_stats.total_spent) AS avg_customer_value,
    SUM(customer_stats.total_spent) AS segment_revenue
FROM customers c
JOIN (
    SELECT 
        customer_id,
        COUNT(*) AS order_count,
        SUM(total_amount) AS total_spent
    FROM orders 
    WHERE order_date >= DATE_SUB(NOW(), INTERVAL 1 YEAR)
    GROUP BY customer_id
) customer_stats ON c.customer_id = customer_stats.customer_id
GROUP BY c.customer_segment
ORDER BY segment_revenue DESC;

-- Monthly sales trends
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*) AS orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(total_amount) AS revenue,
    AVG(total_amount) AS avg_order_value,
    SUM(total_amount) / COUNT(DISTINCT customer_id) AS revenue_per_customer
FROM orders 
WHERE order_date >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
    AND status = 'completed'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- Product performance analysis
SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) AS products_in_category,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(oi.unit_price) AS avg_selling_price,
    COUNT(DISTINCT oi.order_id) AS orders_containing_category
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date >= DATE_SUB(NOW(), INTERVAL 3 MONTH)
    AND o.status = 'completed'
GROUP BY p.category
HAVING total_revenue > 10000
ORDER BY total_revenue DESC;
```

## Common Pitfalls
```sql
-- Avoid: Mixing aggregates with non-grouped columns
-- This will cause errors in strict mode
-- SELECT customer_id, email, COUNT(*) FROM orders;

-- Correct: Include all non-aggregate columns in GROUP BY
SELECT customer_id, COUNT(*) 
FROM orders 
GROUP BY customer_id;

-- Avoid: Using aggregate functions in WHERE
-- SELECT * FROM orders WHERE COUNT(*) > 5;  -- Error

-- Correct: Use HAVING for aggregate conditions
SELECT customer_id, COUNT(*) as order_count
FROM orders 
GROUP BY customer_id 
HAVING COUNT(*) > 5;
```

---
**Next**: Module 4 - Advanced Queries