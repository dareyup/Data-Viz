
 // ============================================================================
 // POWER QUERY TRANSFORMATIONS
 // ============================================================================
 // Project: Retail Analytics
 // File: Power_Query_Transformations.pq
 //
 // DESCRIPTION:
 // Centralized documentation of all Power Query M transformations used
 // to prepare raw source data for the Power BI semantic model.
 //
 // TRANSFORMATION LAYERS:
 // SOURCE  - Import original source files.
 // STAGING - Apply data types and structural changes.
 // CLEAN   - Resolve data-quality issues and derive attributes.
 // MODEL   - Select final columns for the semantic model.
 //
 // Each let...in section represents an independent Power Query query.
 // Copy each section into its own Blank Query in Power BI.
 //
 // SOURCE FILES:
 // products.xlsx
 // stores.xlsx
 // customers.csv
 // employees.csv
 // sales_2025.csv
 // sales_2026.csv
 // inventory.csv
 // labor.csv
 // monthly_targets.xlsx
 // ============================================================================


 // ============================================================================
 // 01. FOLDER PATH
 // ============================================================================
 // Query name: FolderPath

 let
     SourceFolder = "C:\Retail_Analytics\Data\"
 in
     SourceFolder


 // ============================================================================
 // 02. DIMENSION: PRODUCTS
 // ============================================================================
 // Query name: DimProduct
 // Source: products.xlsx

 let
     // SOURCE
     Source = Excel.Workbook(
         File.Contents(FolderPath & "products.xlsx"), null, true
     ),
     RawTable = Source{[Item="Sheet1", Kind="Sheet"]}[Data],
     PromoteHeaders = Table.PromoteHeaders(
         RawTable, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"ProductKey", Int64.Type},
         {"SKU", type text},
         {"ProductName", type text},
         {"Category", type text},
         {"Subcategory", type text},
         {"Brand", type text},
         {"Supplier", type text},
         {"UnitCost", type number},
         {"ListPrice", type number},
         {"ProductStatus", type text},
         {"LaunchDate", type date},
         {"DiscontinuedDate", type date}
     }),

     // CLEAN
     TrimText = Table.TransformColumns(Staged, {
         {"SKU", each if _ = null then null else Text.Trim(_), type text},
         {"Category", each if _ = null then null else Text.Trim(_), type text},
         {"Subcategory", each if _ = null then null else Text.Trim(_), type text},
         {"Brand", each if _ = null then null else Text.Trim(_), type text},
         {"Supplier", each if _ = null then null else Text.Trim(_), type text}
     }),

     NormalizeCategory = Table.TransformColumns(TrimText, {
         {"Category", each if _ = null then null else Text.Proper(_), type text},
         {"Subcategory", each if _ = null then null else Text.Proper(_), type text}
     }),

     StandardSKU = Table.TransformColumns(NormalizeCategory, {
         {"SKU", each if _ = null then null else Text.Replace(_, "_", "-"), type text}
     }),

     FillMissingSupplier = Table.TransformColumns(StandardSKU, {
         {"Supplier", each
             if _ = null or _ = "" then "Unknown Supplier" else _, type text}
     }),

     AddIsDiscontinued = Table.AddColumn(
         FillMissingSupplier,
         "IsDiscontinued",
         each [ProductStatus] = "Discontinued",
         type logical
     ),

     // MODEL
     Model_DimProduct = Table.SelectColumns(AddIsDiscontinued, {
         "ProductKey", "SKU", "ProductName", "Category",
         "Subcategory", "Brand", "Supplier", "UnitCost",
         "ListPrice", "ProductStatus", "IsDiscontinued",
         "LaunchDate", "DiscontinuedDate"
     })
 in
     Model_DimProduct


 // ============================================================================
 // 03. DIMENSION: STORES
 // ============================================================================
 // Query name: DimStore
 // Source: stores.xlsx

 let
     // SOURCE
     Source = Excel.Workbook(
         File.Contents(FolderPath & "stores.xlsx"), null, true
     ),
     RawTable = Source{[Item="Sheet1", Kind="Sheet"]}[Data],
     PromoteHeaders = Table.PromoteHeaders(
         RawTable, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"StoreKey", Int64.Type},
         {"StoreCode", type text},
         {"StoreName", type text},
         {"Region", type text},
         {"State", type text},
         {"City", type text},
         {"StoreType", type text},
         {"OpeningDate", type date},
         {"StoreManager", type text},
         {"SqFt", Int64.Type}
     }),

     // CLEAN
     TrimNames = Table.TransformColumns(Staged, {
         {"StoreName", each if _ = null then null else Text.Trim(_), type text}
     }),

     NormalizeCase = Table.TransformColumns(TrimNames, {
         {"StoreName", each if _ = null then null else Text.Proper(_), type text}
     }),

     AddSizeBand = Table.AddColumn(
         NormalizeCase,
         "StoreSizeBand",
         each
             if [SqFt] = null then "Unknown"
             else if [SqFt] >= 18000 then "Large"
             else if [SqFt] >= 9000 then "Medium"
             else "Small",
         type text
     ),

     // MODEL
     Model_DimStore = Table.SelectColumns(AddSizeBand, {
         "StoreKey", "StoreCode", "StoreName", "Region",
         "State", "City", "StoreType", "StoreSizeBand",
         "OpeningDate", "StoreManager", "SqFt"
     })
 in
     Model_DimStore


 // ============================================================================
 // 04. DIMENSION: CUSTOMERS
 // ============================================================================
 // Query name: DimCustomer
 // Source: customers.csv

 let
     // SOURCE
     Source = Csv.Document(
         File.Contents(FolderPath & "customers.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),
     PromoteHeaders = Table.PromoteHeaders(
         Source, [PromoteAllScalars=true]
     ),

     // STAGING
     ParseJoinDate = Table.TransformColumns(PromoteHeaders, {
         {"JoinDate", each
             if _ = null or Text.Trim(Text.From(_)) = "" then null
             else
                 try Date.FromText(Text.Trim(Text.From(_)),
                     [Format="yyyy-MM-dd", Culture="en-US"])
                 otherwise
                     try Date.FromText(Text.Trim(Text.From(_)),
                         [Format="MM/dd/yyyy", Culture="en-US"])
                     otherwise null,
             type date}
     }),

     Staged = Table.TransformColumnTypes(ParseJoinDate, {
         {"CustomerKey", Int64.Type},
         {"CustomerID", type text},
         {"CustomerSegment", type text},
         {"AgeGroup", type text},
         {"Gender", type text},
         {"LoyaltyTier", type text},
         {"AcquisitionChannel", type text},
         {"City", type text},
         {"State", type text}
     }),

     // CLEAN
     AddOriginalIDFlag = Table.AddColumn(
         Staged,
         "HasOriginalCustomerID",
         each [CustomerID] <> null and Text.Trim([CustomerID]) <> "",
         type logical
     ),

     CleanCustomerID = Table.TransformColumns(AddOriginalIDFlag, {
         {"CustomerID", each
             if _ = null or Text.Trim(_) = "" then null
             else Text.Trim(_), type text}
     }),

     AddCleanID = Table.AddColumn(
         CleanCustomerID,
         "CustomerID_Clean",
         each
             if [CustomerID] = null then
                 "UNKNOWN-" & Text.From([CustomerKey])
             else [CustomerID],
         type text
     ),

     RemoveOriginalID = Table.RemoveColumns(AddCleanID, {"CustomerID"}),

     RenameCustomerID = Table.RenameColumns(RemoveOriginalID, {
         {"CustomerID_Clean", "CustomerID"}
     }),

     NormalizeCity = Table.TransformColumns(RenameCustomerID, {
         {"City", each if _ = null then null else Text.Proper(Text.Trim(_)), type text}
     }),

     // MODEL
     Model_DimCustomer = Table.SelectColumns(NormalizeCity, {
         "CustomerKey", "CustomerID", "HasOriginalCustomerID",
         "CustomerSegment", "AgeGroup", "Gender", "LoyaltyTier",
         "AcquisitionChannel", "City", "State", "JoinDate"
     })
 in
     Model_DimCustomer


 // ============================================================================
 // 05. DIMENSION: EMPLOYEES
 // ============================================================================
 // Query name: DimEmployee
 // Source: employees.csv

 let
     // SOURCE
     Source = Csv.Document(
         File.Contents(FolderPath & "employees.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),
     PromoteHeaders = Table.PromoteHeaders(
         Source, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"EmployeeKey", Int64.Type},
         {"EmployeeID", type text},
         {"EmployeeName", type text},
         {"StoreKey", Int64.Type},
         {"Role", type text},
         {"Department", type text},
         {"HireDate", type date},
         {"EmploymentStatus", type text},
         {"_OutdatedStoreFlag", type logical}
     }),

     // CLEAN
     RenameFlag = Table.RenameColumns(Staged, {
         {"_OutdatedStoreFlag", "HasOutdatedStoreAssignment"}
     }),

     // MODEL
     Model_DimEmployee = Table.SelectColumns(RenameFlag, {
         "EmployeeKey", "EmployeeID", "EmployeeName",
         "StoreKey", "Role", "Department", "HireDate",
         "EmploymentStatus", "HasOutdatedStoreAssignment"
     })
 in
     Model_DimEmployee



 // ============================================================================
 // 06. FACT: SALES
 // ============================================================================
 // Query name: FactSales
 // Sources: sales_2025.csv and sales_2026.csv

 let
     // SOURCE
     Source2025 = Csv.Document(
         File.Contents(FolderPath & "sales_2025.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),

     Source2026 = Csv.Document(
         File.Contents(FolderPath & "sales_2026.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),

     Promoted2025 = Table.PromoteHeaders(
         Source2025, [PromoteAllScalars=true]
     ),

     Promoted2026 = Table.PromoteHeaders(
         Source2026, [PromoteAllScalars=true]
     ),

     Appended = Table.Combine({Promoted2025, Promoted2026}),

     // STAGING
     NormalizeDateKey = Table.TransformColumns(Appended, {
         {"DateKey", each
             if _ = null then null
             else
                 let
                     DateText = Text.Trim(Text.From(_)),
                     NormalizedDate =
                         if Text.Contains(DateText, "/") then
                             Number.FromText(
                                 Date.ToText(
                                     Date.FromText(DateText,
                                         [Format="MM/dd/yyyy", Culture="en-US"]),
                                     [Format="yyyyMMdd"]
                                 )
                             )
                         else
                             Number.FromText(DateText)
                 in
                     Int64.From(NormalizedDate),
             Int64.Type}
     }),

     Staged = Table.TransformColumnTypes(NormalizeDateKey, {
         {"SalesKey", Int64.Type},
         {"DateKey", Int64.Type},
         {"StoreKey", Int64.Type},
         {"ProductKey", Int64.Type},
         {"CustomerKey", Int64.Type},
         {"EmployeeKey", Int64.Type},
         {"TransactionID", type text},
         {"Quantity", Int64.Type},
         {"UnitPrice", type number},
         {"GrossSales", type number},
         {"DiscountAmount", type number},
         {"NetSales", type number},
         {"COGS", type number},
         {"GrossProfit", type number},
         {"ReturnFlag", type text}
     }),

     // CLEAN
     RemoveDuplicates = Table.Distinct(Staged),

     AddIsGuestSale = Table.AddColumn(
         RemoveDuplicates,
         "IsGuestCustomer",
         each [CustomerKey] = null,
         type logical
     ),

     AddReturnFlag = Table.AddColumn(
         AddIsGuestSale,
         "IsReturn",
         each
             Text.Upper(if [ReturnFlag] = null then "" else [ReturnFlag]) = "Y"
             or ([Quantity] <> null and [Quantity] < 0),
         type logical
     ),

     // Validate foreign keys against dimension tables
     ValidStoreKeys = List.Buffer(DimStore[StoreKey]),
     ValidProductKeys = List.Buffer(DimProduct[ProductKey]),

     AddStoreValidation = Table.AddColumn(
         AddReturnFlag,
         "IsValidStoreKey",
         each [StoreKey] <> null and List.Contains(ValidStoreKeys, [StoreKey]),
         type logical
     ),

     AddProductValidation = Table.AddColumn(
         AddStoreValidation,
         "IsValidProductKey",
         each [ProductKey] <> null and List.Contains(ValidProductKeys, [ProductKey]),
         type logical
     ),

     // MODEL
     Model_FactSales = Table.SelectColumns(AddProductValidation, {
         "SalesKey", "DateKey", "StoreKey", "ProductKey",
         "CustomerKey", "EmployeeKey", "TransactionID",
         "Quantity", "UnitPrice", "GrossSales", "DiscountAmount",
         "NetSales", "COGS", "GrossProfit", "ReturnFlag",
         "IsReturn", "IsGuestCustomer",
         "IsValidStoreKey", "IsValidProductKey"
     })
 in
     Model_FactSales


 // ============================================================================
 // 07. FACT: INVENTORY
 // ============================================================================
 // Query name: FactInventory
 // Source: inventory.csv

 let
     // SOURCE
     Source = Csv.Document(
         File.Contents(FolderPath & "inventory.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),
     PromoteHeaders = Table.PromoteHeaders(
         Source, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"DateKey", Int64.Type},
         {"StoreKey", Int64.Type},
         {"ProductKey", Int64.Type},
         {"BeginningInventory", Int64.Type},
         {"Receipts", Int64.Type},
         {"UnitsSold", Int64.Type},
         {"EndingInventory", Int64.Type},
         {"InventoryValue", type number},
         {"StockoutFlag", type text}
     }),

     // CLEAN
     AddReconciliationVariance = Table.AddColumn(
         Staged,
         "ReconciliationVariance",
         each
             if [BeginningInventory] = null
                 or [Receipts] = null
                 or [UnitsSold] = null
                 or [EndingInventory] = null
             then null
             else [EndingInventory] -
                 ([BeginningInventory] + [Receipts] - [UnitsSold]),
         Int64.Type
     ),

     AddIsStockout = Table.AddColumn(
         AddReconciliationVariance,
         "IsStockout",
         each Text.Upper(
             if [StockoutFlag] = null then "" else [StockoutFlag]
         ) = "Y",
         type logical
     ),

     AddIsExcess = Table.AddColumn(
         AddIsStockout,
         "IsExcessCandidate",
         each
             [EndingInventory] <> null
             and [UnitsSold] <> null
             and [UnitsSold] >= 0
             and [EndingInventory] > Number.RoundUp([UnitsSold] * 4, 0),
         type logical
     ),

     // MODEL
     Model_FactInventory = Table.SelectColumns(AddIsExcess, {
         "DateKey", "StoreKey", "ProductKey",
         "BeginningInventory", "Receipts", "UnitsSold",
         "EndingInventory", "InventoryValue", "StockoutFlag",
         "IsStockout", "IsExcessCandidate", "ReconciliationVariance"
     })
 in
     Model_FactInventory


 // ============================================================================
 // 08. FACT: LABOR
 // ============================================================================
 // Query name: FactLabor
 // Source: labor.csv

 let
     // SOURCE
     Source = Csv.Document(
         File.Contents(FolderPath & "labor.csv"),
         [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
     ),
     PromoteHeaders = Table.PromoteHeaders(
         Source, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"DateKey", Int64.Type},
         {"StoreKey", Int64.Type},
         {"EmployeeKey", Int64.Type},
         {"RegularHours", type number},
         {"OvertimeHours", type number},
         {"LaborCost", type number},
         {"OvertimeCost", type number}
     }),

     // CLEAN
     AddTotalHours = Table.AddColumn(
         Staged,
         "TotalHours",
         each
             if [RegularHours] = null or [OvertimeHours] = null
             then null
             else [RegularHours] + [OvertimeHours],
         type number
     ),

     AddTotalLaborCost = Table.AddColumn(
         AddTotalHours,
         "TotalLaborCost",
         each
             if [LaborCost] = null or [OvertimeCost] = null
             then null
             else [LaborCost] + [OvertimeCost],
         type number
     ),

     // MODEL
     Model_FactLabor = Table.SelectColumns(AddTotalLaborCost, {
         "DateKey", "StoreKey", "EmployeeKey",
         "RegularHours", "OvertimeHours", "TotalHours",
         "LaborCost", "OvertimeCost", "TotalLaborCost"
     })
 in
     Model_FactLabor


 // ============================================================================
 // 09. FACT: MONTHLY TARGETS
 // ============================================================================
 // Query name: FactTarget
 // Source: monthly_targets.xlsx

 let
     // SOURCE
     Source = Excel.Workbook(
         File.Contents(FolderPath & "monthly_targets.xlsx"), null, true
     ),
     RawTable = Source{[Item="Sheet1", Kind="Sheet"]}[Data],
     PromoteHeaders = Table.PromoteHeaders(
         RawTable, [PromoteAllScalars=true]
     ),

     // STAGING
     Staged = Table.TransformColumnTypes(PromoteHeaders, {
         {"MonthKey", Int64.Type},
         {"StoreKey", Int64.Type},
         {"SalesTarget", type number},
         {"GrossMarginTarget", type number},
         {"LaborCostTarget", type number},
         {"InventoryTarget", type number}
     }),

     // CLEAN
     GroupedAvg = Table.Group(Staged, {"StoreKey"}, {
         {"AvgMargin", each
             List.Average(List.RemoveNulls([GrossMarginTarget])),
             type nullable number}
     }),

     Joined = Table.NestedJoin(
         Staged,
         {"StoreKey"},
         GroupedAvg,
         {"StoreKey"},
         "AvgLookup",
         JoinKind.LeftOuter
     ),

     Expanded = Table.ExpandTableColumn(
         Joined,
         "AvgLookup",
         {"AvgMargin"},
         {"AvgMargin"}
     ),

     ImputeMargin = Table.AddColumn(
         Expanded,
         "GrossMarginTargetFilled",
         each
             if [GrossMarginTarget] = null
             then [AvgMargin]
             else [GrossMarginTarget],
         type nullable number
     ),

     // MODEL
     Model_FactTarget = Table.SelectColumns(ImputeMargin, {
         "MonthKey", "StoreKey", "SalesTarget",
         "GrossMarginTargetFilled", "LaborCostTarget",
         "InventoryTarget"
     })
 in
     Model_FactTarget


 // ============================================================================
 // 10. DIMENSION: DATE
 // ============================================================================
 // Query name: DimDate
 // Source: Generated within Power Query.

 let
     // SOURCE
     StartDate = #date(2025, 1, 1),
     EndDate = #date(2026, 12, 31),

     DayCount = Duration.Days(EndDate - StartDate) + 1,

     DateList = List.Dates(
         StartDate,
         DayCount,
         #duration(1, 0, 0, 0)
     ),

     ToTable = Table.FromList(
         DateList,
         Splitter.SplitByNothing(),
         {"Date"}
     ),

     // STAGING
     ChangedType = Table.TransformColumnTypes(ToTable, {
         {"Date", type date}
     }),

     // CLEAN / DERIVED ATTRIBUTES
     AddDateKey = Table.AddColumn(
         ChangedType,
         "DateKey",
         each Int64.From(Number.FromText(
             Date.ToText([Date], [Format="yyyyMMdd"])
         )),
         Int64.Type
     ),

     AddYear = Table.AddColumn(
         AddDateKey,
         "Year",
         each Date.Year([Date]),
         Int64.Type
     ),

     AddMonthKey = Table.AddColumn(
         AddYear,
         "MonthKey",
         each Date.Year([Date]) * 100 + Date.Month([Date]),
         Int64.Type
     ),

     AddMonthName = Table.AddColumn(
         AddMonthKey,
         "MonthName",
         each Date.ToText([Date], [Format="MMMM"]),
         type text
     ),

     AddMonthShort = Table.AddColumn(
         AddMonthName,
         "MonthShort",
         each Date.ToText([Date], [Format="MMM"]),
         type text
     ),

     AddQuarter = Table.AddColumn(
         AddMonthShort,
         "Quarter",
         each "Q" & Number.ToText(Date.QuarterOfYear([Date])),
         type text
     ),

     AddYearQuarter = Table.AddColumn(
         AddQuarter,
         "YearQuarter",
         each Number.ToText(Date.Year([Date])) & "-" & [Quarter],
         type text
     ),

     AddWeekday = Table.AddColumn(
         AddYearQuarter,
         "WeekdayName",
         each Date.ToText([Date], [Format="dddd"]),
         type text
     ),

     AddIsWeekend = Table.AddColumn(
         AddWeekday,
         "IsWeekend",
         each Date.DayOfWeek([Date], Day.Monday) >= 5,
         type logical
     ),

     AddFiscalYear = Table.AddColumn(
         AddIsWeekend,
         "FiscalYear",
         each Date.Year([Date]),
         Int64.Type
     ),

     AddDayOfYear = Table.AddColumn(
         AddFiscalYear,
         "DayOfYear",
         each Date.DayOfYear([Date]),
         Int64.Type
     ),

     // MODEL
     Model_DimDate = Table.SelectColumns(AddDayOfYear, {
         "DateKey", "Date", "Year", "MonthKey",
         "MonthName", "MonthShort", "Quarter",
         "YearQuarter", "WeekdayName", "IsWeekend",
         "FiscalYear", "DayOfYear"
     })
 in
     Model_DimDate
