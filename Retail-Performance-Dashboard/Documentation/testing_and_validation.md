
# Testing & Validation

## 1. Overview

This document records the data validation, quality checks, and testing procedures performed during development of the Retail Performance & Management Intelligence Dashboard.

The validation process covers source data generation, row counts, duplicate records, missing values, financial calculations, inventory reconciliation, workforce data, date coverage, relationship integrity, DAX calculations, and Row-Level Security.

All source-data figures in Sections 2–9 were measured directly against the generated files in `01_Source_Data`.

The dataset uses a fixed random seed of `42`, making the generated results reproducible. Re-running `07_Data_Generator/generate_northstar_data.py` with the same configuration reproduces the same figures.

**Validation status:**
- Source-data validation: Completed.
- Power BI semantic model validation: Requires post-load verification.
- DAX calculation validation: Requires Power BI verification.
- Row-Level Security validation: Requires Power BI verification.

## 2. Source Data Row Counts

**Test objective:** Verify that generated source files contain the expected number of records specified in the data-generation configuration.

| Source File | Expected Records | Actual Records | Result |
|---|---:|---:|---|
| products.xlsx | ~2,500 | 2,500 | PASS |
| stores.xlsx | 35 | 35 | PASS |
| customers.csv | ~15,000 | 15,000 | PASS |
| employees.csv | ~350 | 350 | PASS |
| sales_2025.csv | ~400,000 | 398,904 | PASS |
| sales_2026.csv | ~450,000 | 448,636 | PASS |
| inventory.csv | ~1,000,000 | 1,028,560 | PASS |
| labor.csv | ~150,000 | 150,000 | PASS |
| monthly_targets.xlsx | 840 | 840 | PASS |

**Validation method:** Python `len(df)` applied to each generated DataFrame.

**Result: PASS**

All generated source files meet their expected record-count specifications or fall within the intended approximate ranges.

Deterministic dimension and target tables match their specifications exactly. Inventory exceeds its approximate target slightly, remaining within the intended dataset scale.

## 3. Duplicate Transaction Validation

**Test objective:** Verify that intentionally injected duplicate sales records are present in the raw dataset and can be identified during ETL processing.

The two annual sales files were combined before evaluating duplicate records.

**Measured results:**

| Validation Metric | Result |
|---|---:|
| Combined sales rows | 847,540 |
| Fully duplicated rows | 3,302 |
| Fully duplicated row rate | 0.39% |
| Duplicated SalesKey values | 3,376 |

**Validation method:** Python duplicate detection against the combined raw sales dataset before the Power Query CLEAN transformation.

**Expected result:** A small, non-zero duplicate rate consistent with the approximately 0.4% injection configured in the data generator.

**Result: PASS**

The generated data contains the intended duplicate records.

### Post-Transformation Validation

The Power Query CLEAN layer applies `Table.Distinct` to remove duplicate records.

After loading the cleaned FactSales table, the `DQ Duplicate Sales Rows` measure should return zero if SalesKey is unique.

This provides a regression check to confirm that duplicate records have been handled correctly.

The raw-data duplicate count and post-transformation duplicate count serve different purposes:

- Raw source: Confirms intentional data-quality issues exist.
- Clean model: Confirms the transformation resolves the intended issue.

## 4. Missing Key Validation

**Test objective:** Confirm that missing identifiers and target values occur at their configured injection rates and are handled appropriately.

| Field | Missing Records | Missing Rate | Expected Behaviour |
|---|---:|---:|---|
| FactSales.CustomerKey | 33,804 | 3.99% | Expected guest sales |
| FactSales.EmployeeKey | 0 | 0.00% | All generated sales have an employee reference |
| DimCustomer.CustomerID | 225 | 1.50% | Missing original customer identifiers are flagged |
| FactTarget.GrossMarginTarget | 17 / 840 | 2.02% | Missing values imputed during Power Query cleaning |

**Result: PASS**

Missing customer keys in FactSales represent legitimate guest transactions rather than broken relationships.

Missing customer identifiers are retained as a documented data-quality condition.

Missing gross margin targets are handled through the Power Query imputation process.

### Gross Margin Target Imputation

