# Retail Performance & Management Intelligence Dashboard

**End-to-End Business Intelligence | Microsoft Power BI | DAX | Power Query | Data Modelling**

## Download the Report

[Download the Power BI file (.pbix)](https://github.com/dareyup/Data-Viz/releases/download/store-sales-v1.0/StoreSalesProj.pbix)

---

## Project Overview

An end-to-end Business Intelligence solution developed to address fragmented retail reporting, improve operational visibility, and support data-driven decision-making across a multi-store retail organisation.

The project simulates a real-world BI engagement, bringing together sales, finance, inventory, and workforce data into a unified Power BI semantic model and interactive management reporting solution.

The solution demonstrates the full BI development lifecycle, including requirements gathering, data architecture, synthetic data generation, ETL development, dimensional modelling, DAX measure development, row-level security, report design, and validation.

**Project Context:** A fictional specialty retailer operating 35 stores across five U.S. regions. All datasets are synthetic and created exclusively for this portfolio project.

---

## Business Problem

The organisation's Sales, Finance, Inventory, and Operations departments maintained separate reporting processes and disconnected spreadsheets.

These included:

- Nightly point-of-sale exports.
- Manually maintained inventory records.
- Workforce and labour scheduling exports.
- Finance-owned sales target workbooks.

The absence of a centralised source of truth meant regional performance reporting relied on manually reconciling multiple files each month.

Consequently, management lacked timely visibility into:

- Stores underperforming against sales targets.
- Declining sales and profitability.
- Inventory shortages and excess stock.
- Increasing labour costs.
- Regional and product-level performance.

**The objective:** Develop a centralised BI solution that provides consistent reporting, identifies operational exceptions, and enables management to investigate performance at both regional and individual store levels.

---

## Project Objectives

1. Consolidate multiple operational datasets into a unified analytical model.
2. Establish consistent business definitions and reusable KPIs.
3. Automate data cleaning and transformation using Power Query.
4. Develop a dimensional data model suitable for multi-domain reporting.
5. Build a reusable DAX measure library covering key business metrics.
6. Implement dynamic row-level security for regional access.
7. Develop interactive dashboards aligned with stakeholder requirements.
8. Validate data quality, calculations, relationships, and reporting behaviour.

---

## Tools & Technologies

| Technology | Application |
|---|---|
| Microsoft Power BI | Data modelling and interactive reporting |
| Power Query (M) | Data extraction, cleaning and transformation |
| DAX | KPI development and analytical calculations |
| Dimensional Modelling | Star schema and fact/dimension architecture |
| Row-Level Security | Dynamic regional access control |
| GitHub | Project documentation and version control |

---

## Data Architecture

The solution uses a dimensional data model built around **five conformed dimension tables and four fact tables**.

### Dimension Tables

- `DimDate`
- `DimStore`
- `DimProduct`
- `DimCustomer`
- `DimEmployee`

### Fact Tables

- `FactSales`
- `FactInventory`
- `FactLabor`
- `FactTarget`

The model follows a **star-schema approach**, with shared dimensions connecting the fact tables through single-direction, many-to-one relationships.

A deliberate modelling decision was made to connect monthly sales targets through `MonthKey`, rather than `DateKey`, reflecting the actual monthly grain of the target data.

This prevents misleading daily target analysis and preserves the intended business meaning of the data.

---

## Data Engineering & Power Query

A reproducible synthetic data generation process was developed to simulate realistic retail operations.

The generated datasets incorporate business behaviours such as:

- Seasonal sales patterns.
- Weekday trading variations.
- Store-size effects.
- Product category popularity.
- Promotional discounting.
- Sales returns.

Rather than using perfectly clean source files, the datasets intentionally incorporate documented data-quality issues to demonstrate realistic ETL processes.

### Data Quality Challenges

Examples include:

- Inconsistent text capitalisation.
- Duplicate transaction lines.
- Inconsistent date formats.
- Missing customer identifiers.
- Incomplete product attributes.
- Outdated employee-store assignments.
- Inventory reconciliation discrepancies.

### ETL Pipeline

Power Query transformations follow a structured pipeline:

**SOURCE → STAGING → CLEAN → MODEL**

Each transformation addresses a documented data-quality issue, with the objective of producing reliable and consistent analytical datasets.

---

## DAX & Business Metrics

A library of **60+ DAX measures** was developed and organised into business domains.

### Measure Categories

| Business Domain | Example Metrics |
|---|---|
| Sales | Net Sales, Sales Volume, Returns |
| Profitability | Gross Profit, Gross Margin % |
| Time Intelligence | Year-over-Year Performance, Sales Trends |
| Targets | Sales Target, Sales Variance |
| Inventory | Stockout Rate, Days of Inventory, Turnover, Excess Inventory |
| Labour | Total Labour Cost, Labour % of Sales |
| Ranking | Store and Product Performance Rankings |
| Management Status | Dynamic Operational and Performance Indicators |

Measures were designed to respond dynamically to filter context, slicers, date selections, and drillthrough navigation.

Particular attention was given to snapshot-based inventory calculations, distinguishing between cumulative inventory values and point-in-time inventory readings to avoid misleading aggregation.

---

## Dashboard & Reporting

The report is designed around management and operational requirements, with each visual intended to answer a defined business question.

### Key Reporting Capabilities

- Executive performance monitoring.
- Management attention and exception identification.
- Store and regional performance comparisons.
- Sales target and profitability analysis.
- Product and category performance.
- Inventory exception monitoring.
- Labour cost analysis.
- Individual store investigation through drillthrough.

The report prioritises actionable visualisations, including ranked bar charts, comparative scatter plots, KPI cards, and conditionally formatted exception tables.

---

## Security & Access Management

Dynamic **Row-Level Security (RLS)** was implemented using a regional security mapping table and `USERPRINCIPALNAME()`.

A single dynamic Regional Manager role is used instead of maintaining separate hard-coded roles for each region.

This approach supports scalable regional access management and is designed to fail closed when a user does not have a valid regional mapping.

---

## Technical Challenges & Design Decisions

### 1. Inventory Data Volume

A daily Store × Product × Date inventory model would generate tens of millions of records.

A weekly snapshot approach was adopted instead, using realistic store assortments to maintain analytical functionality while keeping the synthetic dataset manageable.

### 2. Monthly Target Granularity

Sales targets are maintained monthly, unlike the daily sales data. The model preserves this distinction through a `MonthKey` relationship.

### 3. Data Quality & Analytical Reliability

Data-quality issues were deliberately incorporated into the synthetic source files, with corresponding Power Query transformations documented and implemented.

### 4. Dynamic Business Status Measures

Operational status indicators were developed as filter-responsive DAX measures rather than static calculated columns, allowing management exceptions to respond to the selected reporting context.

---

## Business Value

The solution demonstrates how fragmented operational reporting can be transformed into a unified management reporting environment.

It enables management to:

- Identify stores requiring attention.
- Monitor performance against financial targets.
- Evaluate sales growth and profitability.
- Identify inventory risks and exceptions.
- Assess workforce cost efficiency.
- Investigate store-level performance.
- Access consistent reporting through regional security controls.

---

## Key Learnings

This project reinforced the importance of establishing business requirements and data architecture before beginning report development.

Designing the model around business questions helped ensure that data transformations, DAX calculations, and visualisations served defined analytical objectives.

It also demonstrated the importance of understanding data grain, filter context, snapshot-based measures, and the relationship between technical modelling decisions and business reporting accuracy.

---

## Repository Structure

```text
Retail-Performance-Dashboard/
│
├── PowerBI/
│   └── Power BI report files
│
├── Screenshots/
│   └── Dashboard screenshots
│
├── Documentation/
│   └── Requirements, data dictionary,
│       data model and testing documentation
│
├── Data/
│   └── Approved synthetic datasets
│
└── README.md
```

---

## Dashboard Screenshots

*Dashboard screenshots will be added as development progresses.*

---

## Project Status

**In Development**

---

## Author

Developed as an end-to-end **Business Intelligence and Data Visualisation portfolio project**.
