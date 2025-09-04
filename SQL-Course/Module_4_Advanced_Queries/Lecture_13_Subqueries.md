# Lecture 13: Subqueries

## Types of Subqueries
```sql
-- Scalar subquery (returns single value)
-- Row subquery (returns single row)
-- Column subquery (returns single column)
-- Table subquery (returns multiple rows/columns)
```

## Basic Subqueries
```sql
-- Scalar subquery in SELECT
SELECT 
    product_name,
    price,
    (SELECT AVG(price) FROM products) AS avg_price,
    price - (SELECT AVG(price) FROM products) AS price_diff
FROM products;

-- Subquery in WHERE clause
SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Subquery with IN operator
SELECT * FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE order_date >= '2024-01-01'
);
```

## EXISTS vs IN
```sql
-- EXISTS (often more efficient)
SELECT c.* FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id 
        AND o.total_amount > 1000
);

-- IN operator
SELECT c.* FROM customers c
WHERE c.customer_id IN (
    SELECT customer_id FROM orders 
    WHERE total_amount > 1000
);

-- NOT EXISTS (handles NULLs correctly)
SELECT c.* FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id
);
```

## Correlated Subqueries
```sql
-- Find products with above-average price in their category
SELECT p1.product_name, p1.category, p1.price
FROM products p1
WHERE p1.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category = p1.category
);

-- Customer's most recent order
SELECT c.customer_name, o.order_date, o.total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date = (
    SELECT MAX(order_date)
    FROM orders o2
    WHERE o2.customer_id = c.customer_id
);

-- Running totals using correlated subqueries
SELECT 
    order_date,
    daily_sales,
    (SELECT SUM(daily_sales) 
     FROM daily_sales_summary s2 
     WHERE s2.order_date <= s1.order_date) AS running_total
FROM daily_sales_summary s1
ORDER BY order_date;
```

## Subqueries in FROM Clause (Derived Tables)
```sql
-- Customer spending analysis
SELECT 
    spending_tier,
    COUNT(*) AS customer_count,
    AVG(total_spent) AS avg_spending
FROM (
    SELECT 
        customer_id,
        SUM(total_amount) AS total_spent,
        CASE 
            WHEN SUM(total_amount) >= 5000 THEN 'High Spender'
            WHEN SUM(total_amount) >= 1000 THEN 'Medium Spender'
            ELSE 'Low Spender'
        END AS spending_tier
    FROM orders 
    WHERE order_date >= DATE_SUB(NOW(), INTERVAL 1 YEAR)
    GROUP BY customer_id
) customer_spending
GROUP BY spending_tier;

-- Top selling products by category
SELECT category, product_name, total_sales, category_rank
FROM (
    SELECT 
        p.category,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS category_rank
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY p.category, p.product_id, p.product_name
) ranked_products
WHERE category_rank <= 3;
```

## ANY, ALL, SOME Operators
```sql
-- ANY/SOME (true if condition is true for any row)
SELECT * FROM products
WHERE price > ANY (
    SELECT price FROM products WHERE category = 'Electronics'
);

-- ALL (true if condition is true for all rows)
SELECT * FROM products
WHERE price > ALL (
    SELECT price FROM products WHERE category = 'Books'
);

-- Practical example
SELECT product_name, price FROM products
WHERE price >= ALL (
    SELECT price FROM products WHERE stock > 0
);  -- Most expensive product with stock
```

## Advanced Subquery Patterns
```sql
-- Multiple column subqueries
SELECT * FROM order_items oi1
WHERE (product_id, unit_price) IN (
    SELECT product_id, MAX(unit_price)
    FROM order_items oi2
    GROUP BY product_id
);

-- Subquery with aggregates
SELECT 
    c.customer_name,
    c.total_orders,
    CASE 
        WHEN c.total_orders > (SELECT AVG(order_count) FROM (
            SELECT COUNT(*) AS order_count 
            FROM orders 
            GROUP BY customer_id
        ) avg_calc) THEN 'Above Average'
        ELSE 'Below Average'
    END AS order_frequency_status
FROM (
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
) c;
```

