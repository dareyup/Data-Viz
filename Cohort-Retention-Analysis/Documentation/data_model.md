# Data model

```mermaid
erDiagram
    DimCustomer ||--o{ FactTransactions : CustomerID
    DimDate ||--o{ FactTransactions : "Date = TxnDate"
```

| Table | Type | Grain | Key |
|---|---|---|---|
| FactTransactions | Fact | One purchase | TransactionID |
| DimCustomer | Dimension | One customer | CustomerID |
| DimDate | Date table | One day | Date |
| DimCohort | Disconnected | One acquisition month (24) | CohortMonth |
| DimPeriod | Disconnected | Months since acquisition (0–23) | PeriodIndex |
| pMetric, pRetentionBasis, pChurnWindow, pDiscountRate | Disconnected parameters | One option | — |
| SecurityUserRegion | Hidden security map | User and region | — |
| _Measures | Measure home | — | — |

## Relationships
Both are many-to-one and single direction, from fact to dimension.

## Virtual relationships
`TREATAS` maps `DimCohort[CohortMonth]` to `DimCustomer[CohortMonth]`, and the computed month (cohort + N) to `DimDate[MonthStart]`.

## Why the cohort axis is disconnected
Each cell needs an acquisition month and an activity month derived from it. Keeping the axis separate makes that logic explicit. The trade-off is more formula-engine work than a physical relationship with a precomputed month index.
