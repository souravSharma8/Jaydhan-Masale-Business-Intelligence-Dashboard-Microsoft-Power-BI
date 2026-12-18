// Orders from the live web store, in the unified Fact_Orders shape (empty while UseApi = false).
let
    Cols = {"id", "order_code", "created_at", "status", "payment_method", "total_weight_grams",
            "subtotal", "delivery_fee", "grand_total"},
    OutType = type table [Order_Key = text, Order_Code = text, Order_Date = nullable date, Channel = text,
                          Customer_Label = text, Buyer_Type = text, Status = text, Payment_Method = text,
                          Total_Weight_Grams = number, Taxable_Amount = nullable number, Tax_Amount = number,
                          Delivery_Fee = number, Net_Amount = nullable number, Line_Gross_Amount = number,
                          Source_File = text],
    Records = List.Combine(List.Transform(Api_Pages, each Record.FieldOrDefault(_, "records", {}))),
    Result =
        if List.Count(Records) = 0 then #table(OutType, {})
        else Table.FromRecords(
            List.Transform(Records, (rec) =>
                let
                    r = Record.SelectFields(rec, Cols, MissingField.UseNull),
                    istDate = Date.From(DateTimeZone.RemoveZone(DateTimeZone.SwitchZone(DateTimeZone.FromText(r[created_at]), 5, 30)))
                in [
                    Order_Key = "WEB|" & Text.From(r[order_code]),
                    Order_Code = Text.From(r[order_code]),
                    Order_Date = istDate,
                    Channel = "Online Web Storefront",
                    Customer_Label = "Web customer",
                    Buyer_Type = "Retail / Web",
                    Status = Text.From(r[status] ?? "Unknown"),
                    Payment_Method = Text.From(r[payment_method] ?? "Unknown"),
                    Total_Weight_Grams = Number.From(r[total_weight_grams] ?? 0),
                    Taxable_Amount = Number.From(r[subtotal]),
                    Tax_Amount = 0,
                    Delivery_Fee = Number.From(r[delivery_fee] ?? 0),
                    Net_Amount = Number.From(r[grand_total]),
                    Line_Gross_Amount = Number.From(r[subtotal] ?? 0),
                    Source_File = "API /api/orders"
                ]),
            OutType)
in
    Result