The CLEAN transformation imputes missing `GrossMarginTarget` values using the relevant store's average margin target across its other months.

This avoids replacing missing targets with zero, which could create misleading margin variance calculations.

| Validation | Result |
|---|---:|
| Original target rows | 840 |
| Missing original margin targets | 17 |
| Populated margin targets after cleaning | 840 |
| Final completion rate | 100% |

**Result: PASS**

Every target record has a usable margin target after the documented imputation process.

## 5. Sales & Profitability Validation

**Test objective:** Verify that generated sales totals and profitability figures are within the expected business ranges configured in the data generator.

**Measured results:**

| Metric | Actual Result |
|---|---:|
| Total Net Sales | $124,318,535.49 |
| Total Gross Profit | $58,226,183.52 |
| Implied Gross Margin | 46.8% |
| Return Lines | 25,432 |
| Return Line Rate | 3.0% |

**Expected result:**
- Gross margin should fall within the configured 35–62% per-product margin range, allowing for category mix and discounting.
- Return activity should approximate the configured 3% return probability.

**Result: PASS**

The blended gross margin of 46.8% falls within the expected range.

The return-line rate is consistent with the configured return probability.

### Power BI Reconciliation

After loading the cleaned model, the following measures should be compared against the Python-generated totals:

- `[Net Sales]`
- `[Gross Profit]`

Any unexplained difference beyond expected rounding should trigger investigation into Power Query transformations, duplicate handling, or relationship integrity.

This post-load comparison remains a separate semantic model validation step.

## 6. Target Data Validation

**Test objective:** Confirm that monthly target records match the intended Store × Month grain and that missing margin targets are successfully handled.

| Validation | Expected | Actual |
|---|---:|---:|
| Target records | 840 | 840 |
| Stores | 35 | 35 |
| Months | 24 | 24 |
| Missing original margin targets | ~2% | 17 |
| Populated margin targets after cleaning | 100% | 100% |

**Result: PASS**

The generated target dataset contains exactly 840 records, representing 35 stores across 24 months.

All records have a populated margin target after Power Query imputation.

The monthly target grain is maintained in the semantic model through the `MonthKey` relationship to `DimDate`.

## 7. Inventory Reconciliation Validation

**Test objective:** Evaluate the consistency of weekly inventory records using the following inventory movement equation:

`BeginningInventory + Receipts - UnitsSold ≈ EndingInventory`

**Measured results:**

| Validation Metric | Result |
|---|---:|
| Total inventory records | 1,028,560 |
| Records reconciling exactly | 960,079 |
| Reconciliation rate | 93.3% |
| Records with non-zero variance | 68,481 |
| Exception rate | 6.7% |

**Expected result:** The majority of records should reconcile, with a smaller proportion containing intentionally simulated shrinkage or adjustment differences.

**Result: PASS**

Approximately 93.3% of inventory records reconcile exactly.

The remaining 6.7% contain documented reconciliation differences, reflecting the intentionally injected inventory quality issues.

An exception rate exceeding approximately 15% would warrant investigation into the generator's inventory movement logic.

### Power BI Validation

The `DQ Inventory Reconciliation Exceptions` measure can be used to verify that non-zero reconciliation variances remain identifiable after the Power Query transformations.

Inventory measures should also be checked against the weekly snapshot grain to prevent historical inventory balances from being incorrectly interpreted as current stock.

## 8. Labour Data Validation

**Test objective:** Verify workforce record counts, labour expenditure, and employee representation.

**Measured results:**

| Validation Metric | Actual Result |
|---|---:|
| Total labour records | 150,000 |
| Configured labour record target | 150,000 |
| Total labour cost | $17,715,435.23 |
| Active employees represented | Up to 334 |
| Total employees in dimension | 350 |

**Result: PASS**

The generated labour dataset matches the configured 150,000-row target.

Only employees classified as Active generate ongoing shifts in the synthetic dataset.

Terminated employees are excluded from ongoing labour generation.

### Known Limitation

EmploymentStatus is represented as a point-in-time attribute rather than a fully dated employment-status history.

Consequently, the current model does not provide a complete historical termination timeline.

