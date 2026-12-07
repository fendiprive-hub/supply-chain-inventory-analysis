-- =====================================================
-- 01_DATA_VALIDATION.SQL
-- Project: Supply Chain & Inventory Analysis
-- Purpose: Validate data quality before analysis
-- Database: supply_chain_analysis
-- =====================================================


-- 1. CHECK RECORD COUNTS

SELECT 'suppliers' AS table_name, COUNT(*) AS total_records
FROM suppliers

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'inventory', COUNT(*)
FROM inventory

UNION ALL

SELECT 'sales', COUNT(*)
FROM sales;


-- This first query checks that our cleaned tables contain the expected records:
-- - Suppliers: 10
-- - Products: 20
-- - Inventory: 21
-- - Sales: 1,073



-- 2. CHECK DUPLICATE IDs

-- Suppliers
SELECT supplier_id, COUNT(*) AS duplicate_count
FROM suppliers
GROUP BY supplier_id
HAVING COUNT(*) > 1;

-- Products
SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Sales
SELECT sale_id, COUNT(*) AS duplicate_count
FROM sales
GROUP BY sale_id
HAVING COUNT(*) > 1;




-- 3. CHECK MISSING VALUES

-- Products
SELECT *
FROM products
WHERE product_id IS NULL
   OR product_name IS NULL
   OR supplier_id IS NULL;

-- Suppliers
SELECT *
FROM suppliers
WHERE supplier_id IS NULL
   OR supplier_name IS NULL;

-- Inventory
SELECT *
FROM inventory
WHERE product_id IS NULL
   OR warehouse IS NULL;

-- Sales
SELECT *
FROM sales
WHERE sale_id IS NULL
   OR product_id IS NULL
   OR sale_date IS NULL;


-- Why this matters: 
-- Missing values in important fields can affect joins, calculations, and reporting.

-- Remember: 
-- The problematic P1012 inventory row was excluded from the clean inventory table, but retained in inventory_staging.



-- 4. CHECK INVALID NUMERIC VALUES

-- Inventory: negative stock values
SELECT *
FROM inventory
WHERE on_hand_units < 0
   OR on_order_units < 0
   OR reserved_units < 0;

-- Sales: invalid quantities or prices
SELECT *
FROM sales
WHERE units_sold <= 0
   OR unit_selling_price <= 0;

-- Products: invalid costs
SELECT *
FROM products
WHERE unit_cost <= 0;


-- Why this matters: 
-- Negative stock, zero or negative sales quantities, and invalid prices can distort business calculations.

-- Our cleaned tables should return no unexpected records here.




-- 5. CHECK REFERENTIAL INTEGRITY
-- We need to verify that the IDs connecting our tables actually exist.

-- Sales: check product IDs
SELECT s.product_id
FROM sales s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Inventory: check product IDs
SELECT i.product_id
FROM inventory i
LEFT JOIN products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Products: check supplier IDs
SELECT p.supplier_id
FROM products p
LEFT JOIN suppliers s
    ON p.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;

-- Why this matters: 
-- These checks ensure every sales and inventory record refers to a valid product, and every product refers to a valid supplier.



-- 6. CHECK DATE RANGES

-- Sales date range
SELECT
    MIN(sale_date) AS first_sale_date,
    MAX(sale_date) AS last_sale_date,
    COUNT(*) AS total_sales_records
FROM sales;

-- Inventory snapshot date range
SELECT
    MIN(snapshot_date) AS first_snapshot_date,
    MAX(snapshot_date) AS last_snapshot_date,
    COUNT(*) AS total_inventory_records
FROM inventory;


-- Why this matters: 
-- We need to understand the period covered by our data before calculating demand, sales trends, and inventory coverage.


