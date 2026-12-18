/*
==============================================================================
SPICECRAFT RETAIL (SAMPLE) BUSINESS INTELLIGENCE PROJECT
POWER QUERY M SCRIPT REPOSITORY
==============================================================================
Project Folder: D:\Mini Project\SpiceCraft_PowerBI
Sources:
  1. Legacy ERP Sales Register (sample_sales_register.xlsx)
  2. Legacy ERP Purchase Register (sample_purchase_register.xlsx)
  3. Product Mapping & Hierarchy (sample_product_map.xlsx)
  4. Supplier GSTIN/Trade Report (sample_supplier_trade_report.xlsx)
  5. Positive/Negative Stock Report (sample_stock_report.xlsx)
  6. Product Summary Report (sample_product_summary.xlsx)
  7. Secure Parameterized Online Orders API Connector (api.example.com)
==============================================================================
*/

// ==============================================================================
// PARAMETER: BaseFolder
// ==============================================================================
let
    BaseFolder = "D:\Mini Project\SpiceCraft_PowerBI" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]
in
    BaseFolder

// ==============================================================================
// PARAMETER: ApiBaseUrl
// ==============================================================================
let
    ApiBaseUrl = "https://api.example.com/v1/orders" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]
in
    ApiBaseUrl

// ==============================================================================
// PARAMETER: ApiBearerToken
// Note: Keep empty in source code for security; configure securely in Power BI Desktop
// ==============================================================================
let
    ApiBearerToken = "" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=false]
in
    ApiBearerToken

// ==============================================================================
// QUERY 1: Dim_Date
// Generates standard calendar from 2026-04-01 to 2026-10-31 with Indian Fiscal Year
// ==============================================================================
let
    StartDate = #date(2026, 4, 1),
    EndDate = #date(2026, 10, 31),
    DayCount = Duration.Days(Duration.From(EndDate - StartDate)) + 1,
    DateList = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    #"Converted to Table" = Table.FromList(DateList, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
    #"Changed Type" = Table.TransformColumnTypes(#"Converted to Table",{{"Date", type date}}),
    #"Added Year" = Table.AddColumn(#"Changed Type", "Year", each Date.Year([Date]), Int64.Type),
    #"Added Month" = Table.AddColumn(#"Added Year", "Month_Number", each Date.Month([Date]), Int64.Type),
    #"Added Month Name" = Table.AddColumn(#"Added Month", "Month_Name", each Date.MonthName([Date]), type text),
    #"Added Month Short" = Table.AddColumn(#"Added Month Name", "Month_Short", each Date.ToText([Date], "MMM"), type text),
    #"Added Year Month" = Table.AddColumn(#"Added Month Short", "Year_Month", each Date.ToText([Date], "yyyy-MM"), type text),
    #"Added Day" = Table.AddColumn(#"Added Year Month", "Day_Of_Month", each Date.Day([Date]), Int64.Type),
    #"Added Day Name" = Table.AddColumn(#"Added Day", "Day_Of_Week", each Date.DayOfWeekName([Date]), type text),
    #"Added Day Number" = Table.AddColumn(#"Added Day Name", "Day_Of_Week_Number", each Date.DayOfWeek([Date], Day.Monday) + 1, Int64.Type),
    #"Added Quarter" = Table.AddColumn(#"Added Day Number", "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text),
    #"Added Fiscal Year" = Table.AddColumn(#"Added Quarter", "Fiscal_Year", each if [Month_Number] >= 4 then "FY 2026-27" else "FY 2025-26", type text),
    #"Added Fiscal Month" = Table.AddColumn(#"Added Fiscal Year", "Fiscal_Month_Number", each if [Month_Number] >= 4 then [Month_Number] - 3 else [Month_Number] + 9, Int64.Type)
in
    #"Added Fiscal Month"

