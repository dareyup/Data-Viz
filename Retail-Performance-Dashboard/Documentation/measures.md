
# DAX Measure Library

## 1. Overview

The Retail Performance & Management Intelligence Dashboard contains **70 DAX measures**, organised into eight primary business domains and one optional Data Quality folder.

The measure library provides a centralised calculation layer for sales, profitability, time intelligence, targets, inventory, labour, rankings, and management exception reporting.

Measures are designed to respond dynamically to the report's filter context, including:

- Date selections and reporting periods.
- Regional and store filters.
- Product and category selections.
- Drillthrough filters.
- Row-Level Security restrictions.

The library follows a reusable measure design approach, with foundational calculations referenced by higher-level business metrics.

## 2. Measure Organisation

| Display Folder | Number of Measures | Business Purpose |
|---|---:|---|
| Sales | 11 | Revenue and transaction analysis |
| Profitability | 3 | Gross profit and margin analysis |
| Time Intelligence | 8 | Period comparisons and sales trends |
| Targets & Variance | 9 | Target achievement and financial variance |
| Inventory | 14 | Stock levels and inventory exceptions |
| Labor | 10 | Workforce costs and efficiency |
| Ranking & Contribution | 6 | Comparative performance and contribution |
| Management Status | 6 | Dynamic operational exception indicators |
| Data Quality | 3 | Data validation and quality monitoring |
| **Total** | **70** | **Complete measure library** |

## 3. Sales Measures

**Display Folder:** Sales

Sales measures provide visibility into revenue generation, transaction activity, discounts, and product returns.

| Measure | Business Purpose |
|---|---|
| Gross Sales | Total extended sales value before discounts and returns netting |
| Discount Amount | Total monetary discounts applied |
| Net Sales | Headline revenue measure after discounts and applicable returns |
| Sales | Alias of Net Sales for reporting flexibility |
| Units Sold | Net units sold after accounting for returns |
| Gross Units Sold | Units sold before returns are deducted |
| Return Units | Total units returned, displayed as a positive value |
| Return Rate % | Returned units as a percentage of gross units sold |
| Transactions | Distinct transaction or basket count |
| Average Transaction Value | Net sales divided by distinct transactions |
| Average Selling Price | Net sales divided by net units sold |

**Key design decision:** Transactions uses DISTINCTCOUNT(TransactionID), rather than counting sales lines. This prevents baskets containing multiple product lines from being counted as multiple transactions.

Return calculations distinguish between gross demand and net units sold, allowing returns to be analysed independently.

## 4. Profitability Measures

**Display Folder:** Profitability

Profitability measures evaluate the financial performance of stores, products, and categories.

| Measure | Business Purpose |
|---|---|
| COGS | Total cost of goods sold |
| Gross Profit | Gross profit generated from sales |
| Gross Margin % | Gross profit expressed as a percentage of net sales |

**Key calculation:**

Gross Margin % = Gross Profit / Net Sales

Gross Margin % is a central profitability KPI used throughout the executive and product performance reporting.

## 5. Time Intelligence Measures

**Display Folder:** Time Intelligence

These measures support historical comparisons, period-based reporting, and trend analysis.

| Measure | Business Purpose |
|---|---|
| Sales LY | Net sales for the equivalent prior-year period |
| Sales YoY | Absolute change in sales compared with the prior year |
| Sales YoY % | Percentage change in sales year over year |
| Sales YTD | Year-to-date net sales |
| Sales MTD | Month-to-date net sales |
| Prior Period Sales | Sales for the immediately preceding comparable date range |
| Rolling 13 Week Sales | Trailing 13-week sales performance |
| Sales PY Same Period % | Convenience alias for Sales YoY % |

**Key design decisions:**

- SAMEPERIODLASTYEAR supports equivalent prior-year comparisons.
- TOTALYTD and TOTALMTD provide cumulative reporting.
- Prior Period Sales dynamically calculates the preceding comparable date range.
- Rolling 13 Week Sales provides a trailing retail reporting window.

DimDate is marked as the official Power BI Date Table to support time-intelligence calculations.

## 6. Targets & Variance Measures

**Display Folder:** Targets & Variance

These measures compare actual business performance against financial and operational expectations.

| Measure | Business Purpose |
|---|---|
| Sales Target | Applicable sales target |
| Gross Margin Target | Applicable gross margin target |
| Labor Cost Target | Applicable labour cost target |
| Inventory Target | Applicable inventory target |
| Sales Variance | Difference between net sales and sales target |
| Sales Variance % | Percentage difference between actual sales and target |
| Target Achievement % | Actual net sales as a percentage of sales target |
| Gross Margin Variance | Difference between actual and target gross margin |
| Labor Cost Variance | Difference between actual labour cost and target |

