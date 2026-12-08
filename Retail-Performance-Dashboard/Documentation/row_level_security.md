
# Row-Level Security (RLS) Documentation

## 1. Overview

Row-Level Security (RLS) was implemented to control access to store and regional reporting based on the signed-in user's identity.

The objective is to ensure that Regional Managers can only access data relating to their assigned regions, while corporate management roles retain unrestricted access.

The implementation uses dynamic security based on USERPRINCIPALNAME(), avoiding the need to maintain separate hard-coded security roles for each region.

## 2. Business Requirement

Regional Managers should only have access to the stores and associated performance data within their assigned regions.

For example, a Regional Manager assigned to the West region should not be able to access East, Central, South or North regional data.

Corporate roles, including:

- VP of Operations
- Finance Director
- Inventory Manager
- HR / Workforce Manager

require access to all regions.

## 3. Security Architecture

A dedicated mapping table named `SecurityRegionMap` is used to associate user identities with authorised regions.

### SecurityRegionMap

| UserPrincipalName | Region |
|---|---|
| west.manager@example.com | West |
| east.manager@example.com | East |
| central.manager@example.com | Central |
| south.manager@example.com | South |
| north.manager@example.com | North |

*Example identities are illustrative placeholders.*

The table is disconnected from the main semantic model and is referenced directly within the RLS filter expression.

This avoids introducing additional relationship paths into the dimensional model.

## 4. Dynamic Role Implementation

A single dynamic role named `Regional Manager` is configured in Power BI Desktop.

**Security configuration:**

- Role: Regional Manager
- Filtered table: DimStore
- Identity function: USERPRINCIPALNAME()
- Region lookup: SecurityRegionMap

### DAX Security Expression

```dax
DimStore[Region] =
    LOOKUPVALUE (
        SecurityRegionMap[Region],
        SecurityRegionMap[UserPrincipalName],
        USERPRINCIPALNAME()
    )
```

The expression identifies the signed-in user's UPN and retrieves their authorised region.

The resulting filter is applied to DimStore.

Because all four fact tables have active, single-direction relationships from DimStore, the regional filter propagates to:

- FactSales
- FactInventory
- FactLabor
- FactTarget

No separate security filters are required on the individual fact tables.

## 5. Security Behaviour

### Regional Managers

Regional Managers are assigned to the `Regional Manager` role and mapped to their authorised region through SecurityRegionMap.

A manager assigned to multiple regions can have multiple mapping rows.

### Corporate Management

Corporate users are not assigned to the Regional Manager role.

When they are not members of another restrictive role, they retain unrestricted access to all regional data.

### Unmapped Users

If USERPRINCIPALNAME() does not match a mapping entry, LOOKUPVALUE returns BLANK().

The resulting DimStore filter matches no regional stores, ensuring the security configuration fails closed rather than granting unrestricted access.

## 6. RLS Testing & Validation

RLS testing is performed using Power BI Desktop:

**Modeling → View As → Regional Manager**

Test scenarios include:

1. Confirm that a West Regional Manager can only access West region data.
2. Confirm that East, Central, South and North stores are excluded.
3. Verify that sales, inventory, labour and target KPIs recalculate within the authorised region.
4. Confirm that drillthrough cannot expose data from unauthorised stores.
5. Verify that product performance reflects transactions from authorised stores.
6. Test an unmapped user and confirm that no store data is returned.
7. Confirm that corporate users retain unrestricted access when not assigned to a restrictive role.

After publishing, role membership must be configured in the Power BI Service under the semantic model's Security settings.

## 7. Design Decisions

### Dynamic Rather Than Hard-Coded Roles

A single dynamic role is used instead of creating five separate regional roles.

This simplifies maintenance and allows new regional managers to be added through the mapping table.

### Security Applied at Dimension Level

Filtering DimStore allows the existing relationships to propagate the security context to all related fact tables.

This avoids duplicating security expressions across multiple tables.

### Disconnected Security Mapping

SecurityRegionMap has no physical relationship to the main semantic model.

It is referenced directly in the role's DAX expression.

### Fail-Closed Behaviour

Unmapped users receive no store-level data rather than unrestricted access.

This provides a safer default for regional reporting.

---

**Document:** Row-Level Security Documentation

**Project:** Retail Performance & Management Intelligence Dashboard

**Status:** In Development
