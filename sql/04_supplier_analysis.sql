-- =====================================================
-- Analysis 1: Product Lead Time Summary by Supplier
-- =====================================================

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(p.product_id) AS total_products,
    ROUND(AVG(p.lead_time_days), 2) AS average_product_lead_time,
    MAX(p.lead_time_days) AS longest_product_lead_time
FROM suppliers s
JOIN products p
    ON s.supplier_id = p.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name
ORDER BY average_product_lead_time DESC;




-- =====================================================
-- Analysis 2: Product Lead Time vs Supplier Standard
-- =====================================================

SELECT
    p.product_id,
    p.product_name,
    s.supplier_name,
    p.lead_time_days AS product_lead_time,
    s.standard_lead_time_days AS supplier_standard_lead_time,
    p.lead_time_days - s.standard_lead_time_days
        AS lead_time_difference
FROM products p
JOIN suppliers s
    ON p.supplier_id = s.supplier_id
ORDER BY lead_time_difference DESC;


-- KEY FINDINGS:
-- 1. All 20 products have a positive lead-time difference.
-- 2. Sound & Vision Supply has the largest difference (+22 days).
-- 3. TechSource Trading follows with +14 days.
-- 4. Paperline Partners has the smallest difference (+4 days).
-- 5. Actual supplier delivery performance cannot be assessed
--    without actual order and delivery dates.

-- ======================================================

-- This gives the file two useful perspectives:
-- 1. Supplier overview: How many products each supplier provides and their average lead times.
-- 2. Lead-time comparison: How product lead times differ from supplier standard lead times.