**Key calculation:**

Target Achievement % = Net Sales / Sales Target

**Important modelling consideration:**

FactTarget is recorded at Store + Month grain, whereas FactSales is recorded at transaction-line grain.

The target measures therefore require careful interpretation at daily granularity. The monthly target must not be treated as a separately allocated daily target or summed repeatedly across individual days.

## 7. Inventory Measures

**Display Folder:** Inventory

Inventory measures support stock monitoring, availability analysis, inventory valuation, and operational exception reporting.

| Measure | Business Purpose |
|---|---|
| Beginning Inventory | Opening inventory quantity |
| Receipts | Inventory received |
| Ending Inventory | Recorded closing inventory |
| Ending Inventory (Latest) | Inventory quantity at the latest snapshot date in context |
| Inventory Value | Recorded inventory valuation |
| Inventory Value (Latest) | Monetary inventory value at the latest snapshot date |
| Stockout Weeks | Number of weekly inventory snapshots flagged as stockouts |
| Total Inventory Snapshots | Number of inventory snapshot records |
| Stockout Rate | Proportion of inventory snapshots experiencing stockouts |
| Average Daily Sales (Units) | Gross units sold divided by days in the selected date context |
| Days of Inventory | Estimated days of inventory coverage at the average daily sales rate |
| Inventory Turnover | COGS relative to average inventory value |
| Excess Inventory Units | Inventory units associated with excess-stock candidates |
| Excess Inventory Value | Monetary value associated with excess-stock candidates |

**Key design decisions:**

### Inventory Snapshot Handling

FactInventory uses weekly Monday snapshots rather than daily inventory records.

A distinction is maintained between:

- Ending Inventory: Aggregates recorded inventory snapshots.
- Ending Inventory (Latest): Returns inventory at the latest snapshot date in the selected context.

For cards and other visuals representing a current inventory position, the latest-snapshot measure is used to avoid summing multiple weekly balances.

### Stockout Analysis

Stockout Weeks counts Store × Product × Week snapshot records flagged as stockouts.

Because the dataset uses weekly snapshots, this measure represents stockout weeks rather than actual stockout days.

### Days of Inventory

Days of Inventory estimates how long current stock would last using average daily gross unit sales.

This provides a practical indicator of potential stock availability risks.

### Inventory Turnover

Inventory Turnover compares cost of goods sold against average inventory value, providing an indication of inventory movement relative to stock held.

## 8. Labour Measures

**Display Folder:** Labor

Labour measures support workforce cost monitoring, scheduling analysis, and operational efficiency reporting.

| Measure | Business Purpose |
|---|---|
| Labor Cost | Standard labour expenditure |
| Overtime Cost | Overtime-related expenditure |
| Total Labor Cost | Combined labour expenditure |
| Labor Hours | Regular working hours |
| Overtime Hours | Additional overtime hours |
| Total Labor Hours | Combined regular and overtime hours |
| Labor % Sales | Labour cost as a percentage of net sales |
| Sales per Labor Hour | Net sales generated per labour hour |
| Overtime % | Overtime hours as a percentage of total hours |
| Labor Cost per Transaction | Labour cost divided by transaction count |

**Key performance indicators:**

- Labor % Sales evaluates workforce expenditure relative to revenue.
- Sales per Labor Hour measures sales productivity.
- Overtime % helps identify potential scheduling inefficiencies.
- Labor Cost per Transaction provides another perspective on workforce cost efficiency.

## 9. Ranking & Contribution Measures

**Display Folder:** Ranking & Contribution

These measures enable comparative performance analysis across stores, products, and categories.

| Measure | Business Purpose |
|---|---|
| Store Rank | Ranks stores by net sales |
| Product Rank | Ranks products by net sales |
| Category Rank | Ranks product categories by net sales |
| Dynamic Top N | Supports configurable ranking filters |
| Sales Contribution % | Measures sales contribution relative to the selected comparison population |
| Profit Contribution % | Measures gross profit contribution relative to the selected comparison population |

**Key design decisions:**

RANKX is used with ALLSELECTED to support ranking within the selected reporting context.

Dynamic Top N uses a What-If parameter named Top N Slicer, allowing users to select the number of ranked items to display.

The default selection is 10, with a configurable range of 3–20.

The measure currently uses Store Rank and can be adapted to Product Rank for product-level ranking.

## 10. Management Status Measures

**Display Folder:** Management Status

These measures identify stores and operational areas requiring management attention.

Rather than relying on static calculated columns, status indicators are implemented as dynamic DAX measures.

