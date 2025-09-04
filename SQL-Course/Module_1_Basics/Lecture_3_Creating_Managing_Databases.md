# Lecture 3: Creating & Managing Databases

## Database Creation
```sql
-- Basic creation
CREATE DATABASE ecommerce_db;

-- With character set (recommended)
CREATE DATABASE ecommerce_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Check if exists
CREATE DATABASE IF NOT EXISTS ecommerce_db;
```

## Database Management
```sql
-- List all databases
SHOW DATABASES;

-- Select database
USE ecommerce_db;

-- Database information
SHOW CREATE DATABASE ecommerce_db;

-- Current database
SELECT DATABASE();
```

## Modification & Deletion
```sql
-- Modify character set
ALTER DATABASE ecommerce_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_general_ci;

-- Drop database
DROP DATABASE IF EXISTS old_db;
```

## Character Sets (Professional)
```sql
-- Recommended for international apps
utf8mb4_unicode_ci  -- Full Unicode support
utf8mb4_general_ci  -- Faster, less accurate sorting

-- Legacy (avoid)
latin1_swedish_ci   -- Limited character support
```

## Best Practices
- Always use `IF EXISTS` / `IF NOT EXISTS`
- Choose appropriate character set upfront
- Use descriptive database names
- Document database purpose
- Regular backups before major changes

## Practical Example
```sql
-- Production setup
CREATE DATABASE prod_inventory 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE prod_inventory;
SELECT DATABASE(), @@character_set_database;
```

---
**Next**: Tables in MySQL