
# Business Requirements Document

## 1. Business Problem

A specialty retail organisation operates 35 stores across five U.S. regions. Sales, Finance, Inventory, and Store Operations each maintain separate spreadsheets, including nightly POS exports, manually updated inventory records, labour scheduling exports, and Finance-owned sales target workbooks.

These sources are not regularly reconciled, resulting in fragmented reporting and delayed operational decision-making.

The key business challenges are:

- **Limited regional visibility:** Regional Managers cannot easily determine whether their region is meeting performance expectations without waiting for manually assembled monthly reports.
- **Reactive inventory management:** Stockouts and excess inventory are often identified only after customer complaints, lost sales, or inventory write-downs.
- **Delayed labour cost monitoring:** Labour overruns are frequently identified at month-end, after additional costs have already been incurred.
- **Fragmented reporting:** Sales, Finance, and Operations lack a shared and trusted source of truth for business performance.

The business requires a centralised Power BI reporting solution that consolidates these four data sources into a single analytical model.

The solution must provide self-service reporting for corporate stakeholders and Regional Managers, enabling timely performance monitoring, operational oversight, and data-driven decision-making.

## 2. Stakeholder Requirements

The solution must support five stakeholder groups, each with distinct reporting requirements.

| Stakeholder | Primary Requirements |
|---|---|
| VP of Operations | Company-wide performance visibility and rapid identification of underperforming stores |
| Finance Director | Sales-to-target tracking, gross margin analysis, and reliable financial reporting |
| Regional Managers (5) | Regional and store-level performance visibility, restricted to their assigned region |
| Inventory Manager | Stockout monitoring, excess inventory identification, and inventory valuation |
| HR / Workforce Manager | Labour cost efficiency, overtime exposure, and staffing-to-sales alignment |

### Stakeholder Access Requirements

Corporate stakeholders require unrestricted access to all regions.

Regional Managers must only access stores and associated performance data within their assigned region.

These restrictions must apply consistently across report pages, drillthrough functionality, and supporting tooltip pages.

## 3. Business Questions

The reporting solution must answer the following 12 business questions.

| # | Business Question | Reporting Requirement |
|---|---|---|
| 1 | How are total sales performing? | Net Sales, Gross Sales, and sales trends |
| 2 | Are we meeting sales targets? | Sales Target, Target Achievement %, and Sales Variance |
| 3 | How does performance compare with the prior year? | Sales YoY and Sales YoY % |
| 4 | Which regions are driving performance? | Regional sales and profitability comparisons |
| 5 | Which stores are underperforming? | Store rankings, target achievement, and management status |
| 6 | Which products and categories are driving revenue? | Product and category sales rankings |
| 7 | Which products are driving gross profit? | Product-level Gross Profit and Gross Margin % |
| 8 | Where are inventory stockouts occurring? | Stockout Rate and inventory exception reporting |
| 9 | Where is excess inventory accumulating? | Excess Inventory, inventory value, and Days of Inventory |
| 10 | How efficiently are stores using labour? | Labour % Sales and Sales per Labour Hour |
| 11 | Which stores have unusually high labour costs relative to sales? | Labour cost comparisons, overtime exposure, and exception flags |
| 12 | What operational issues require management attention right now? | Consolidated management exception reporting |

These questions form the foundation for the semantic model, DAX measure library, and six-page report design.

Every primary report visual should contribute to answering at least one of these questions.

## 4. KPI Requirements

The solution must provide a reusable library of DAX measures covering the key financial and operational performance indicators.

Measures must respond dynamically to report filters, slicers, date selections, and drillthrough context rather than relying on hard-coded visual calculations.

### Sales Performance

- Net Sales
- Gross Sales
- Units Sold
- Transactions
- Average Transaction Value
- Sales YoY
- Sales YoY %
- Sales YTD
- Sales MTD

### Profitability

- Gross Profit
- Gross Margin %
- COGS
- Gross Margin Variance

### Sales Targets

- Sales Target
- Sales Variance
- Sales Variance %
- Target Achievement %

### Inventory Management

- Inventory Value
- Inventory Value (Latest)
- Stockout Rate
- Days of Inventory
- Inventory Turnover
- Excess Inventory Units
- Excess Inventory Value

### Labour Efficiency

- Total Labor Cost
- Labor % Sales
- Sales per Labor Hour
- Overtime %
- Labor Cost per Transaction

### Management Status

