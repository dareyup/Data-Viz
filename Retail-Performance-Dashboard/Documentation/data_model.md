
# Data Model Documentation

## 1. Overview

The Retail Performance & Management Intelligence Dashboard uses a dimensional data model designed to support sales, profitability, inventory, labour, and store performance analysis.

The model follows a star-schema architecture, consisting of five dimension tables and four fact tables.

The objective is to provide a consistent analytical structure that supports reporting across multiple business domains while maintaining clear relationships and predictable filter propagation.

## 2. Dimension Tables

Dimension tables provide descriptive attributes used to filter, group, and analyse business activity.

| Dimension | Purpose |
|---|---|
| DimDate | Provides calendar attributes for time-based analysis. |
| DimStore | Contains store information, including store names and regional assignments. |
| DimProduct | Contains product descriptions, categories, and product attributes. |
| DimCustomer | Contains customer-level descriptive information. |
| DimEmployee | Contains employee information and organisational attributes. |

## 3. Fact Tables

Fact tables contain measurable business events and operational snapshots.

| Fact Table | Purpose |
|---|---|
| FactSales | Records retail sales transactions and associated sales metrics. |
| FactInventory | Records inventory snapshots and stock-related measures. |
| FactLabor | Records workforce and labour cost information. |
| FactTarget | Stores monthly financial and operational targets. |

## 4. Relationship Architecture

The model uses shared dimension tables to connect the four fact tables.

Relationship design principles:

- One-to-many relationships from dimensions to facts.
- Single-direction filter propagation.
- No direct fact-to-fact relationships.
- Shared conformed dimensions across business domains.
- Explicit handling of different fact table grains.

## 5. Fact Table Grain

Understanding the grain of each fact table is essential to ensuring accurate calculations and avoiding incorrect aggregation.

| Fact Table | Grain |
|---|---|
| FactSales | Individual sales transaction lines. |
| FactInventory | Weekly store-product inventory snapshots. |
| FactLabor | Labour records at their defined reporting grain. |
| FactTarget | Monthly store-level targets. |

## 6. Special Modelling Considerations

### Monthly Target Relationships

FactTarget joins DimDate using MonthKey rather than DateKey because sales targets are established monthly.

This preserves the intended target granularity and avoids treating monthly targets as independently recorded daily values.

### Inventory Snapshots

Inventory is modelled using weekly snapshots rather than daily store-product-date records.

This reduces data volume while supporting inventory KPIs such as stockout rate, days of inventory, turnover, and excess inventory.

### Single-Direction Filtering

Single-direction relationships were selected to reduce ambiguous filter propagation and maintain predictable analytical behaviour across multiple fact tables.

## 7. Security Architecture

Dynamic Row-Level Security is implemented using a SecurityRegionMap table and USERPRINCIPALNAME().

Regional Manager access is determined by the user's regional mapping.

Users without a valid mapping are designed to receive no regional data access.

## 8. Design Rationale

The dimensional model was designed around the original business requirements rather than the structure of the raw source files.

This ensures that the analytical architecture supports management reporting, operational monitoring, and store-level investigation.

---

**Document:** Data Model Documentation

**Project:** Retail Performance & Management Intelligence Dashboard

**Status:** In Development
