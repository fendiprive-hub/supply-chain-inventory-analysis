# Supply Chain & Inventory Analysis

## Project Overview

This project analyzes sales performance, inventory levels, product demand, and supplier lead times to identify inventory risks and support data-driven business decisions.

The analysis uses Excel and PostgreSQL to transform raw data into actionable business insights.

## Business Objectives

- Analyze sales revenue and product performance.
- Identify inventory shortages and potential stockout risks.
- Evaluate inventory coverage against product lead times.
- Examine supplier lead-time differences.
- Assess whether incoming inventory can resolve stock risks.
- Provide actionable recommendations for inventory management.

## Tools & Technologies

- **Microsoft Excel:** Data cleaning, analysis, PivotTables, and reporting.
- **PostgreSQL:** Data validation, SQL analysis, CTEs, window functions, and business insights.
- **DBeaver:** Database management and SQL execution.
- **Git & GitHub:** Version control and project documentation.

## Project Structure

```text
supply-chain-inventory-analysis/
│
├── data/
│   └── raw/
│       ├── Products.csv
│       ├── Suppliers.csv
│       ├── Inventory.csv
│       └── Sales.csv
│
├── excel/
│   └── Supply_Chain_Inventory_Analysis.xlsx
│
├── sql/
│   ├── 01_data_validation.sql
│   ├── 02_sales_analysis.sql
│   ├── 03_inventory_analysis.sql
│   ├── 04_supplier_analysis.sql
│   ├── 05_product_performance.sql
│   └── 06_supplier_inventory_risk.sql
│
├── reports/
│   └── 07_executive_summary.md
│
└── README.md
```

## Key Findings

- Total sales revenue reached **$127,387.56** across 1,073 sales records.
- Electronics generated the largest revenue contribution at **57.60%**.
- P1005 Mechanical Keyboard was the highest-revenue product.
- P1004 Bluetooth Speaker, P1008 Phone Charger, and P1016 Camping Lantern were identified as inventory stockout risks.
- P1012 Coffee Grinder required further investigation due to an inventory data-quality issue.
- Incoming inventory could improve P1016's projected coverage, subject to delivery confirmation.

## Business Recommendations

- Prioritize replenishment reviews for products with insufficient inventory coverage.
- Confirm delivery dates for incoming stock.
- Investigate inventory data inconsistencies before making replenishment decisions.
- Monitor product demand and supplier lead times to improve inventory planning.

## Analytical Limitations

- Average daily demand is estimated using total units sold over a 180-day observation period.
- Inventory coverage is an estimate based on the available inventory snapshot.
- Projected coverage assumes all incoming inventory arrives.
- Product lead times and supplier standard lead times are separate source fields; actual supplier delivery performance cannot be established without purchase order and delivery dates.
- Revenue analysis does not represent profitability because product costs and operating expenses are outside the project scope.

## Detailed Report

See [`reports/07_executive_summary.md`](reports/07_executive_summary.md) for the complete analysis, findings, assumptions, and management recommendations.