## Performance Considerations
```sql
-- Slow: Correlated subquery in SELECT
SELECT 
    product_name,
    (SELECT COUNT(*) FROM order_items WHERE product_id = p.product_id) AS order_count
FROM products p;

-- Faster: Use JOINs when possible
SELECT 
    p.product_name,
    COALESCE(sales.order_count, 0) AS order_count
FROM products p
LEFT JOIN (
    SELECT product_id, COUNT(*) AS order_count
    FROM order_items
    GROUP BY product_id
) sales ON p.product_id = sales.product_id;

-- Optimize EXISTS vs IN for large datasets
-- EXISTS is often faster for large result sets
SELECT c.* FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id
    LIMIT 1  -- Early termination
);
```

## Common Use Cases
```sql
-- Find customers who ordered specific product combinations
SELECT DISTINCT customer_id FROM orders
WHERE customer_id IN (
    SELECT customer_id FROM order_items oi1
    WHERE oi1.product_id = 101  -- Product A
) AND customer_id IN (
    SELECT customer_id FROM order_items oi2  
    WHERE oi2.product_id = 205  -- Product B
);

-- Price comparison within categories
SELECT 
    category,
    product_name,
    price,
    (SELECT MIN(price) FROM products p2 WHERE p2.category = p1.category) AS category_min_price,
    (SELECT MAX(price) FROM products p3 WHERE p3.category = p1.category) AS category_max_price,
    (SELECT AVG(price) FROM products p4 WHERE p4.category = p1.category) AS category_avg_price
FROM products p1
ORDER BY category, price;

-- Monthly growth analysis
SELECT 
    month_year,
    monthly_revenue,
    prev_month_revenue,
    monthly_revenue - prev_month_revenue AS revenue_growth,
    ROUND(((monthly_revenue - prev_month_revenue) / prev_month_revenue) * 100, 2) AS growth_percentage
FROM (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS month_year,
        SUM(total_amount) AS monthly_revenue,
        (SELECT SUM(total_amount) 
         FROM orders o2 
         WHERE DATE_FORMAT(o2.order_date, '%Y-%m') = 
               DATE_FORMAT(DATE_SUB(STR_TO_DATE(CONCAT(DATE_FORMAT(o1.order_date, '%Y-%m'), '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH), '%Y-%m')
        ) AS prev_month_revenue
    FROM orders o1
    WHERE order_date >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
) monthly_data
WHERE prev_month_revenue IS NOT NULL
ORDER BY month_year;
```

## Subquery vs JOIN Decision Matrix
```sql
-- Use Subqueries when:
-- 1. Need to filter based on aggregated data
SELECT * FROM products 
WHERE category_id IN (
    SELECT category_id FROM categories 
    WHERE total_products > 100
);

-- 2. Checking for existence/non-existence
SELECT * FROM customers 
WHERE NOT EXISTS (
    SELECT 1 FROM orders WHERE customer_id = customers.customer_id
);

-- Use JOINs when:
-- 1. Need columns from multiple tables
SELECT c.customer_name, o.order_date, o.total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- 2. Better performance for large datasets
SELECT c.*, COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

## Common Pitfalls
```sql
-- Avoid: Subquery returns multiple rows when scalar expected
-- SELECT *, (SELECT price FROM products) FROM orders;  -- Error if multiple products

-- Correct: Use aggregation or LIMIT
SELECT *, (SELECT AVG(price) FROM products) AS avg_price FROM orders;

-- Avoid: Using subqueries when simple WHERE would work
-- SELECT * FROM products WHERE product_id IN (SELECT 123);

-- Correct: Direct comparison
SELECT * FROM products WHERE product_id = 123;
```

---
**Next**: Module 5 - Constraints & Keys