
# Data Model Documentation

## 1. Design Overview

The Retail Performance & Management Intelligence Dashboard uses a dimensional data model based on a **star-schema architecture**.

The model consists of five conformed dimension tables and four fact tables, designed to support reporting across sales, profitability, inventory, workforce, and store performance.

The architecture prioritises:

- Consistent dimensional filtering across business domains.
- Single-direction filter propagation.
- Clearly defined fact table grains.
- Surrogate keys for relationships.
- Separation of transactional and snapshot-based data.
- Accurate handling of different reporting granularities.

There are no many-to-many relationships or bidirectional filter directions in the model. All relationships use single-direction filtering from dimensions to facts.

## 2. Model Architecture

### Dimension Tables

| Dimension | Rows | Primary Key | Purpose |
|---|---:|---|---|
| DimDate | 730 | DateKey | Calendar and time intelligence attributes |
| DimStore | 35 | StoreKey | Store, regional and location attributes |
| DimProduct | 2,500 | ProductKey | Product, category and supplier attributes |
| DimCustomer | 15,000 | CustomerKey | Customer segmentation and descriptive attributes |
| DimEmployee | 350 | EmployeeKey | Employee and organisational attributes |

### Fact Tables

| Fact Table | Approximate Rows | Grain | Purpose |
|---|---:|---|---|
| FactSales | 850K | Transaction product line | Sales, discounts, returns and profitability |
| FactInventory | 1M | Store + Product + weekly snapshot | Inventory movements and stock levels |
| FactLabor | 150K | Employee + Date | Workforce hours and labour costs |
| FactTarget | 840 | Store + Month | Monthly sales and operational targets |

*Row counts are approximate and based on the synthetic dataset specification.*

## 3. Dimension Table Details

### DimDate

- **Grain:** One row per calendar day, covering 1 January 2025 to 31 December 2026.
- **Primary Key:** `DateKey` (integer, YYYYMMDD).
- **Generation:** Created directly in Power Query using `List.Dates`.

Key attributes include:

- Date
- Year
- MonthKey
- MonthName
- Quarter
- YearQuarter
- WeekdayName
- IsWeekend
- FiscalYear
- DayOfYear

The table is marked as the model's official Date Table in Power BI to support time-intelligence calculations.

### DimStore

- **Grain:** One row per store.
- **Primary Key:** `StoreKey`.
- **Natural Key:** `StoreCode`.

Key attributes include:

- StoreName
- Region
- State
- City
- StoreType
- StoreSizeBand
- OpeningDate
- StoreManager
- SqFt

Supports regional and store-level reporting, including the Region → State → City → Store hierarchy.

### DimProduct

- **Grain:** One row per product.
- **Primary Key:** `ProductKey`.
- **Natural Key:** `SKU`.

Key attributes include:

- ProductName
- Category
- Subcategory
- Brand
- Supplier
- UnitCost
- ListPrice
- ProductStatus
- IsDiscontinued
- LaunchDate
- DiscontinuedDate

Supports category, subcategory and product-level analysis.

UnitCost and ListPrice are reference attributes. Actual transaction economics are recorded in FactSales.

### DimCustomer

- **Grain:** One row per customer.
- **Primary Key:** `CustomerKey`.
- **Natural Key:** `CustomerID` (nullable).

Key attributes include:

- CustomerSegment
- AgeGroup
- Gender
- LoyaltyTier
- AcquisitionChannel
- City
- State
- JoinDate
- HasOriginalCustomerID

Included to support potential future customer analytics, although customer-level reporting is outside the scope of the primary six report pages.

### DimEmployee

- **Grain:** One row per employee.
- **Primary Key:** `EmployeeKey`.
- **Natural Key:** `EmployeeID`.

Key attributes include:

- EmployeeName
- StoreKey
- Role
- Department
- HireDate
- EmploymentStatus
- HasOutdatedStoreAssignment

The StoreKey represents the employee's current or most recent store assignment.

FactLabor retains its own StoreKey for each shift, ensuring historical labour costs remain attributed to the store where the work actually occurred.

## 4. Fact Table Details

### FactSales

- **Grain:** One row per product line on an individual transaction.
- **Approximate Rows:** 850,000.
- **Primary Key:** No business primary key; SalesKey provides a unique surrogate row identifier.

Foreign keys:

