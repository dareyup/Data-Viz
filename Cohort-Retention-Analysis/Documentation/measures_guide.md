# Measures Guide

Explanations of the 29 measures in the cohort retention model. The formulas are in [measures.dax]

## Key ideas

- **Cohort:** customers grouped by the month of their first purchase.
- **Month N:** months since that first purchase. M0 is the first month.
- **Eligible:** a cohort counts toward month N only if that month has been observed.
- **Disconnected table:** a table with no relationship. `TREATAS` applies its selected values as a filter.

## Base

| Measure | What it does | Worth knowing |
|---|---|---|
| As Of Month | Finds the last month with data | Used in place of today's date, so results don't drift |
| Total Revenue | Adds up revenue | Follows customer and date filters |
| Gross Margin | Adds up gross margin | Basis for lifetime value |
| Active Customers | Counts distinct customers who purchased | A customer with two purchases counts once |

## Cohort and retention

| Measure | What it does | Worth knowing |
|---|---|---|
| Cohort Size | Counts customers in the selected cohorts | Uses `TREATAS` from `DimCohort` |
| Eligible Cohort Size | Counts customers in cohorts old enough to reach month N | The denominator for retention |
| Retained Customers | Counts eligible customers active at month N | Classic means in month N; Rolling means month N or later |
| Retention % | Retained divided by eligible | Totals are weighted by cohort size |
| M1, M3, M6 and M12 Retention % | Retention at months 1, 3, 6 and 12 | Four measures that fix the month number |

## Churn

A churn window of W months means no purchase for at least that long. The default is 2.

| Measure | What it does | Worth knowing |
|---|---|---|
| Cumulative Churn % | Share of a cohort lost by month N | Zero while N is less than W |
| Churned Customers | Counts customers inactive for at least W months as of the last data month | They can still return later |
| Churn Rate % | Churned customers divided by those old enough to have churned | A snapshot, not a monthly rate |
| Monthly Churn % | Share of at-risk customers lost in a given month | Shows the trend over calendar time |
| Avg Monthly Churn % (L12M) | Averages monthly churn over the last 12 months | Feeds predictive CLV |

## Value and unit economics

| Measure | What it does | Worth knowing |
|---|---|---|
| Revenue Retention % | Revenue at month N divided by month 0 revenue | Can exceed 100% |
| Cumulative Margin per Customer | Margin earned through month N per eligible customer | Later months rest on fewer cohorts |
| Historical CLV | Margin earned to date per acquired customer | Newer cohorts are naturally lower |
| Predictive CLV | Estimates future lifetime value: m × (1 + d) / (1 + d − r) | m is margin per active month, r is 1 minus average churn, d is the monthly discount rate |
| Avg CAC | Average acquisition cost per customer | Synthetic costs |
| CLV to CAC | Predictive CLV divided by average CAC | Higher means better return |
| Payback Month | First month cumulative margin covers CAC | Blank if not yet reached |

Predictive CLV assumes retention stays constant, which is a simplification.

## Matrix display

| Measure | What it does | Worth knowing |
|---|---|---|
| Matrix Value | Shows whichever metric is picked in the slicer | A dynamic format string switches between %, count and dollars |
| Heatmap Colour | Chooses each cell's background color | Fixed color bands; hidden measure |
| Heatmap Font Colour | Chooses white or dark text | Keeps text readable; hidden measure |

## Narrative

### Channel Insight
Names the channels with the highest and lowest CLV to CAC under the current filters.

### Onboarding Insight
Compares month-3 retention for cohorts before and after March 2026.

1. Sets March 1, 2026 as the dividing date.
2. Calculates month-3 retention for earlier cohorts.
3. Calculates it for cohorts from March onward.
4. Shows a prompt if either side is blank.
5. Returns both rates and the difference in percentage points.