A future iteration could introduce effective-dated employment status records to support more detailed historical workforce analysis.


## 9. Date Coverage Validation

**Test objective:** Confirm that the generated date dimension covers the full reporting period without missing calendar dates.

The DimDate table is generated in Power Query using `List.Dates`.

| Validation | Expected Result |
|---|---|
| Start date | 2025-01-01 |
| End date | 2026-12-31 |
| Total calendar days | 730 |
| Missing dates | 0 |
| Duplicate DateKeys | 0 |
| Orphaned fact-table DateKeys | 0 |

Both 2025 and 2026 contain 365 calendar days.

### Validation Method

Create temporary DAX tables to identify DateKeys present in fact tables but missing from DimDate.

Example:

```DAX
MissingSalesDateKeys =
EXCEPT (
    VALUES ( FactSales[DateKey] ),
    VALUES ( DimDate[DateKey] )
)
```

Repeat for FactInventory and FactLabor.

Each resulting table should contain zero records.

**Result: PASS BY CONSTRUCTION**

The Power Query DateKey normalisation process converts source dates into the expected integer `yyyyMMdd` format.

The generated date range covers all configured reporting dates.

The zero-orphan result should still be confirmed after loading the model.

## 10. Relationship Integrity Validation

**Test objective:** Confirm that fact table foreign keys correctly reference their corresponding dimension records.

The model uses single-direction, many-to-one relationships between dimensions and fact tables.

### Expected Relationship Behaviour

| Fact Table | Dimension | Expected Result |
|---|---|---|
| FactSales | DimDate | 0 orphaned records |
| FactSales | DimStore | 0 orphaned records |
| FactSales | DimProduct | 0 orphaned records |
| FactInventory | DimDate | 0 orphaned records |
| FactInventory | DimStore | 0 orphaned records |
| FactInventory | DimProduct | 0 orphaned records |
| FactLabor | DimDate | 0 orphaned records |
| FactLabor | DimStore | 0 orphaned records |
| FactLabor | DimEmployee | 0 orphaned records |
| FactTarget | DimDate | Valid MonthKey mapping |
| FactTarget | DimStore | 0 orphaned records |

### Example Validation Measure

```DAX
Orphan Sales Rows (Store) =
CALCULATE (
    COUNTROWS ( FactSales ),
    ISBLANK ( RELATED ( DimStore[StoreKey] ) )
)
```

Repeat for the relevant dimension relationships and fact tables.

Null CustomerKey and EmployeeKey values in FactSales are expected and should not automatically be classified as broken foreign keys.

**Result: PASS BY CONSTRUCTION**

The generator creates store and product keys from the corresponding dimension key ranges.

Key-range checks confirm that generated foreign keys fall within the expected ranges.

The full relationship integrity checks should also be performed after the semantic model is loaded.

## 11. DAX Calculation Spot-Checks

**Test objective:** Validate that key DAX measures produce results consistent with their underlying business definitions.

The following checks define the expected calculation behaviour and the recommended Power BI validation method.

| Measure | Expected Behaviour | Validation Method |
|---|---|---|
| `[Net Sales]` | Equals Gross Sales minus Discount Amount, including the effects of returns | Compare against source totals at store/month level |
| `[Gross Margin %]` | Reflects Gross Profit divided by Net Sales | Review product and category profitability |
| `[Target Achievement %]` | Actual sales divided by monthly sales target | Review overall and store-level achievement |
| `[Sales YoY %]` | Positive for most of 2026 compared with 2025 | Compare equivalent reporting periods |
| `[Days of Inventory]` | Produces a meaningful stock coverage estimate | Review inventory exceptions and high-coverage products |
| `[Labor % Sales]` | Generally falls within the expected 8–16% range for most stores | Review the Labor Performance matrix |

### Additional Validation Considerations

- Return-heavy product slices may produce negative gross margin percentages.
- Monthly targets should not be interpreted as daily targets.
- Inventory balances must use the latest snapshot measure when a visual spans multiple weeks.
- Ranking measures should respond correctly to regional and product filters.
- Management status measures should respond to their underlying thresholds.
- Contribution measures should be checked against the intended comparison population.