- DateKey
- StoreKey
- ProductKey
- CustomerKey (nullable)
- EmployeeKey (nullable)

Key measures and attributes:

- Quantity
- UnitPrice
- GrossSales
- DiscountAmount
- NetSales
- COGS
- GrossProfit
- ReturnFlag
- IsReturn

TransactionID groups individual product lines belonging to the same basket.

### FactInventory

- **Grain:** Store + Product + Date, using weekly Monday snapshots.
- **Approximate Rows:** 1 million.

Foreign keys:

- DateKey
- StoreKey
- ProductKey

Key measures and attributes:

- BeginningInventory
- Receipts
- UnitsSold
- EndingInventory
- InventoryValue
- StockoutFlag
- IsStockout
- IsExcessCandidate
- ReconciliationVariance

Weekly snapshots were selected instead of daily inventory records to maintain a manageable dataset while preserving support for inventory performance analysis.

### FactLabor

- **Grain:** Employee + Date, representing one shift/workday record.
- **Approximate Rows:** 150,000.

Foreign keys:

- DateKey
- StoreKey
- EmployeeKey

Key measures and attributes:

- RegularHours
- OvertimeHours
- TotalHours
- LaborCost
- OvertimeCost
- TotalLaborCost

StoreKey records the location where the employee actually worked, rather than relying exclusively on their current DimEmployee assignment.

### FactTarget

- **Grain:** Store + Month.
- **Rows:** 840 (35 stores × 24 months).

Foreign keys:

- MonthKey → DimDate[MonthKey]
- StoreKey → DimStore[StoreKey]

Key measures and attributes:

- SalesTarget
- GrossMarginTargetFilled
- LaborCostTarget
- InventoryTarget

The monthly grain is intentionally preserved to reflect how targets are established and maintained.

## 5. Relationship Architecture

All relationships follow a many-to-one dimensional modelling pattern, with dimensions filtering fact tables through single-direction relationships.

| Fact Table | Dimension | Relationship Key |
|---|---|---|
| FactSales | DimDate | DateKey |
| FactSales | DimStore | StoreKey |
| FactSales | DimProduct | ProductKey |
| FactSales | DimCustomer | CustomerKey |
| FactSales | DimEmployee | EmployeeKey |
| FactInventory | DimDate | DateKey |
| FactInventory | DimStore | StoreKey |
| FactInventory | DimProduct | ProductKey |
| FactLabor | DimDate | DateKey |
| FactLabor | DimStore | StoreKey |
| FactLabor | DimEmployee | EmployeeKey |
| FactTarget | DimDate | MonthKey |
| FactTarget | DimStore | StoreKey |

All relationships are active and use single-direction filtering.

## 6. Key Modelling Decisions

### Single-Direction Filtering

Every relationship uses single-direction filtering from dimension to fact.

This avoids ambiguous filter paths and makes filter propagation more predictable across the four fact tables.

### No Fact-to-Fact Relationships

Fact tables never join directly to one another.

Sales, inventory, labour and targets are compared through shared dimensions and DAX measures rather than direct fact-to-fact relationships.

### Monthly Target Granularity

FactTarget joins DimDate through MonthKey rather than DateKey.

This reflects the monthly reporting grain and avoids incorrectly treating monthly targets as independently recorded daily values.

Daily target comparisons require an explicitly defined allocation or comparison approach.

### Weekly Inventory Snapshots

Inventory is modelled at a weekly Store × Product × Date grain.

This avoids the substantial data volume associated with a full daily inventory model while supporting stockout, inventory turnover, days of inventory and excess inventory analysis.

### Historical Employee Store Attribution

DimEmployee contains the employee's current or most recent store assignment.

FactLabor independently records StoreKey for each shift, preserving historical store attribution when employees change locations.

### Future Customer Analytics

DimCustomer is included in the semantic model to support potential future analytical requirements, although customer-level reporting is not included in the initial six-page reporting scope.

## 7. Conclusion

The dimensional architecture provides a consistent analytical foundation for multi-domain retail reporting.

By maintaining clearly defined fact grains, conformed dimensions, single-direction relationships and explicit handling of monthly and weekly data, the model supports reliable calculations and scalable reporting across business areas.

---

**Document:** Data Model Documentation

**Project:** Retail Performance & Management Intelligence Dashboard

**Status:** In Development
