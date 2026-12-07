-- =====================================================
-- 03_INVENTORY_ANALYSIS.SQL
-- Project: Supply Chain & Inventory Analysis
-- Purpose: Analyze inventory levels and stockout risks
-- =====================================================


-- 1. AVAILABLE INVENTORY BY PRODUCT

SELECT
    p.product_id,
    p.product_name,
    SUM(i.on_hand_units) AS total_on_hand,
    SUM(i.reserved_units) AS total_reserved,
    SUM(i.on_hand_units - i.reserved_units) AS available_stock,
    SUM(i.on_order_units) AS incoming_stock
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY available_stock ASC;



-- Key concept: We calculate available stock as:
-- Available Stock = On-hand Units - Reserved Units

-- We aggregate across warehouses so products such as P1005 are counted correctly.



-- 2. AVERAGE DAILY DEMAND BY PRODUCT

SELECT
    p.product_id,
    p.product_name,
    SUM(s.units_sold) AS total_units_sold,
    ROUND(
        SUM(s.units_sold)::NUMERIC / 180,
        2
    ) AS average_daily_demand
FROM sales s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY average_daily_demand DESC;


-- Key concept:
-- Average Daily Demand = Total Units Sold / 180

-- We use 180 calendar days because our sales observation period is approximately six months.
-- This metric helps us estimate how quickly each product's inventory is being consumed.


-- 3. INVENTORY COVERAGE IN DAYS

WITH product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

inventory_summary AS (
    SELECT
        product_id,
        SUM(on_hand_units - reserved_units) AS available_stock
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    i.available_stock,
    ROUND(d.avg_daily_demand, 2) AS average_daily_demand,
    ROUND(
        i.available_stock / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS inventory_coverage_days
FROM products p
JOIN inventory_summary i
    ON p.product_id = i.product_id
JOIN product_demand d
    ON p.product_id = d.product_id
ORDER BY inventory_coverage_days ASC;


-- Key concept:
-- Inventory Coverage = Available Stock / Average Daily Demand

-- This estimates how many days the current available inventory can support demand.
-- Finding: P1004 had only 5.54 days of coverage.




-- 4. IDENTIFY STOCKOUT RISKS
-- This is where we turn inventory numbers into a business decision.
-- Compare inventory coverage against product lead time:

WITH product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

inventory_summary AS (
    SELECT
        product_id,
        SUM(on_hand_units - reserved_units) AS available_stock
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    i.available_stock,
    p.lead_time_days,
    ROUND(
        i.available_stock / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS coverage_days,
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN i.available_stock / NULLIF(d.avg_daily_demand, 0)
             < p.lead_time_days
            THEN 'Stockout risk'
        ELSE 'Sufficient coverage'
    END AS inventory_status
FROM products p
JOIN inventory_summary i
    ON p.product_id = i.product_id
JOIN product_demand d
    ON p.product_id = d.product_id
ORDER BY coverage_days ASC;



-- Business logic:
-- - Coverage below lead time → potential stockout risk.
-- - Coverage above lead time → sufficient estimated coverage.
-- - P1012 → investigate data separately because of its inventory anomaly.

-- Our confirmed stockout risks are P1004, P1008 and P1016.





-- 5. REORDER POINT ANALYSIS
-- Identify products whose available inventory is at or below their reorder point.

WITH inventory_summary AS (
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
    i.available_stock,
    i.incoming_stock,
    p.reorder_point,
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN i.available_stock <= p.reorder_point
            THEN 'Replenishment review'
        ELSE 'Sufficient stock'
    END AS replenishment_status
FROM products p
JOIN inventory_summary i
    ON p.product_id = i.product_id
ORDER BY i.available_stock ASC;



-- Important distinction:
-- - Reorder point analysis identifies products needing replenishment review.
-- - Stockout risk analysis compares coverage days against supplier lead time.

-- These answer different business questions, so we keep both.




-- 6. PROJECTED INVENTORY COVERAGE
-- How much coverage we could have if all incoming inventory arrives.
-- Assumes all incoming stock arrives:

WITH product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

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
    i.available_stock,
    i.incoming_stock,
    ROUND(
        (i.available_stock + i.incoming_stock)
        / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS projected_coverage_days,
    p.lead_time_days,
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN (i.available_stock + i.incoming_stock)
             / NULLIF(d.avg_daily_demand, 0) < p.lead_time_days
            THEN 'Risk remains'
        ELSE 'Projected coverage sufficient'
    END AS projected_status
FROM products p
JOIN inventory_summary i
    ON p.product_id = i.product_id
JOIN product_demand d
    ON p.product_id = d.product_id
ORDER BY projected_coverage_days ASC;



-- Key business insight:
-- - P1008: 0 projected coverage days — risk remains.
-- - P1004: 5.54 days — risk remains.
-- - P1016: 33.26 days — projected coverage sufficient, assuming incoming stock arrives.
-- - P1012: remains under investigation.





