// Sales_Data: cleans the raw sales export (Sales_Data_Raw sheet)
// Change the file path to where you saved data/sales_practice.xlsx
let
    Source       = Excel.Workbook(File.Contents("C:\path\to\data\sales_practice.xlsx"), null, true),
    Raw          = Source{[Item="Sales_Data_Raw", Kind="Sheet"]}[Data],
    // 1. Skip the title rows above the header row, then promote it
    RemovedTop   = Table.Skip(Raw, each [Column1] <> "OrderID"),
    Promoted     = Table.PromoteHeaders(RemovedTop, [PromoteAllScalars = true]),
    // 2. Remove blank rows (31)
    RemovedBlank = Table.SelectRows(Promoted, each not List.IsEmpty(List.RemoveMatchingItems(Record.FieldValues(_), {"", null}))),
    // 3. Remove exact duplicate rows (25) -> 1,500 orders
    //    Done before Fill Down, because filling nulls can make duplicates stop matching
    RemovedDup   = Table.Distinct(RemovedBlank),
    // 4. Fill down missing SalesRep values (76)
    FilledDown   = Table.FillDown(RemovedDup, {"SalesRep"}),
    // 5. Unify 7 spellings of the country names into Egypt / Saudi Arabia
    CleanCountry = Table.TransformColumns(FilledDown, {{"Country", Text.Proper, type text}}),
    // 6. Split "Cairo - East" into City and Zone
    SplitCity    = Table.SplitColumn(CleanCountry, "CityZone", Splitter.SplitTextByDelimiter(" - ", QuoteStyle.Csv), {"City", "Zone"}),
    // 7. Drop system columns
    RemovedCols  = Table.RemoveColumns(SplitCity, {"System_Log_ID", "Internal_Notes"}),
    // 8. Data types
    Typed        = Table.TransformColumnTypes(RemovedCols, {
                      {"OrderID", Int64.Type}, {"OrderDate", type date}, {"Country", type text},
                      {"City", type text}, {"Zone", type text}, {"Product", type text},
                      {"Category", type text}, {"Quantity", Int64.Type}, {"UnitPrice", Int64.Type},
                      {"DiscountRate", type number}, {"SalesRep", type text}, {"Channel", type text},
                      {"Status", type text}, {"Stage", type text}}),
    // 9. Order Type: 10+ units = Bulk Order
    OrderType    = Table.AddColumn(Typed, "Order Type", each if [Quantity] >= 10 then "Bulk Order" else "Standard Order", type text)
in
    OrderType


// Sales_Monthly: duplicate of Sales_Data, summed by month for the actual vs plan chart
// (steps added after OrderType in the duplicated query)
//    AddSales  = Table.AddColumn(OrderType, "Sales_Actual", each [UnitPrice] * [Quantity], Int64.Type),
//    AddMonth  = Table.AddColumn(AddSales, "Start of Month", each Date.StartOfMonth([OrderDate]), type date),
//    Grouped   = Table.Group(AddMonth, {"Start of Month"}, {{"Sales_Actual", each List.Sum([Sales_Actual]), type number}})
