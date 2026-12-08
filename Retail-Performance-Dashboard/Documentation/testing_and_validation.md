
# Testing & Validation

## 1. Overview

Testing and validation were performed throughout the development of the Retail Performance & Management Intelligence Dashboard to ensure data accuracy, model integrity, calculation reliability, and consistent report behaviour.

The validation approach covers the complete BI development process, from raw data ingestion and Power Query transformations through to DAX calculations, report interactions, and Row-Level Security (RLS).

The objective is to ensure that reported KPIs are accurate, business rules are applied consistently, and users can confidently interpret the information presented.

## 2. Data Quality Validation

The synthetic dataset deliberately includes documented data-quality issues to demonstrate realistic ETL and data-cleaning practices.

The following scenarios were included in the validation process:

| Data Quality Issue | Validation Approach | Expected Result |
|---|---|---|
| Inconsistent capitalisation | Compare raw and cleaned text attributes | Standardised text values |
| Duplicate transaction lines | Check unique sales identifiers | Duplicate records identified and handled according to the cleaning rules |
| Mixed date formats | Validate date conversion in Power Query | Consistent date data types |
| Missing customer IDs | Check null customer identifiers | Missing values handled without incorrectly assigning customer identities |
| Blank product attributes | Validate product dimension completeness | Missing attributes handled according to transformation rules |
| Outdated employee-store assignments | Compare employee assignments against labour records | Historical labour attributed to the correct shift location |
| Inventory reconciliation differences | Compare inventory movement calculations | Exceptions retained and made available for analysis |

The data dictionary documents the injected issues, their approximate frequencies, and the corresponding transformation logic.

## 3. Power Query Validation

Power Query transformations follow a structured SOURCE → STAGING → CLEAN → MODEL architecture.

Validation focused on ensuring that:

- Source files were imported successfully.
- Column names and data types were consistent.
- Dates were converted into valid date values.
- Duplicate records were handled appropriately.
- Missing and inconsistent values were addressed.
- Dimension and fact tables contained the expected columns.
- Surrogate keys were generated or retained correctly.
- No unintended rows were removed during transformation.

The cleaning process was also reviewed to ensure that business-relevant exceptions were not silently discarded.

### Gross Margin Target Imputation

Missing GrossMarginTarget values were handled using the relevant store's average margin target across its other available months.

This avoids replacing missing targets with zero, which could create misleading gross margin variance calculations.

## 4. Data Model Validation

The semantic model uses five conformed dimensions and four fact tables.

Validation focused on relationship integrity, cardinality, filter direction, and table grain.

| Validation Area | Expected Result |
|---|---|
| Dimension primary keys | Unique values |
| Fact table foreign keys | Valid references to corresponding dimensions, with documented exceptions where applicable |
| Relationship cardinality | Many-to-one |
| Cross-filter direction | Single direction |
| Fact-to-fact relationships | None |
| Date relationships | Correct DateKey or MonthKey mapping |
| Date table | DimDate marked as the official Date Table |
| Inventory grain | Store + Product + weekly snapshot date |
| Target grain | Store + Month |

### FactTarget Relationship

FactTarget relates to DimDate through MonthKey rather than DateKey.

This reflects the monthly grain of financial targets and prevents the model from treating monthly target records as daily transactions.

Target calculations were reviewed with particular attention to daily and monthly reporting contexts.

### Inventory Snapshot Grain

FactInventory uses weekly snapshots rather than daily records.

Validation considered the distinction between aggregating historical snapshots and retrieving the latest inventory position.

## 5. DAX Measure Validation

The DAX measure library contains 70 measures organised into business domains.

Validation focused on calculation logic, aggregation behaviour, filter context, and consistency with the underlying fact tables.

### Sales Measures

- Compare Net Sales against the underlying FactSales NetSales column.
- Verify that returns reduce net sales and net units sold.
- Confirm that Gross Units Sold excludes negative quantity records.
- Validate transaction counts using distinct TransactionID values.
- Check Average Transaction Value against Net Sales divided by Transactions.

### Profitability Measures

- Compare Gross Profit against the underlying fact table.
- Validate Gross Margin % against Gross Profit divided by Net Sales.
- Confirm that DIVIDE handles zero denominators without generating calculation errors.

### Time Intelligence Measures

- Compare Sales LY against the equivalent prior-year date range.
- Verify Sales YoY and Sales YoY %.
- Validate Sales YTD and Sales MTD against selected reporting periods.
- Check Rolling 13 Week Sales against the intended trailing date window.
- Verify Prior Period Sales across different date selections.

### Target & Variance Measures

- Compare Sales Target against FactTarget.
- Verify Sales Variance against Net Sales less Sales Target.
- Check Target Achievement % against actual sales divided by target.
- Validate Gross Margin Variance and Labor Cost Variance.
- Confirm that monthly target grain is respected.

### Inventory Measures

- Compare inventory values against FactInventory.
- Verify Ending Inventory (Latest) against the most recent snapshot date.
- Confirm that Inventory Value (Latest) retrieves the latest applicable valuation.
- Validate Stockout Weeks against flagged inventory records.
- Check Stockout Rate against total inventory snapshots.
- Review Days of Inventory and Inventory Turnover calculations.
- Validate excess inventory measures under different date selections.

### Labour Measures

- Compare Total Labor Cost against FactLabor.
- Verify total hours against regular and overtime hours.
- Validate Labor % Sales against Total Labor Cost divided by Net Sales.
- Check Sales per Labor Hour and Overtime %.

### Ranking & Contribution Measures

