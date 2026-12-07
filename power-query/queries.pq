// =====================================================================
// Supply Chain Analytics — Power Query (M)
// Create a text parameter  DataFolder  = "C:\...\supply-chain-analytics\data\"
// =====================================================================

// ---------- fnLoadCsv (helper function) ----------
(fileName as text) as table =>
let
    Source   = Csv.Document ( File.Contents ( DataFolder & fileName ),
                 [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv] ),
    Promoted = Table.PromoteHeaders ( Source, [PromoteAllScalars = true] )
in
    Promoted

// ---------- FactPurchaseOrders ----------
let
    Source = fnLoadCsv ( "FactPurchaseOrders.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"PONumber", type text}, {"OrderDate", type date}, {"SupplierKey", Int64.Type},
               {"ItemKey", Int64.Type}, {"WarehouseKey", type text}, {"OrderedQty", Int64.Type},
               {"UnitCostINR", Currency.Type}, {"PromisedDate", type date}, {"ReceivedDate", type date},
               {"ReceivedQty", Int64.Type}, {"DefectiveQty", Int64.Type}, {"Status", type text} }, "en-US" ),

    IsOnTime = Table.AddColumn ( Typed, "IsOnTime", each
                 if [Status] = "Closed" then [ReceivedDate] <= [PromisedDate] else null, type nullable logical ),

    LeadTime = Table.AddColumn ( IsOnTime, "LeadTimeDays", each
                 if [ReceivedDate] = null then null else Duration.Days ( [ReceivedDate] - [OrderDate] ), Int64.Type ),

    DaysLate = Table.AddColumn ( LeadTime, "DaysLate", each
                 if [ReceivedDate] = null then null
                 else List.Max ( { 0, Duration.Days ( [ReceivedDate] - [PromisedDate] ) } ), Int64.Type ),

    Spend    = Table.AddColumn ( DaysLate, "LineSpendINR", each [OrderedQty] * [UnitCostINR], Currency.Type )
in
    Spend

// ---------- FactInventorySnapshot ----------
let
    Source = fnLoadCsv ( "FactInventorySnapshot.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"SnapshotDate", type date}, {"ItemKey", Int64.Type}, {"WarehouseKey", type text},
               {"OnHandUnits", Int64.Type}, {"MonthlyDemandUnits", Int64.Type},
               {"UnitsShipped", Int64.Type}, {"StockoutDays", Int64.Type} }, "en-US" )
in
    Typed

// ---------- DimSupplier ----------
let
    Source = fnLoadCsv ( "DimSupplier.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"SupplierKey", Int64.Type}, {"SupplierName", type text}, {"Country", type text},
               {"StandardLeadTimeDays", Int64.Type}, {"ReliabilityTier", type text} }, "en-US" ),
    Region = Table.AddColumn ( Typed, "SourcingRegion", each
               if [Country] = "India" then "Domestic"
               else if List.Contains ( {"China", "Vietnam", "Taiwan"}, [Country] ) then "Asia-Pacific"
               else "Europe", type text )
in
    Region

// ---------- DimItem ----------
let
    Source = fnLoadCsv ( "DimItem.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"ItemKey", Int64.Type}, {"SKU", type text}, {"ItemName", type text},
               {"Category", type text}, {"UnitCostINR", Currency.Type}, {"ABCClass", type text},
               {"SafetyStockUnits", Int64.Type}, {"ReorderPointUnits", Int64.Type},
               {"PrimarySupplierKey", Int64.Type} }, "en-US" )
in
    Typed

// ---------- DimWarehouse ----------
let
    Source = fnLoadCsv ( "DimWarehouse.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"WarehouseKey", type text}, {"WarehouseName", type text}, {"Region", type text} } )
in
    Typed
