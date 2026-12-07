-- =====================================================
-- 02_SALES_ANALYSIS.SQL
-- Project: Supply Chain & Inventory Analysis
-- Purpose: Analyze sales performance and revenue
-- =====================================================


-- 1. REVENUE AND UNITS SOLD BY PRODUCT

SELECT
    p.product_id,
    p.product_name,
    SUM(s.units_sold) AS total_units_sold,
    ROUND(
        SUM(s.units_sold * s.unit_selling_price),
        2
    ) AS total_revenue
FROM sales s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_revenue DESC;

-- What this query tells us:
-- - Which products generate the most revenue?
-- - How many units of each product were sold?
-- - Which products contribute most to sales?

-- Result: Mechanical Keyboard (P1005) ranked first, with revenue of $18,773.67.




-- 2. REVENUE BY PRODUCT CATEGORY

SELECT
    p.category,
    SUM(s.units_sold) AS total_units_sold,
    ROUND(
        SUM(s.units_sold * s.unit_selling_price),
        2
    ) AS total_revenue,
    ROUND(
        SUM(s.units_sold * s.unit_selling_price)
        / SUM(SUM(s.units_sold * s.unit_selling_price)) OVER () * 100,
        2
    ) AS revenue_percentage
FROM sales s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;


-- What this query tells us: Which product categories contribute the most to total revenue?

-- Finding: Electronics generated $73,372.39, or 57.60% of total revenue.




-- 3. SALES PERFORMANCE BY CHANNEL

SELECT
    sales_channel,
    COUNT(*) AS total_transactions,
    SUM(units_sold) AS total_units_sold,
    ROUND(
        SUM(units_sold * unit_selling_price),
        2
    ) AS total_revenue,
    ROUND(
        AVG(units_sold * unit_selling_price),
        2
    ) AS average_transaction_revenue
FROM sales
GROUP BY sales_channel
ORDER BY total_revenue DESC;


-- What this query tells us:
-- - Which channel generates the most revenue?
-- - How many units are sold through each channel?
-- - Which channel has the highest average transaction revenue?

-- Finding: Store generated the highest revenue at $45,058.13.


-- 4. MONTHLY SALES TRENDS

SELECT
    DATE_TRUNC('month', sale_date)::DATE AS sales_month,
    SUM(units_sold) AS total_units_sold,
    ROUND(
        SUM(units_sold * unit_selling_price),
        2
    ) AS total_revenue
FROM sales
GROUP BY sales_month
ORDER BY sales_month;


-- What this query tells us: How does revenue change from month to month?

-- Result:
-- - April: $22,913.15
-- - June: $18,955.93 (lowest month)
-- - August: $22,304.60





-- 5. MONTH-OVER-MONTH REVENUE GROWTH

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', sale_date)::DATE AS sales_month,
        SUM(units_sold * unit_selling_price) AS total_revenue
    FROM sales
    GROUP BY sales_month
),

revenue_comparison AS (
    SELECT
        sales_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY sales_month;


-- What this query tells us: 
-- Whether monthly revenue increased or decreased compared with the previous month.

-- Key SQL concepts:
-- - WITH: creates a temporary result set (CTE).
-- - LAG(): retrieves the previous month's revenue.
-- - NULLIF(): prevents division by zero.
-- - OVER(): defines the window used by the window function.




-- 6. WEIGHTED AVERAGE SELLING PRICE BY CATEGORY

SELECT
    p.category,
    ROUND(
        SUM(s.units_sold * s.unit_selling_price)
        / NULLIF(SUM(s.units_sold), 0),
        2
    ) AS average_selling_price
FROM sales s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY average_selling_price DESC;


-- Why weighted average?
-- We divide total revenue by total units sold. 
-- This accounts for how many units were sold at each price, unlike a simple average of product prices.

-- Our previous findings:
-- - Electronics: $53.83
-- - Home: $40.13
-- - Sports: $29.10
-- - Stationery: $9.94