- Store Status
- Inventory Status
- Labor Status
- Attention Flag Count

Full measure definitions and DAX implementations are maintained separately in `03_DAX/measures.dax`.

## 5. Security Requirements

The solution must implement Row-Level Security (RLS) at the semantic model level.

### Regional Access

Each Regional Manager must only be able to access data associated with their assigned region.

This restriction must apply across:

- Executive Overview
- Store Performance
- Product Performance
- Inventory Exceptions
- Labor Performance
- Store Detail drillthrough
- Supporting tooltip pages

Regional restrictions must not be bypassable through slicers, visual interactions, drillthrough navigation, or changes to report filters.

### Corporate Access

The following stakeholders require unrestricted access to all five regions:

- VP of Operations
- Finance Director
- Inventory Manager
- HR / Workforce Manager

### Security Implementation

A dynamic RLS role will use `USERPRINCIPALNAME()` and a mapping table named `SecurityRegionMap` to determine the region associated with each Regional Manager.

Filtering will be applied to `DimStore`, allowing the existing single-direction relationships to propagate regional restrictions to the relevant fact tables.

Security must be implemented centrally rather than distributing separate report copies to individual regions.

Full implementation details are documented in `04_Model/rls.md`.

## 6. Functional Requirements

### 6.1 Semantic Model

The solution must use a star-schema semantic model consolidating four business domains:

- Sales
- Inventory
- Labour
- Targets

These fact tables must connect through shared dimensions:

- DimDate
- DimStore
- DimProduct
- DimCustomer
- DimEmployee

Relationships must use appropriate surrogate keys and maintain predictable filter propagation.

### 6.2 Report Pages

The report must contain six primary pages.

| Page | Name | Primary Purpose |
|---|---|---|
| 1 | Executive Overview | Company-wide performance monitoring and management attention |
| 2 | Store Performance | Regional and store-level performance comparisons |
| 3 | Product Performance | Product and category revenue and profitability analysis |
| 4 | Inventory Exceptions | Stockout and excess inventory identification |
| 5 | Labor Performance | Labour cost efficiency and overtime monitoring |
| 6 | Store Detail | Detailed operational and financial analysis of an individual store |

Supporting drillthrough and tooltip functionality must provide additional context without unnecessarily duplicating information across the primary report pages.

The detailed page layouts and visual specifications are documented in `05_Report/report_blueprint.md`.

### 6.3 Time Intelligence

The reporting solution must support:

- Year-to-date (YTD) calculations.
- Month-to-date (MTD) calculations.
- Year-over-year comparisons.
- Rolling trailing-period analysis.

Time intelligence must use the shared DimDate table.

### 6.4 Exception-Based Reporting

The report must identify operational problems proactively rather than requiring stakeholders to manually investigate numerous individual KPIs.

A centralised Management Attention view must highlight stores requiring investigation based on relevant sales, profitability, inventory, and labour indicators.

Status measures must respond dynamically to the current reporting context.

### 6.5 Dynamic Product Ranking

The Product Performance page must support field-parameter-driven ranking views.

A single visual should be capable of displaying different product performance perspectives without requiring multiple duplicated charts.

## 7. Non-Functional Requirements

### 7.1 Performance

Report pages should render interactively and respond to slicers and filters at the expected dataset volumes using standard Power BI Desktop hardware.

The model should avoid unnecessary calculations and inefficient relationship configurations that could negatively affect report responsiveness.

### 7.2 Data Integrity

All documented data-quality issues present in the original source extracts must be addressed through Power Query transformations or explicitly flagged in the semantic model.

Data-quality issues must not be silently discarded.

### 7.3 Maintainability

The solution must follow a consistent and documented development structure.

Requirements include:

- DAX measures organised into logical business domains.
- Inline comments explaining measure purpose and calculation logic.
- Power Query transformations organised into SOURCE → STAGING → CLEAN → MODEL layers.
- Documented relationships and modelling decisions.
- Clearly defined data-quality handling procedures.
- Reproducible synthetic data generation.

### 7.4 Security

Security must be enforced at the semantic model level using Row-Level Security rather than relying on report-level filters or separate regional report copies.

## 8. Assumptions

The following assumptions were established during requirements gathering and influence the design of the data model and reporting solution.

