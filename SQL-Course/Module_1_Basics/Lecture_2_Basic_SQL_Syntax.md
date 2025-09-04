# Lecture 2: Basic SQL Syntax

## SQL Categories
- **DDL**: Data Definition Language (CREATE, ALTER, DROP)
- **DML**: Data Manipulation Language (SELECT, INSERT, UPDATE, DELETE)
- **DCL**: Data Control Language (GRANT, REVOKE)
- **TCL**: Transaction Control Language (COMMIT, ROLLBACK)

## Syntax Rules
```sql
-- Case insensitive (convention: UPPERCASE for keywords)
-- Semicolon required for statement termination
-- Comments: -- single line, /* multi-line */
```

## Essential Commands
```sql
-- Create database
CREATE DATABASE company_db;

-- Select database
USE company_db;

-- Show current database
SELECT DATABASE();

-- Drop database (careful!)
DROP DATABASE company_db;
```

## Naming Conventions (Professional)
```sql
-- Use snake_case
user_profile, order_details

-- Avoid reserved keywords
-- Use descriptive names
-- Keep consistent patterns
```

## Data Types Overview
| Category | Types | Usage |
|----------|--------|--------|
| Numeric | INT, DECIMAL, FLOAT | IDs, prices, quantities |
| String | VARCHAR, TEXT, CHAR | Names, descriptions |
| Date/Time | DATE, DATETIME, TIMESTAMP | Records, logs |
| Boolean | BOOLEAN/TINYINT(1) | Flags, status |

---
**Next**: Creating & Managing Databases