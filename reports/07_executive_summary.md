# Supply Chain & Inventory Analysis

## 1. Project Overview

### Business Background

Effective inventory management is essential for maintaining product availability, controlling stock levels, and minimizing potential stockouts.

This project analyzes sales, inventory, product, and supplier data to identify inventory risks, evaluate sales performance, and develop actionable business recommendations.

### Project Objectives

The main objectives are to:

1. Analyze sales performance across products, categories, and sales channels.
2. Evaluate inventory availability and stock coverage.
3. Identify products at risk of stockouts.
4. Assess supplier lead-time differences and inventory exposure.
5. Translate analytical findings into practical management recommendations.

### Dataset Overview

The project uses four datasets:

| Dataset | Records |
|---|---:|
| Products | 20 |
| Suppliers | 10 |
| Inventory (valid records) | 21 |
| Sales | 1,073 |

**Analysis tools:** Microsoft Excel, PostgreSQL, SQL, Python, NumPy, and pandas.

## 2. Key Business Findings

### 2.1 Sales Performance

- Total sales revenue reached **$127,387.56** across 1,073 transactions.
- Electronics was the largest revenue contributor, generating **$73,372.39 (57.60%)** of total revenue.
- Store was the leading sales channel, generating **$45,058.13**.
- Mechanical Keyboard was the highest-revenue product, generating **$18,773.67**.
- Notebook A5 recorded the highest sales volume at 244 units, but generated only **$1,331.78** in revenue.

### 2.2 Inventory Performance

- Three products were identified as confirmed stockout risks: P1004, P1008, and P1016.
- Bluetooth Speaker (P1004) had only **5.54 days** of inventory coverage against a 28-day product lead time.
- Phone Charger 30W (P1008) had zero available stock and no incoming inventory.
- Camping Lantern (P1016) had only **3.91 days** of current coverage against a 16-day product lead time.
- Coffee Grinder (P1012) was flagged for data investigation because of an anomalous inventory record.

### 2.3 Supplier Analysis

- All 20 products had product-specific lead times longer than their suppliers' standard lead times.
- Sound & Vision Supply had the largest difference, at **22 days**.
- TechSource Trading followed with a **14-day** difference.
- Three suppliers were associated with confirmed stockout-risk products: Mobile Essentials Co., Sound & Vision Supply, and Trail & Camp Wholesale.

These differences indicate areas for further investigation, but do not establish actual supplier delivery delays.

### 2.4 Incoming Inventory Impact

- Incoming stock could increase Camping Lantern's projected coverage from **3.91 to 33.26 days**.
- Phone Charger and Bluetooth Speaker remained below their respective lead times, even after accounting for incoming inventory.
- Coffee Grinder's projected coverage increased to **33.13 days**, but its inventory anomaly requires investigation before relying on this projection.

## 3. Data Quality Assessment

### 3.1 Data Validation Findings

The four datasets were checked for record counts, missing values, duplicate identifiers, invalid quantities, and referential integrity.

Key findings:

- No duplicate product IDs were identified.
- No duplicate supplier IDs were identified.
- No duplicate sales IDs were identified.
- All sales records matched valid product IDs.
- All products matched valid supplier IDs.
- All valid inventory records matched valid product IDs.
- Sales quantities and selling prices were positive.

### 3.2 Inventory Data Anomaly

One problematic inventory record was identified for Coffee Grinder (P1012):

- Missing warehouse information.
- Negative on-hand inventory of **-3 units**.

This record was excluded from the cleaned inventory table but retained in the staging table for investigation.

The valid Bandung inventory record for P1012 was retained.

### 3.3 Data Cleaning and Preparation

The following data preparation steps were performed:

1. Imported raw CSV files into PostgreSQL staging tables.
2. Removed currency symbols from product costs and sales prices before numeric conversion.
3. Identified and excluded the invalid P1012 inventory record from the final inventory table.
4. Preserved valid multiple-warehouse records, including both P1005 inventory records.
5. Validated relationships between products, suppliers, inventory, and sales.

### 3.4 Final Dataset Status

