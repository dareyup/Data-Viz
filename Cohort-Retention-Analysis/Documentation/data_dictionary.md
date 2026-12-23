# Data dictionary

Synthetic data, December 2024 to November 2026. Regenerate with `07_Data_Generator/generate_data.py`.

## DimCustomer.csv
| Column | Type | Meaning |
|---|---|---|
| CustomerID | int | Customer key |
| CohortMonth | date | Month of first purchase |
| LastActiveMonth | date | Latest month with a purchase |
| LastActiveIndex | int | Months from cohort to last active month |
| Channel | text | Organic, Referral, Paid Search, Paid Social |
| Plan | text | Basic, Plus, Premium |
| Region | text | West, Central, East, International |
| CAC | decimal | Acquisition cost, USD |

## FactTransactions.csv
| Column | Type | Meaning |
|---|---|---|
| TransactionID | int | Purchase key |
| CustomerID | int | Customer |
| TxnDate | date | Purchase date |
| MonthStart | date | First day of purchase month |
| Revenue | decimal | USD |
| GrossMargin | decimal | 72% of revenue |

## SecurityUserRegion.csv
`UserEmail`, `Region`: sample access mapping.

## Patterns planted by the generator
Paid Social retains worse, higher plans retain better, and cohorts from March 2026 have better early retention.