**Status:** Validation procedures defined. Power BI spot-check results to be recorded after execution.

## 12. Row-Level Security Validation

**Test objective:** Verify that Regional Managers can only access stores and associated business data within their assigned region.

The dynamic `Regional Manager` role uses `USERPRINCIPALNAME()` and the disconnected `SecurityRegionMap` table to filter `DimStore`.

Testing is performed through:

**Power BI Desktop → Modeling → View As → Regional Manager**

### Regional Access Tests

| Test User | Expected Access |
|---|---|
| west.manager@northstarretail.com | West stores only |
| east.manager@northstarretail.com | East stores only |
| central.manager@northstarretail.com | Central stores only |
| south.manager@northstarretail.com | South stores only |
| north.manager@northstarretail.com | North stores only |
| Unmapped user | No store records |

### Additional Security Checks

1. Executive Overview KPIs should recalculate using only the assigned region.
2. Store Performance slicers should expose only permitted stores.
3. Store Detail drillthrough should not expose stores outside the assigned region.
4. Inventory and labour data should respect the same regional restrictions.
5. Product Performance should reflect sales from permitted stores.
6. Switching between regional users should produce the appropriate mutually exclusive store populations.

The expected store count is approximately 5–9 stores per region, depending on the fixed distribution generated by the script.

**Status:** Test scenarios defined. Manual verification required in Power BI Desktop before publishing.

After publishing, role membership and access permissions must also be checked in the Power BI Service.

## 13. Reproducibility & Regression Testing

The synthetic dataset is generated using a fixed random seed of `42`.

This allows the source data and measured validation figures to be reproduced consistently.

### Revalidation Procedure

1. Execute `generate_northstar_data.py`.
2. Confirm the random seed and CONFIG settings.
3. Recalculate source file row counts.
4. Repeat duplicate and missing-value checks.
5. Recalculate sales, profitability, labour, and inventory totals.
6. Compare results against the documented baseline.
7. Reload the generated data into Power BI if the source files have changed.
8. Repeat the relevant semantic model and DAX validation checks.

Any change to generator configuration should trigger a review of the expected validation figures.

This provides a reproducible regression-testing approach without requiring Power BI for the initial source-data checks.

## 14. Known Limitations

The following limitations are relevant when interpreting validation results:

- All source data is synthetic and does not represent an actual retailer.
- Inventory is modelled using weekly snapshots rather than daily records.
- Financial targets are stored at monthly grain.
- Stockout Weeks counts weekly snapshot exceptions rather than actual stockout duration.
- Employee employment status is represented as a point-in-time attribute.
- Customer-level analytics are outside the scope of the initial six-page report.
- DAX and RLS validation still require execution within Power BI.
- Source-data validation does not independently prove that the Power BI semantic model is calculating every measure correctly.

These limitations are documented to distinguish intentional modelling decisions from unresolved validation issues.

## 15. Overall Validation Summary

| Validation Area | Status |
|---|---|
| Source data row counts | PASS |
| Duplicate transaction injection | PASS |
| Missing key validation | PASS |
| Sales and profitability totals | PASS |
| Monthly target validation | PASS |
| Inventory reconciliation | PASS |
| Labour data validation | PASS |
| Date coverage | PASS BY CONSTRUCTION |
| Relationship integrity | PASS BY CONSTRUCTION |
| DAX calculation spot-checks | Pending Power BI verification |
| Report visual validation | Pending final report verification |
| Drillthrough validation | Pending final report verification |
| Row-Level Security | Pending manual verification |

### Conclusion

The generated source dataset has been validated against its configured specifications, with measured results confirming the intended data volumes, financial totals, missing-value patterns, duplicate injection rates, and inventory reconciliation behaviour.

The project also establishes a defined validation framework for the Power BI semantic model, DAX library, report interactions, and regional security.

This distinction between verified source-data results and pending application-level tests provides a transparent record of development quality and highlights the remaining checks required before production-style delivery.

---

**Document:** Testing & Validation

**Project:** Retail Performance & Management Intelligence Dashboard

**Random Seed:** 42

**Status:** Source Data Validation Completed; Power BI Validation In Progress