- Verify Store Rank, Product Rank, and Category Rank.
- Confirm ranking responds to report filters.
- Test Dynamic Top N using different parameter selections.
- Check Sales Contribution % and Profit Contribution % against the intended comparison population.

### Management Status Measures

- Validate Store Status against target achievement, gross margin variance, and labour percentage.
- Validate Inventory Status against stockout and days-of-inventory conditions.
- Validate Labor Status against labour cost and overtime thresholds.
- Confirm Attention Flag Count responds to all five exception categories.
- Verify that status measures update when the reporting context changes.

### Data Quality Measures

- Compare DQ Duplicate Sales Rows against distinct SalesKey values.
- Validate DQ Guest Sales % against guest-customer transaction counts.
- Compare DQ Inventory Reconciliation Exceptions against non-zero reconciliation variance records.

## 6. Report Visual Validation

Each report page was reviewed to ensure that visuals displayed the intended measures and responded correctly to user interactions.

| Report Page | Validation Focus |
|---|---|
| Executive Overview | KPI accuracy, management attention indicators, and executive-level summaries |
| Store Performance | Store ranking, regional comparisons, target achievement, and store-level filtering |
| Product Performance | Product rankings, category performance, sales contribution, and profitability |
| Inventory Exceptions | Stockout indicators, days of inventory, excess stock, and inventory valuation |
| Labor Performance | Labour cost, labour percentage of sales, overtime, and productivity |
| Store Detail | Drillthrough context, store-specific KPIs, sales trends, product performance, inventory, and labour |

Validation also considered:

- Correct field assignments in visuals.
- Appropriate number and percentage formatting.
- Conditional formatting behaviour.
- Slicer interactions.
- Cross-filtering between visuals.
- Titles and labels.
- Blank or unexpected visual outputs.

## 7. Drillthrough Validation

The Store Detail page uses DimStore[StoreName] as its drillthrough field.

Validation included:

1. Right-clicking a store in the Store Performance matrix.
2. Selecting Drillthrough → Store Detail.
3. Confirming that the destination page displays the selected store.
4. Checking that store-specific KPI values are displayed.
5. Confirming that sales, inventory, and labour visuals respect the selected store.
6. Testing the built-in Back button.
7. Repeating the process from other store-scoped visuals.

The objective is to ensure that drillthrough preserves the intended store context without displaying unrelated store data.

## 8. Row-Level Security Validation

Dynamic Row-Level Security was designed around a SecurityRegionMap table and USERPRINCIPALNAME().

The Regional Manager role filters DimStore according to the signed-in user's assigned region.

Validation in Power BI Desktop uses:

**Modeling → View As → Regional Manager**

The following scenarios are included in the test plan:

| Test Scenario | Expected Result |
|---|---|
| West Regional Manager | Only West region data is visible |
| East Regional Manager | Only East region data is visible |
| Central Regional Manager | Only Central region data is visible |
| South Regional Manager | Only South region data is visible |
| North Regional Manager | Only North region data is visible |
| Unmapped user | No store records are visible |
| Corporate user without the Regional Manager role | All regions remain accessible |

Additional validation includes:

- KPI cards reflect the permitted region's totals.
- Store rankings only include permitted stores.
- Inventory and labour records respect regional restrictions.
- Product performance reflects sales from permitted stores.
- Drillthrough cannot expose stores outside the user's permitted region.

The security mapping table is intentionally disconnected from the main semantic model and is referenced through the role's DAX filter expression.

## 9. Performance & Usability Validation

The report was reviewed for practical usability and performance.

Areas considered include:

- Visual rendering and interaction responsiveness.
- Unnecessary visual complexity.
- Consistent page layouts.
- Clear KPI formatting.
- Appropriate use of drillthrough.
- Slicer usability.
- Avoidance of unnecessary bidirectional relationships.
- Efficient reuse of base measures.

The weekly inventory snapshot approach also helps maintain a practical dataset size while preserving the required inventory analysis.

## 10. Validation Results & Evidence

Validation evidence should be retained alongside the project documentation.

Recommended evidence includes:

| Evidence | Purpose |
|---|---|
| Power BI model view | Demonstrates the star schema and relationship configuration |
| Power Query transformations | Shows the ETL and cleaning process |
| DAX measure examples | Demonstrates calculation logic |
| Executive Overview screenshot | Shows headline KPIs and management reporting |
| Store Detail screenshot | Demonstrates store-level drillthrough |
| Inventory Exceptions screenshot | Shows operational exception reporting |
| View As Roles screenshots | Demonstrates regional RLS testing |
| Data quality validation screenshot | Demonstrates data-quality checks |

Screenshots and supporting documentation should be stored in the project's documentation or report-assets directory.

## 11. Known Limitations & Considerations

The following modelling decisions and limitations should be considered when interpreting results:

- All underlying data is synthetic and does not represent a real retailer.
- Inventory is recorded at weekly snapshot grain rather than daily grain.
- Financial targets are recorded monthly.
- Daily target comparisons require an explicit allocation methodology if daily target analysis is introduced.
- Stockout Weeks measures weekly snapshot exceptions rather than actual stockout duration.
- Customer-level analytics are outside the scope of the initial six-page report.
- RLS testing in Power BI Desktop does not replace validation of role assignments and access permissions in the Power BI Service.

## 12. Conclusion

Testing and validation form an essential part of the reporting solution.

The approach covers data quality, ETL transformations, semantic model integrity, DAX calculation accuracy, report interactions, drillthrough functionality, and regional security.

By documenting both the validation approach and its supporting evidence, the project demonstrates a focus on analytical reliability rather than visual presentation alone.

---

**Document:** Testing & Validation

**Project:** Retail Performance & Management Intelligence Dashboard

**Status:** In Development