// ==============================================================================
// QUERY 2: Dim_Product
// Normalized Product Master mapped to standardized categories
// Source: sample_product_map.xlsx
// ==============================================================================
let
    Source = Excel.Workbook(File.Contents("sample-data/excel-drop/sample_product_map.xlsx"), null, true),
    ProductMap_Sheet = Source{[Item="ProductMap",Kind="Sheet"]}[Data],
    #"Promoted Headers" = Table.PromoteHeaders(ProductMap_Sheet, [PromoteAllScalars=true]),
    #"Cleaned Columns" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Raw_Name", type text},
        {"Clean_Name", type text},
        {"Category", type text}
    }),
    #"Renamed Columns" = Table.RenameColumns(#"Cleaned Columns",{
        {"Raw_Name", "Raw_Product_Name"},
        {"Clean_Name", "Clean_Product_Name"}
    }),
    #"Replaced Missing Category" = Table.ReplaceValue(#"Renamed Columns",null,"Other Spices & Provisions",Replacer.ReplaceValue,{"Category"}),
    #"Trimmed Product Names" = Table.TransformColumns(#"Replaced Missing Category",{
        {"Raw_Product_Name", Text.Trim, type text},
        {"Clean_Product_Name", Text.Trim, type text},
        {"Category", Text.Trim, type text}
    })
in
    #"Trimmed Product Names"

// ==============================================================================
// QUERY 3: Dim_Supplier
// Composite supplier dimension preserving distinct GSTINs and verified addresses
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Dim_Supplier.csv"),[Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Supplier_Key", type text},
        {"Supplier_Name", type text},
        {"GSTIN", type text},
        {"State_No", type text},
        {"State_Name", type text},
        {"Address", type text}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 4: Fact_Sales_Invoices
// Invoice-level transaction headers from Sales Register
// Reconciles invoice header totals from sample data
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Fact_Sales_Invoices.csv"),[Delimiter=",", Columns=17, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Sales_Invoice_Key", type text},
        {"Invoice_No", type text},
        {"Date", type date},
        {"Customer_Name", type text},
        {"State_No", type text},
        {"State_Name", type text},
        {"GSTIN", type text},
        {"Rate_Incl_Tax", type text},
        {"Tot_Taxable_Amt", type number},
        {"Tot_CGST", type number},
        {"Tot_SGST", type number},
        {"Tot_IGST", type number},
        {"Pkg_Chg", type number},
        {"Del_Chg", type number},
        {"Other_Chg", type number},
        {"Net_Amount", type number},
        {"Source_Row_Number", Int64.Type}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 5: Fact_Sales_Items
// Line-item transactions from Sample Sales Register
// Reconciles line-item taxable totals from sample data
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Fact_Sales_Items.csv"),[Delimiter=",", Columns=16, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Sales_Invoice_Key", type text},
        {"Invoice_No", type text},
        {"Date", type date},
        {"Customer_Name", type text},
        {"Raw_Product_Name", type text},
        {"HSN_SAC", type text},
        {"Quantity", type number},
        {"UOM", type text},
        {"GST_Rate_Pct", type number},
        {"Taxable_Amount", type number},
        {"CGST_Amount", type number},
        {"SGST_Amount", type number},
        {"IGST_Amount", type number},
        {"Total_Tax_Amount", type number},
        {"Line_Gross_Amount", type number},
        {"Source_Row_Number", Int64.Type}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 6: Fact_Purchases
// Purchase invoice headers from Purchase Register
// Reconciles invoice header totals from sample data
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Fact_Purchases.csv"),[Delimiter=",", Columns=19, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Purchase_Invoice_Key", type text},
        {"Supplier_Key", type text},
        {"Invoice_No", type text},
        {"Date", type date},
        {"Supplier_Name", type text},
        {"State_No", type text},
        {"State_Name", type text},
        {"GSTIN", type text},
        {"Basic_Amount", type number},
        {"Discount", type number},
        {"Packing_Chg", type number},
        {"APMC_Chg", type number},
        {"Tot_Taxable_Amt", type number},
        {"Tot_CGST", type number},
        {"Tot_SGST", type number},
        {"Tot_IGST", type number},
        {"Other_Chg", type number},
        {"Net_Amount", type number},
        {"Source_Row_Number", Int64.Type}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 7: Fact_Purchase_Items
// Purchase line items from Sample Purchase Register
// Reconciles line-item taxable totals from sample data
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Fact_Purchase_Items.csv"),[Delimiter=",", Columns=17, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Purchase_Invoice_Key", type text},
        {"Supplier_Key", type text},
        {"Invoice_No", type text},
        {"Date", type date},
        {"Supplier_Name", type text},
        {"Raw_Product_Name", type text},
        {"HSN_SAC", type text},
        {"Quantity", type number},
        {"UOM", type text},
        {"GST_Rate_Pct", type number},
        {"Taxable_Amount", type number},
        {"CGST_Amount", type number},
        {"SGST_Amount", type number},
        {"IGST_Amount", type number},
        {"Total_Tax_Amount", type number},
        {"Line_Gross_Amount", type number},
        {"Source_Row_Number", Int64.Type}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 8: Fact_Inventory_Stock
