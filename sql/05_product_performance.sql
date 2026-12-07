
-- =====================================================
-- Analysis 05: Product Performance & Business Prioritization
-- Project: Supply Chain & Inventory Analysis
-- =====================================================


-- 1. PRODUCT PERFORMANCE AND INVENTORY PRIORITIZATION

-- Product revenue and units sold
WITH product_sales AS (
    SELECT
        product_id,
        SUM(units_sold) AS total_units_sold,
        SUM(units_sold * unit_selling_price) AS total_revenue
    FROM sales
    GROUP BY product_id
),

-- Average daily demand over the 180-day observation period
product_demand AS (
    SELECT
        product_id,
        SUM(units_sold)::NUMERIC / 180 AS avg_daily_demand
    FROM sales
    GROUP BY product_id
),

-- Inventory position: available stock and incoming stock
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

    -- Revenue ranking using RANK()
    RANK() OVER (
        ORDER BY ps.total_revenue DESC
    ) AS revenue_rank,

    -- Sales performance
    ps.total_units_sold,
    ROUND(ps.total_revenue, 2) AS total_revenue,

    -- Average daily demand
    ROUND(d.avg_daily_demand, 2) AS average_daily_demand,

    -- Inventory position
    i.available_stock,
    i.incoming_stock,

    -- Inventory coverage
    ROUND(
        i.available_stock / NULLIF(d.avg_daily_demand, 0),
        2
    ) AS inventory_coverage_days,

    -- Product lead time
    p.lead_time_days,

    -- Inventory risk classification
    CASE
        WHEN p.product_id = 'P1012'
            THEN 'Investigate data'
        WHEN i.available_stock / NULLIF(d.avg_daily_demand, 0)
             < p.lead_time_days
            THEN 'Stockout risk'
        ELSE 'Coverage sufficient'
    END AS inventory_status

FROM products p
JOIN product_sales ps USING (product_id)
JOIN product_demand d USING (product_id)
JOIN inventory_summary i USING (product_id)

ORDER BY ps.total_revenue DESC;


-- =====================================================
-- KEY BUSINESS FINDINGS:
--
-- 1. P1005 Mechanical Keyboard generates the highest revenue
--    ($18,773.67) and has sufficient inventory coverage.
--
-- 2. P1004 Bluetooth Speaker generates $13,877.79
--    but has only 5.54 days of inventory coverage
--    against a 28-day product lead time.
--
-- 3. P1016 Camping Lantern has only 3.91 days of
--    inventory coverage, despite 30 incoming units.
--
-- 4. P1008 Phone Charger has zero available stock
--    and no incoming inventory.
--
-- 5. P1012 Coffee Grinder generates the second-highest
--    revenue, but its inventory data requires investigation.
--
-- 6. P1017 Notebook A5 has the highest unit sales
--    (244 units), but relatively low revenue ($1,331.78).
--
-- MANAGEMENT PRIORITY:
-- Investigate P1012, urgently review P1004, P1016,
-- and P1008, and monitor incoming stock delivery dates.
-- =====================================================
