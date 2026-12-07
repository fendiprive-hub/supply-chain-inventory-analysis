
-- =====================================================
-- Analysis 06: Supplier & Inventory Risk
-- Project: Supply Chain & Inventory Analysis
--
-- PURPOSE:
-- Identify products with potential stockout risks,
-- evaluate supplier exposure, and assess whether
-- incoming inventory can improve stock coverage.
-- =====================================================


-- =====================================================
-- REQUIREMENT 1: CURRENT SUPPLIER & INVENTORY RISK
--
-- BUSINESS QUESTION:
-- Which suppliers are associated with products
-- that currently have insufficient inventory
-- to cover their product lead times?
--
-- ANALYSIS COVERS:
-- 1. Supplier name and country
-- 2. Product lead time
-- 3. Available inventory
-- 4. Incoming inventory
-- 5. Current inventory coverage in days
-- 6. Current stockout risk classification
-- =====================================================

-- Calculate average daily demand for each product
WITH product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

-- Calculate available and incoming inventory
-- across all warehouses for each product
inventory_summary AS (
    SELECT
        product_id,
        SUM(on_hand_units - reserved_units) AS available_stock,
        SUM(on_order_units) AS incoming_stock
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    s.supplier_name,
    s.country,
    p.lead_time_days,
    i.available_stock,
    i.incoming_stock,

    -- Calculate how many days current stock can support demand
    ROUND(
        i.available_stock / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS inventory_coverage_days,

    -- Classify current inventory risk
    -- P1012 is flagged separately because of its data anomaly
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN i.available_stock / NULLIF(d.avg_daily_demand, 0)
             < p.lead_time_days
            THEN 'Stockout risk'
        ELSE 'Coverage sufficient'
    END AS risk_status

FROM products p
JOIN suppliers s USING (supplier_id)
JOIN inventory_summary i USING (product_id)
JOIN product_demand d USING (product_id)

-- Focus on the four products identified for further review
WHERE p.product_id IN ('P1004', 'P1008', 'P1016', 'P1012')

ORDER BY inventory_coverage_days ASC;


-- =====================================================
-- REQUIREMENT 2: PROJECTED INVENTORY COVERAGE
--
-- BUSINESS QUESTION:
-- Will incoming inventory provide sufficient stock
-- coverage to meet product lead times?
--
-- ANALYSIS COVERS:
-- 1. Current available inventory
-- 2. Incoming inventory
-- 3. Current inventory coverage
-- 4. Projected inventory coverage
-- 5. Product lead time
-- 6. Projected inventory risk classification
--
-- ASSUMPTION:
-- All incoming inventory is assumed to arrive.
-- Actual delivery dates are not available.
-- =====================================================

-- Calculate average daily demand for each product
WITH product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

-- Calculate available and incoming inventory
-- across all warehouses for each product
inventory_summary AS (
    SELECT
        product_id,
        SUM(on_hand_units - reserved_units) AS available_stock,
        SUM(on_order_units) AS incoming_stock
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    s.supplier_name,
    i.available_stock,
    i.incoming_stock,

    -- Calculate current coverage using available stock only
    ROUND(
        i.available_stock / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS current_coverage_days,

    -- Calculate projected coverage using available stock
    -- plus all incoming inventory
    ROUND(
        (i.available_stock + i.incoming_stock)
        / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS projected_coverage_days,

    p.lead_time_days,

    -- Classify projected inventory risk
    -- P1012 remains under investigation due to data quality
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN (i.available_stock + i.incoming_stock)
             / NULLIF(d.avg_daily_demand, 0)
             < p.lead_time_days
            THEN 'Risk remains'
        ELSE 'Projected coverage sufficient'
    END AS projected_status

FROM products p
JOIN suppliers s USING (supplier_id)
JOIN inventory_summary i USING (product_id)
JOIN product_demand d USING (product_id)

-- Analyze the same four priority products
WHERE p.product_id IN ('P1004', 'P1008', 'P1016', 'P1012')

ORDER BY projected_coverage_days ASC;


-- =====================================================
-- KEY BUSINESS FINDINGS
--
-- 1. Mobile Essentials Co. supplies P1008, which has
--    zero available stock and no incoming inventory.
--
-- 2. Sound & Vision Supply supplies P1004, a high-revenue
--    product with only 5.54 days of inventory coverage
--    against a 28-day product lead time.
--
-- 3. Trail & Camp Wholesale supplies P1016, which has
--    3.91 days of coverage and 30 incoming units.
--
-- 4. KitchenPro Wholesale supplies P1012, which has
--    an inventory data-quality issue and 30 incoming units.
--
--
-- PROJECTED INVENTORY COVERAGE FINDINGS
--
-- 1. P1008 Phone Charger:
--    No incoming stock. Risk remains unresolved.
--
-- 2. P1004 Bluetooth Speaker:
--    Projected coverage remains 5.54 days,
--    below its 28-day product lead time.
--
-- 3. P1016 Camping Lantern:
--    Incoming 30 units increase projected coverage
--    to 33.26 days, above its 16-day lead time.
--
-- 4. P1012 Coffee Grinder:
--    Incoming 30 units could increase projected
--    coverage to 33.13 days, but inventory data
--    must be investigated first.
--
--
-- MANAGEMENT RECOMMENDATIONS
--
-- 1. Prioritize replenishment review for P1008 and P1004.
-- 2. Confirm delivery timing for P1016.
-- 3. Investigate P1012 before making stock decisions.
-- 4. Monitor supplier-related inventory exposure.
--
-- =====================================================
