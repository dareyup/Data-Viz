
# Data Dictionary

## 1. Overview

This document defines the key tables, fields, business terminology, and data-quality considerations used within the Retail Performance & Management Intelligence Dashboard.

The data dictionary provides a reference for understanding the structure and meaning of the underlying datasets and supports consistency across Power Query transformations, DAX calculations, and report development.

All datasets are synthetic and generated for this portfolio project.

## 2. Dimension Tables

### DimDate

**Purpose:** Provides calendar attributes for time-based reporting and analysis.

| Column | Description |
|---|---|
| DateKey | Integer surrogate key in YYYYMMDD format |
| Date | Calendar date |
| Year | Calendar year |
| MonthKey | Year and month identifier |
| MonthName | Calendar month name |
| Quarter | Calendar quarter |
| YearQuarter | Combined year and quarter |
| WeekdayName | Name of the weekday |
| IsWeekend | Indicates whether the date falls on a weekend |
| FiscalYear | Fiscal year, aligned with calendar year |
| DayOfYear | Sequential day number within the year |

### DimStore

**Purpose:** Contains descriptive information about individual retail stores.

| Column | Description |
|---|---|
| StoreKey | Surrogate store key |
| StoreCode | Natural store identifier |
| StoreName | Store name |
| Region | Assigned geographical region |
| State | State where the store operates |
| City | Store city |
| StoreType | Flagship, Standard or Small Format |
| StoreSizeBand | Store size classification |
| OpeningDate | Store opening date |
| StoreManager | Assigned store manager |
| SqFt | Store floor area in square feet |

### DimProduct

**Purpose:** Provides product attributes for category and product performance analysis.

| Column | Description |
|---|---|
| ProductKey | Surrogate product key |
| SKU | Natural product identifier |
| ProductName | Product description |
| Category | Main product category |
| Subcategory | Product subcategory |
| Brand | Product brand |
| Supplier | Product supplier |
| UnitCost | Reference unit cost |
| ListPrice | Reference selling price |
| ProductStatus | Active or Discontinued |
| IsDiscontinued | Boolean discontinuation indicator |
| LaunchDate | Product launch date |
| DiscontinuedDate | Product discontinuation date |

### DimCustomer

**Purpose:** Provides customer attributes for potential future customer analytics.

| Column | Description |
|---|---|
| CustomerKey | Surrogate customer key |
| CustomerID | Natural customer identifier |
| CustomerSegment | Customer segment |
| AgeGroup | Customer age classification |
| Gender | Customer gender attribute |
| LoyaltyTier | Customer loyalty classification |
| AcquisitionChannel | Customer acquisition source |
| City | Customer city |
| State | Customer state |
| JoinDate | Customer registration date |
| HasOriginalCustomerID | Indicates availability of the original customer identifier |

### DimEmployee

**Purpose:** Provides employee and organisational attributes for workforce analysis.

| Column | Description |
|---|---|
| EmployeeKey | Surrogate employee key |
| EmployeeID | Natural employee identifier |
| EmployeeName | Employee name |
| StoreKey | Current or most recent store assignment |
| Role | Employee job role |
| Department | Employee department |
| HireDate | Employment start date |
| EmploymentStatus | Current employment status |
| HasOutdatedStoreAssignment | Identifies potentially outdated store assignments |

## 3. Fact Tables

### FactSales

**Purpose:** Records individual sales transaction lines.

**Grain:** One row per product line within a transaction.

| Column | Description |
|---|---|
| SalesKey | Unique surrogate row identifier |
| TransactionID | Transaction or basket identifier |
| DateKey | Related calendar date |
| StoreKey | Related store |
| ProductKey | Related product |
| CustomerKey | Related customer, where available |
| EmployeeKey | Related employee, where available |
| Quantity | Units sold; negative values represent returns |
| UnitPrice | Transaction selling price per unit |
| GrossSales | Sales value before discounts |
| DiscountAmount | Discount applied |
| NetSales | Sales value after discounts and applicable adjustments |
| COGS | Cost of goods sold |
| GrossProfit | Gross profit from the transaction line |
| ReturnFlag | Indicates a return |
| IsReturn | Boolean return indicator |