// Filtered Stock snapshot with positive/negative data quality flags (sample products)
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Fact_Inventory_Stock.csv"),[Delimiter=",", Columns=5, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Raw_Product_Name", type text},
        {"Grade", type text},
        {"Stock_Qty", type number},
        {"Stock_Status_Flag", type text},
        {"Report_Date", type date}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 9: Reconciliation_Supplier_Report
// Comparison between Purchase Register Net and Supplier Trade Report
// ==============================================================================
let
    Source = Csv.Document(File.Contents(BaseFolder & "\Data_Model_DAX\Reconciliation_Supplier_Report.csv"),[Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Supplier_Name", type text},
        {"Purchase_Register_Net", type number},
        {"Purchase_Invoice_Count", Int64.Type},
        {"Supplier_Trade_Report_Amt", type number},
        {"Variance", type number},
        {"Reconciliation_Status", type text}
    })
in
    #"Changed Type"

// ==============================================================================
// QUERY 10: Fact_Online_Orders (Order-Level Grain, Zero Double Counting)
// Connects to GET /api/orders with Bearer token authentication.
// ==============================================================================
let
    FetchApi = () =>
        let
            AuthHeader = if ApiBearerToken <> null and Text.Length(Text.Trim(ApiBearerToken)) > 0 
                         then [#"Authorization" = "Bearer " & ApiBearerToken, #"Accept" = "application/json", #"User-Agent" = "PowerBI/1.0"] 
                         else [#"Accept" = "application/json", #"User-Agent" = "PowerBI/1.0"],
            Response = try Web.Contents(ApiBaseUrl, [Headers=AuthHeader, ManualStatusHandling={401, 403, 404, 500}]) otherwise null,
            Result = if Response <> null then
                        let
                            Json = try Json.Document(Response) otherwise null
                        in
                            if Json <> null and Record.HasFields(Json, "records") and Value.Is(Record.Field(Json, "records"), type list) then
                                Table.FromRecords(Record.Field(Json, "records"))
                            else
                                #table(
                                    {"order_code", "status", "payment_method", "created_at", "subtotal", "delivery_fee", "grand_total"},
                                    {}
                                )
                     else
                        #table(
                            {"order_code", "status", "payment_method", "created_at", "subtotal", "delivery_fee", "grand_total"},
                            {}
                        )
        in
            Result,
    TableData = FetchApi(),
    #"Typed Output" = Table.TransformColumnTypes(TableData,{
        {"order_code", type text},
        {"status", type text},
        {"payment_method", type text},
        {"created_at", type datetime},
        {"subtotal", type number},
        {"delivery_fee", type number},
        {"grand_total", type number}
    })
in
    #"Typed Output"

// ==============================================================================
// QUERY 11: Fact_Online_Order_Items (Item-Level Grain)
// ==============================================================================
let
    FetchApiItems = () =>
        let
            AuthHeader = if ApiBearerToken <> null and Text.Length(Text.Trim(ApiBearerToken)) > 0 
                         then [#"Authorization" = "Bearer " & ApiBearerToken, #"Accept" = "application/json", #"User-Agent" = "PowerBI/1.0"] 
                         else [#"Accept" = "application/json", #"User-Agent" = "PowerBI/1.0"],
            Response = try Web.Contents(ApiBaseUrl, [Headers=AuthHeader, ManualStatusHandling={401, 403, 404, 500}]) otherwise null,
            Result = if Response <> null then
                        let
                            Json = try Json.Document(Response) otherwise null
                        in
                            if Json <> null and Record.HasFields(Json, "order_items") and Value.Is(Record.Field(Json, "order_items"), type list) then
                                Table.FromRecords(Record.Field(Json, "order_items"))
                            else
                                #table(
                                    {"order_code", "product_name", "pack_weight", "quantity", "unit_price", "line_total"},
                                    {}
                                )
                     else
                        #table(
                            {"order_code", "product_name", "pack_weight", "quantity", "unit_price", "line_total"},
                            {}
                        )
        in
            Result,
    TableData = FetchApiItems(),
    #"Typed Output" = Table.TransformColumnTypes(TableData,{
        {"order_code", type text},
        {"product_name", type text},
        {"pack_weight", type text},
        {"quantity", type number},
        {"unit_price", type number},
        {"line_total", type number}
    })
in
    #"Typed Output"
