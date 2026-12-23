# Row-level security

Role **Regional Manager** filters `DimCustomer`, which flows to `FactTransactions`.

```dax
DimCustomer[Region]
    IN CALCULATETABLE (
        VALUES ( SecurityUserRegion[Region] ),
        SecurityUserRegion[UserEmail] = USERPRINCIPALNAME ()
    )
```

## Test (Modeling > View as)
| Other user | Expected regions |
|---|---|
| west.manager@contoso.com | West |
| east.manager@contoso.com | East |
| vp@contoso.com | All four |
| unmapped@contoso.com | No customer data |

Select both **Other user** and **Regional Manager**. The addresses are samples. After publishing, assign members to the role in the semantic model's security settings. RLS applies to users with Viewer access, not workspace Admins, Members or Contributors.
