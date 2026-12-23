# Customer Cohort Retention & Churn Intelligence Dashboard

**Business Intelligence | Microsoft Power BI | DAX | Power Query | Data Modelling**

---

## Project Overview

A Business Intelligence solution that shows whether customers stay, what they are worth and whether each acquisition channel pays back.

It covers requirements, synthetic data generation, semantic modelling, DAX development, row-level security, report design and validation planning.

**Project Context:** A fictional repeat-purchase business with about 6,700 customers and 41,700 transactions across 24 monthly cohorts. All data is synthetic and created for this portfolio project.

---

## Business Problem

Revenue reporting shows what was sold, but not whether newly acquired customers return. Without a cohort view, management cannot easily see:

- Whether newer cohorts are healthier than older ones.
- When in the customer lifecycle churn is concentrated.
- Which channels recover their acquisition cost, and how quickly.
- How retention differs by plan and region.

**The objective:** Give consistent retention, churn and value reporting that can be investigated down to a single cohort.

---

## Project Objectives

1. Model customer purchases in a clear analytical structure.
2. Build a triangular cohort retention heatmap.
3. Define reusable retention, churn and lifetime value measures.
4. Use disconnected tables and `TREATAS` for cohort logic.
5. Implement dynamic regional row-level security.
6. Provide independent control totals for validation.

---

## Tools & Technologies

| Technology | Application |
|---|---|
| Microsoft Power BI (PBIP) | Modelling and interactive reporting |
| Power Query (M) | Data loading and typing |
| DAX | Cohort, churn and value calculations |
| Python | Synthetic data and control totals |
| Row-Level Security | Regional access control |
| GitHub | Documentation and version control |

---

## Data Architecture

### Dimension Tables
- `DimCustomer`
- `DimDate`

### Fact Table
- `FactTransactions`

### Disconnected Tables
- `DimCohort` and `DimPeriod` form the two axes of the cohort matrix.
- `pMetric`, `pRetentionBasis`, `pChurnWindow` and `pDiscountRate` drive the selectors.

Relationships are single-direction and many-to-one. The cohort axes are deliberately disconnected, with `TREATAS` applying each cell's acquisition and activity month.

---

## Data Engineering & Power Query

A seeded Python script generates reproducible data with built-in behaviours:

- Different retention by acquisition channel and plan.
- Higher churn early in the customer lifecycle.
- Improved early retention for cohorts from March 2026.

Power Query loads and types the files. The source data is already clean, so this project focuses on modelling and DAX rather than data cleansing.

---

## DAX & Business Metrics

A library of **29 DAX measures**.

| Business Domain | Example Metrics |
|---|---|
| Retention | Classic and Rolling Retention %, Revenue Retention % |
| Churn | Churn Rate %, Cumulative and Monthly Churn % |
| Value | Historical CLV, Predictive CLV |
| Unit Economics | CAC, CLV to CAC, Payback Month |
| Presentation | Dynamic metric switching, Heatmap Colours, Insight Text |

Cohorts count toward month N only once that month has been observed, so young cohorts do not distort totals.

---

## Dashboard & Reporting

| Page | Business Question |
|---|---|
| Executive Overview | Are we keeping customers and earning back cost? |
| Cohort Matrix | How does each cohort change with age? |
| Retention Curves | Which channels and plans retain best? |
| CLV & Unit Economics | Which customers are worth acquiring? |
| Churn Diagnostics | Where are customers being lost? |
| Cohort Detail | Why does one cohort differ? |
| Definitions | What does each metric mean? |

---

## Security & Access Management

A single dynamic **Regional Manager** role uses a security mapping table and `USERPRINCIPALNAME()`. Users without a mapping are designed to see no customer data.

---

## Technical Challenges & Design Decisions

### 1. Two Time Axes
Each matrix cell needs an acquisition month and a later activity month. Disconnected tables and `TREATAS` handle both, at some performance cost.

### 2. Incomplete Cohorts
Future cells are left blank rather than shown as zero, and totals include only eligible customers.

### 3. Defining Churn
With no cancellation events, churn is inferred from inactivity over a selectable window.

### 4. Predictive CLV
The estimate assumes constant retention, so it is shown beside historical CLV.

---

## Business Value

The solution helps management:

- Compare the health of customer cohorts.
- Direct marketing spend using value and acquisition cost.
- Time retention activity around churn patterns.
- Investigate individual cohorts.

---

## Sample Findings

- Paid Social has the lowest month-3 retention: **40.7%**, against **59.3%** for Referral.
- Month-3 retention is **56.9%** for cohorts from March 2026, against **50.9%** before.

*These patterns were built into the synthetic data.*

---

## Key Learnings

- Retention results depend heavily on how churn and eligibility are defined.
- Blank and zero mean different things in a cohort matrix.
- Modelling choices involve trade-offs between flexibility and performance.

---

## Repository Structure

```text
Cohort-Retention/
│
├── 01_Source_Data/
├── 02_Power_Query/
├── 03_DAX/
├── 04_Model/
├── 05_Report/            Blueprint, theme and Power BI project
├── 06_Documentation/
├── 07_Data_Generator/
├── 08_Portfolio/         Case study, executive brief, screenshots
└── README.md
```

To open the report, use `05_Report/pbip/CohortRetention.pbip`, set the `DataFolder` parameter to your `01_Source_Data\` path and refresh.

---

## Dashboard Screenshots

*Dashboard screenshots will be added as development progresses.*

---

## Project Status

**In Development**

---

## Author

Developed as a **Business Intelligence and Data Visualisation portfolio project**.