### FactInventory

**Purpose:** Records inventory movements and stock snapshots.

**Grain:** One row per store and product at a weekly Monday snapshot.

| Column | Description |
|---|---|
| DateKey | Inventory snapshot date |
| StoreKey | Related store |
| ProductKey | Related product |
| BeginningInventory | Opening stock quantity |
| Receipts | Stock received |
| UnitsSold | Units sold during the relevant period |
| EndingInventory | Closing stock quantity |
| InventoryValue | Monetary inventory valuation |
| StockoutFlag | Indicates a stockout condition |
| IsStockout | Boolean stockout indicator |
| IsExcessCandidate | Indicates potential excess inventory |
| ReconciliationVariance | Inventory reconciliation difference |

### FactLabor

**Purpose:** Records employee working hours and associated labour costs.

**Grain:** One row per employee and date.

| Column | Description |
|---|---|
| DateKey | Related calendar date |
| StoreKey | Store where the shift was worked |
| EmployeeKey | Related employee |
| RegularHours | Standard working hours |
| OvertimeHours | Additional overtime hours |
| TotalHours | Total hours worked |
| LaborCost | Standard labour cost |
| OvertimeCost | Overtime-related cost |
| TotalLaborCost | Combined labour cost |

### FactTarget

**Purpose:** Stores monthly store-level financial and operational targets.

**Grain:** One row per store and month.

| Column | Description |
|---|---|
| MonthKey | Monthly date identifier |
| StoreKey | Related store |
| SalesTarget | Monthly sales target |
| GrossMarginTargetFilled | Monthly gross margin target, including documented imputation |
| LaborCostTarget | Monthly labour cost target |
| InventoryTarget | Monthly inventory target |

## 4. Key Business Terminology

| Term | Definition |
|---|---|
| Net Sales | Sales value after discounts and applicable adjustments |
| Gross Profit | Net sales less cost of goods sold |
| Gross Margin % | Gross profit expressed as a percentage of net sales |
| Sales Variance | Difference between actual net sales and sales target |
| Sales YoY % | Percentage change in sales compared with the equivalent prior-year period |
| Stockout | A condition where available inventory is insufficient to meet demand |
| Excess Inventory | Inventory identified as potentially higher than required |
| Labour % of Sales | Labour cost expressed as a percentage of net sales |
| Inventory Turnover | Measure of how frequently inventory is sold and replenished |
| Days of Inventory | Estimated number of days current inventory can support sales |

## 5. Data Quality Considerations

The synthetic source datasets intentionally contain data-quality issues to demonstrate realistic ETL processes.

| Data Quality Issue | Example | Treatment |
|---|---|---|
| Inconsistent capitalisation | Different text casing | Standardisation in Power Query |
| Duplicate transaction lines | Repeated sales records | Documented duplicate handling |
| Mixed date formats | Text dates and date values | Date conversion and standardisation |
| Missing customer IDs | Guest transactions | Nullable customer relationships |
| Blank product attributes | Missing descriptive fields | Documented cleaning and handling |
| Outdated employee assignments | Historical store changes | Assignment quality flag |
| Inventory discrepancies | Reconciliation differences | Retained and flagged for analysis |
| Missing gross margin targets | Incomplete monthly target values | Store-level historical average imputation |

## 6. Data Interpretation Notes

- FactSales records individual transaction lines, not individual baskets.
- Negative quantities represent returns.
- FactInventory contains weekly snapshots rather than daily records.
- FactLabor records the actual store where each shift occurred.
- FactTarget contains monthly values and must not be treated as independently recorded daily targets.
- DimCustomer is included for future analytical expansion, although customer reporting is outside the initial six-page scope.

---

**Document:** Data Dictionary

**Project:** Retail Performance & Management Intelligence Dashboard

**Status:** In Development
