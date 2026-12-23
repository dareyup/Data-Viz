# Testing

## Control totals (calculated in pandas)
| Measure | Expected |
|---|---|
| Customers | 6,738.0000 |
| Transactions | 41,747.0000 |
| Total Revenue | 2,060,423.3300 |
| M1 Retention % | 0.6543 |
| M3 Retention % | 0.5279 |
| M6 Retention % | 0.4268 |
| M12 Retention % | 0.3064 |
| Churn Rate % (window 2) | 0.5699 |
| Historical CLV | 220.1699 |

Percentages are shown as fractions.

## Checks completed on the project files
- [x] Report and project JSON validated against Microsoft's published schemas
- [x] TMDL parsed and model validated with the Microsoft Tabular Object Model library

## Checks to complete in Power BI Desktop
- [ ] Refresh succeeds
- [ ] `03_DAX/reconciliation_tests.dax`: first query matches the totals above
- [ ] Second query returns no rows
- [ ] All pages render; heatmap colors and drillthrough work
- [ ] RLS tests in `04_Model/rls.md` pass