| Area | Assumption |
|---|---|
| Fiscal Calendar | Fiscal year is equivalent to calendar year. There is no fiscal-year offset. |
| Inventory Grain | Inventory is recorded using weekly snapshots rather than daily snapshots. |
| Guest Transactions | Sales without a captured CustomerKey represent legitimate walk-in transactions and are not treated as data errors. |
| Employee Store Assignment | DimEmployee reflects the employee's most recent known store assignment. |
| Labour Attribution | FactLabor StoreKey represents the actual store where the shift was worked and is authoritative for labour reporting. |
| Sales Targets | Sales targets are maintained at Store × Month grain rather than daily grain. |
| Data Source | All source data is synthetic and generated specifically for this portfolio project. |

These assumptions are documented in greater detail in `04_Model/data_model.md` and `06_Documentation/data_dictionary.md`.

## 9. Out of Scope — Phase 1

The following capabilities are intentionally excluded from the initial delivery.

### Customer Analytics

Customer segmentation, loyalty-program reporting, customer lifetime value, and customer-level dashboards are outside the initial scope.

DimCustomer remains part of the semantic model to support potential future analytical requirements.

### E-Commerce Reporting

The solution models physical retail transactions only.

Online sales, e-commerce channels, and omnichannel performance are excluded.

### Predictive Analytics

Forecasting models, predictive algorithms, and automated AI-generated business narratives are not included.

The initial solution focuses on descriptive and diagnostic business intelligence.

### Supply Chain Integration

Purchase orders, supplier ordering workflows, and upstream supply-chain processes are outside the scope of the reporting solution.

The Receipts field in FactInventory represents received units rather than a full purchase-order integration.

### Mobile Reporting

Dedicated mobile-optimised report layouts are excluded from Phase 1.

This may be considered as a future enhancement.

## 10. Requirements Traceability

The following table links the original business questions to their primary report pages and supporting analytical capabilities.

| Business Question | Primary Report Page | Supporting Measures / Visuals |
|---|---|---|
| Total sales performance | Executive Overview | Net Sales, Gross Sales, sales trend |
| Sales target achievement | Executive Overview | Sales Target, Target Achievement % |
| Prior-year comparison | Executive Overview | Sales YoY, Sales YoY % |
| Regional performance | Store Performance | Regional comparisons, Net Sales |
| Underperforming stores | Store Performance | Store Rank, Store Status |
| Revenue-driving products | Product Performance | Product Rank, Category Rank |
| Gross profit by product | Product Performance | Gross Profit, Gross Margin % |
| Inventory stockouts | Inventory Exceptions | Stockout Rate, Inventory Status |
| Excess inventory | Inventory Exceptions | Excess Inventory Value, Days of Inventory |
| Labour efficiency | Labor Performance | Labor % Sales, Sales per Labor Hour |
| High labour costs | Labor Performance | Total Labor Cost, Overtime %, Labor Status |
| Immediate management attention | Executive Overview | Management Attention table, Attention Flag Count |

The Store Detail page provides additional drillthrough analysis supporting store-level investigation across sales, profitability, inventory, and labour.

## 11. Acceptance Criteria

The solution will be considered functionally complete when the following conditions have been met.

### Data & Semantic Model

- All four fact tables load successfully.
- All five conformed dimensions load successfully.
- Relationships follow the documented star-schema design.
- Data-quality issues are handled or explicitly flagged.
- Core DAX measures reconcile against validated source-data totals.

### Reporting

- All six primary report pages are implemented.
- Each of the 12 business questions is addressed.
- KPI calculations respond correctly to report filters.
- Time-intelligence calculations produce valid comparisons.
- Management Attention highlights stores requiring investigation.
- Product ranking functionality responds to the selected ranking perspective.
- Store Detail drillthrough correctly filters to the selected store.
- Supporting tooltip and navigation functionality works as intended.

### Security

- Regional Managers only see their assigned regional data.
- Corporate stakeholders retain unrestricted access.
- RLS restrictions apply across all report pages and drillthrough functionality.
- Unmapped regional users fail closed and receive no store data.

### Documentation & Maintainability

- Data model documentation is complete.
- DAX measure definitions are documented.
- RLS implementation is documented.
- Data-quality and validation procedures are documented.
- Requirements and report design are traceable to the original business questions.

---

**Document:** Business Requirements Document

**Project:** Retail Performance & Management Intelligence Dashboard

**Reporting Scope:** Six primary Power BI report pages

**Data Scope:** 35 stores across five U.S. regions

**Status:** Requirements Defined