| Dataset | Staging records | Final records |
|---|---:|---:|
| Products | 20 | 20 |
| Suppliers | 10 | 10 |
| Inventory | 22 | 21 |
| Sales | 1,073 | 1,073 |

The cleaned datasets were used for subsequent SQL analysis, while the original problematic inventory record remained available in staging for traceability.

## 4. Management Recommendations

### 4.1 Prioritize Critical Stockout Risks

- **P1008 – Phone Charger 30W:** Prioritize replenishment because available inventory and incoming stock are both zero.
- **P1004 – Bluetooth Speaker:** Expedite replenishment review because current coverage is only 5.54 days against a 28-day product lead time.
- **P1016 – Camping Lantern:** Confirm the delivery date of the 30 incoming units. Projected coverage improves to 33.26 days if all incoming stock arrives.

### 4.2 Investigate Inventory Data Quality

- Investigate the missing warehouse and negative stock record for P1012 Coffee Grinder.
- Verify the physical inventory balance and correct the source record.
- Maintain data validation controls to prevent missing warehouse information and negative inventory quantities.

### 4.3 Improve Supplier Lead-Time Monitoring

- Review the differences between product-specific lead times and supplier standard lead times.
- Investigate the substantial differences associated with Sound & Vision Supply and TechSource Trading.
- Track purchase order dates, promised delivery dates, and actual delivery dates to measure supplier delivery performance.

### 4.4 Improve Inventory Planning

- Establish inventory monitoring based on average daily demand, available stock, and product lead times.
- Review reorder points and safety stock levels regularly.
- Monitor products with limited coverage buffers, particularly P1017 Notebook A5 and P1011 Water Bottle.
- Include confirmed incoming inventory and expected delivery dates in replenishment decisions.

### 4.5 Strengthen Sales and Product Performance Monitoring

- Monitor Electronics because it contributes 57.60% of total revenue.
- Review the pricing and commercial performance of high-volume, lower-revenue products such as Notebook A5.
- Monitor revenue and inventory risk together to ensure commercially important products remain available.

### Overall Recommendation

Management should prioritize replenishment decisions for P1008 and P1004, verify incoming inventory for P1016, investigate the P1012 data anomaly, and strengthen supplier lead-time and inventory monitoring processes.



## 5. Analytical Limitations & Assumptions

### 5.1 Average Daily Demand

- Average daily demand was calculated using total units sold divided by 180 calendar days.
- The calculation assumes a consistent observation period across all products.
- Daily demand may fluctuate, so historical averages do not guarantee future demand.

### 5.2 Inventory Coverage

- Inventory coverage was calculated as available stock divided by average daily demand.
- Available stock represents on-hand inventory minus reserved units.
- The analysis uses the inventory snapshot dated October 1, 2026.
- Inventory coverage is an estimate, not a guarantee of how long stock will last.

### 5.3 Supplier Lead Times

- Product-specific lead times and supplier standard lead times are separate fields in the source data.
- Differences between these fields do not prove that suppliers delivered late.
- Actual supplier performance cannot be measured without purchase order and delivery date records.

### 5.4 Projected Inventory Coverage

- Projected coverage assumes all incoming inventory will arrive.
- Expected delivery dates and shipment status were not available.
- Therefore, projected coverage should not be interpreted as confirmed future inventory availability.

### 5.5 Data Quality Limitations

- The anomalous P1012 inventory record was excluded from the cleaned inventory table.
- Its remaining valid inventory record was retained, but the product remains flagged for investigation.
- The analysis depends on the accuracy and completeness of the supplied datasets.

### 5.6 Financial Analysis Limitations

- Revenue was calculated using units sold multiplied by unit selling price.
- Product costs and operating expenses were not incorporated into the revenue analysis.
- Profitability, gross margin, and operating performance were therefore outside the scope of this analysis.

### Conclusion

This project demonstrates how sales, inventory, and supplier data can be combined to identify operational risks and support business decisions.

The findings provide a foundation for improving inventory visibility, replenishment planning, supplier monitoring, and sales performance analysis. Further analysis using actual delivery dates, purchase orders, and cost data would strengthen future recommendations.