They respond to the active filter context and can be reused across multiple report pages.

| Measure | Business Purpose |
|---|---|
| Store Status | Composite store performance classification |
| Inventory Status | Identifies inventory conditions requiring attention |
| Labor Status | Classifies labour efficiency and cost conditions |
| Is Store Below Target | Boolean-style helper identifying stores below target |
| Attention Flag Count | Counts the number of management exception categories affecting a store |
| Management Status Logic | Implemented through the three domain status measures above |

### Store Status

Uses a composite set of business conditions:

- Critical: Target achievement below 85% or gross margin variance below -3 percentage points.
- Watch: Target achievement below 95% or labour percentage above 16%.
- Excess: Target achievement at or above 105%.
- Healthy: No other defined condition applies.

### Inventory Status

Uses inventory coverage and stockout conditions:

- Critical: A stockout has occurred and days of inventory are below 7.
- Watch: Days of inventory are below 14.
- Excess: Days of inventory exceed 60.
- Healthy: No other defined condition applies.

### Labor Status

Uses labour cost as a percentage of sales and overtime percentage:

- Critical: Labour percentage exceeds 18% or overtime exceeds 12%.
- Watch: Labour percentage exceeds 14% or overtime exceeds 8%.
- Excess: Labour percentage is below 9%.
- Healthy: No other defined condition applies.

### Attention Flag Count

Consolidates five exception categories:

1. Sales performance below target.
2. Inventory stockouts.
3. Potential excess inventory.
4. High labour cost relative to sales.
5. Declining gross margin.

The measure provides a sortable severity indicator for the Management Attention table.

**Key design decision:** SWITCH(TRUE()) is used to evaluate status conditions in priority order, allowing the same business logic to be reused across report pages.

## 11. Data Quality Measures

**Display Folder:** Data Quality

These measures support validation and monitoring of intentionally introduced data-quality issues.

They can be used on an optional Data Quality report page.

| Measure | Business Purpose |
|---|---|
| DQ Duplicate Sales Rows | Checks duplicate sales row identifiers |
| DQ Guest Sales % | Measures the proportion of transactions associated with guest customers |
| DQ Inventory Reconciliation Exceptions | Counts inventory records with non-zero reconciliation variance |

These measures provide visibility into selected data-quality conditions and support the wider ETL validation process.

## 12. DAX Design Principles

The measure library follows several core design principles.

### Reusable Base Measures

Foundational measures such as Net Sales, Gross Profit, and Total Labor Cost are reused in higher-level calculations.

This reduces duplicated logic and supports consistent business definitions.

### Dynamic Filter Context

Context-dependent business logic is implemented using measures rather than static calculated columns wherever appropriate.

This allows KPIs and status indicators to respond to slicers, drillthrough, and regional security filters.

### Explicit Aggregation Behaviour

Different fact table grains require different aggregation approaches.

Examples include:

- DISTINCTCOUNT for transaction counts.
- SUM for transactional sales values.
- Latest-snapshot calculations for inventory balances.
- Monthly aggregation for financial targets.
- Ratio calculations using DIVIDE to handle zero denominators safely.

### Time Intelligence

Time-based calculations use the dedicated DimDate table and built-in DAX time-intelligence functions where appropriate.

### Exception Reporting

Management status measures centralise business thresholds so the same definitions can be reused across tables, matrices, conditional formatting, and KPI reporting.

## 13. Important Calculation Considerations

The following considerations should be maintained when extending the measure library:

- Net Sales and Units Sold include the effects of returns.
- Average Selling Price uses net sales divided by net units sold.
- Sales Target is monthly and must not be interpreted as an allocated daily target.
- Inventory snapshot measures must distinguish cumulative records from point-in-time balances.
- Stockout Weeks represents weekly snapshot records, not calendar days.
- Rolling 13 Week Sales uses the last date in the current filter context.
- Dynamic Top N currently uses Store Rank by default.
- Contribution measures use ALLSELECTED and should be validated against the intended comparison population.
- Management status thresholds should be reviewed and approved as business rules before production deployment.

## 14. Conclusion

The DAX measure library provides the analytical foundation for the reporting solution.

By organising 70 measures into defined business domains, the model supports reusable calculations, consistent KPI definitions, dynamic management indicators, and more maintainable report development.

The library demonstrates the use of foundational measures, time intelligence, filter-context-aware calculations, ranking, snapshot-based analysis, and exception-driven business logic.

---

**Document:** DAX Measures Documentation

**Project:** Retail Performance & Management Intelligence Dashboard

**Measure Count:** 70

**Status:** In Development
