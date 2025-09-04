# Lecture 8: Operators in MySQL

## Comparison Operators
```sql
-- Basic comparisons
SELECT * FROM products WHERE price = 99.99;
SELECT * FROM products WHERE price != 0;     -- or <>
SELECT * FROM products WHERE stock > 10;
SELECT * FROM products WHERE rating >= 4.5;

-- Range operations
SELECT * FROM products WHERE price BETWEEN 50 AND 200;
SELECT * FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31';
```

## Logical Operators
```sql
-- AND, OR, NOT
SELECT * FROM products 
WHERE category = 'Electronics' 
    AND price > 100 
    AND stock > 0;

SELECT * FROM users 
WHERE (status = 'active' OR status = 'premium') 
    AND email IS NOT NULL;

SELECT * FROM products 
WHERE NOT (discontinued = TRUE OR stock = 0);
```

## Pattern Matching
```sql
-- LIKE operator
SELECT * FROM customers WHERE name LIKE 'John%';     -- Starts with 'John'
SELECT * FROM products WHERE name LIKE '%Pro';       -- Ends with 'Pro'
SELECT * FROM emails WHERE email LIKE '%@gmail.%';   -- Contains '@gmail.'

-- REGEXP for complex patterns
SELECT * FROM products WHERE sku REGEXP '^[A-Z]{3}-[0-9]{4}$';  -- ABC-1234 format
SELECT * FROM users WHERE phone REGEXP '^[0-9]{10}$';           -- 10 digits
```

## IN and EXISTS
```sql
-- IN operator
SELECT * FROM orders 
WHERE status IN ('pending', 'processing', 'shipped');

SELECT * FROM products 
WHERE category_id IN (1, 3, 5, 7);

-- NOT IN (be careful with NULLs)
SELECT * FROM customers 
WHERE id NOT IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE customer_id IS NOT NULL
);

-- EXISTS (often more efficient than IN)
SELECT * FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.id 
        AND o.order_date >= '2024-01-01'
);
```

## NULL Handling
```sql
-- NULL checks
SELECT * FROM customers WHERE phone IS NULL;
SELECT * FROM customers WHERE phone IS NOT NULL;

-- NULL-safe comparisons
SELECT * FROM products WHERE description <=> NULL;  -- MySQL specific

-- COALESCE for NULL defaults
SELECT 
    name,
    COALESCE(description, 'No description available') AS description
FROM products;

-- ISNULL function
SELECT * FROM customers WHERE ISNULL(last_login_date);
```

## Mathematical Operators
```sql
-- Basic math
SELECT 
    price,
    price * 1.1 AS price_with_tax,
    ROUND(price * 1.1, 2) AS rounded_price,
    price DIV 10 AS price_category,  -- Integer division
    price MOD 5 AS price_remainder   -- Modulo
FROM products;

-- Advanced calculations
SELECT 
    order_id,
    total_amount,
    POWER(total_amount, 2) AS squared_amount,
    SQRT(total_amount) AS sqrt_amount,
    LOG(total_amount) AS log_amount
FROM orders 
WHERE total_amount > 0;
```

## String Operators
```sql
-- Concatenation
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM users;
SELECT CONCAT_WS(' - ', category, name, sku) AS product_info FROM products;

-- String functions with conditions
SELECT * FROM products 
WHERE CHAR_LENGTH(name) > 20;

SELECT * FROM customers 
WHERE UPPER(email) LIKE '%@COMPANY.COM';

-- String comparison with COLLATE
SELECT * FROM products 
WHERE name = 'iPhone' COLLATE utf8mb4_bin;  -- Case-sensitive
```

## Date/Time Operators
```sql
-- Date arithmetic
SELECT * FROM orders 
WHERE order_date > DATE_SUB(NOW(), INTERVAL 30 DAY);

SELECT * FROM events 
WHERE event_date BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 1 WEEK);

-- Date extraction
SELECT 
    order_date,
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    DAYOFWEEK(order_date) AS day_of_week
FROM orders;

-- Date formatting
SELECT 
    DATE_FORMAT(created_at, '%Y-%m-%d %H:%i') AS formatted_date
FROM products;
```

## Conditional Operators
```sql
-- CASE statements
SELECT 
    name,
    price,
    CASE 
        WHEN price > 1000 THEN 'Premium'
        WHEN price > 100 THEN 'Standard'
        ELSE 'Budget'
    END AS price_category
FROM products;

-- IF function (MySQL specific)
SELECT 
    name,
    stock,
    IF(stock > 0, 'Available', 'Out of Stock') AS availability
FROM products;

-- NULLIF to avoid division by zero
SELECT 
    total_amount,
    item_count,
    total_amount / NULLIF(item_count, 0) AS avg_item_price
FROM orders;
```

## Operator Precedence (Important for Complex Queries)
```sql
-- Without parentheses (may be confusing)
SELECT * FROM products 
WHERE category = 'Electronics' OR category = 'Computers' AND price > 500;

-- With parentheses (clearer intent)
SELECT * FROM products 
WHERE (category = 'Electronics' OR category = 'Computers') 
    AND price > 500;
```

## Performance Considerations
```sql
-- Efficient operator usage
-- Good: Uses index on price
SELECT * FROM products WHERE price >= 100;

-- Bad: Function prevents index usage
SELECT * FROM products WHERE ROUND(price) >= 100;

-- Good: Sargable predicate
SELECT * FROM orders WHERE order_date >= '2024-01-01';

-- Bad: Non-sargable
SELECT * FROM orders WHERE YEAR(order_date) = 2024;
```

---
**Next**: Sorting & Limiting Data