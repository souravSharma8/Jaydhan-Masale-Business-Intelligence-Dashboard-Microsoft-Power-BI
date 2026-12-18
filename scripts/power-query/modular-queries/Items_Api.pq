// Product lines from the API's pre-flattened order_items array (empty while UseApi = false).
let
    Cols = {"order_code", "product_id", "name", "weight_tier", "unit_price", "quantity", "line_total", "weight_grams"},
    OutType = type table [Order_Key = text, Line_No = Int64.Type, Product_Key = nullable text, Product_Raw = text,
                          Weight_Tier = text, UOM = nullable text, Quantity = nullable number, Weight_Grams = number,
                          Unit_Price = nullable number, GST_Pct = nullable number, Taxable_Amount = nullable number,
                          Tax_Amount = number, Gross_Amount = number, Net_Amount = nullable number],
    Items = List.Combine(List.Transform(Api_Pages, each Record.FieldOrDefault(_, "order_items", {}))),
    Result =
        if List.Count(Items) = 0 then #table(OutType, {})
        else
            let
                Rows = List.Transform(Items, (it) =>
                    let r = Record.SelectFields(it, Cols, MissingField.UseNull)
                    in [
                        Order_Key = "WEB|" & Text.From(r[order_code]),
                        Product_Key = fnProductKey(Text.From(r[name])),
                        Product_Raw = Text.From(r[name]),
                        Weight_Tier = Text.From(r[weight_tier] ?? "n/a"),
                        UOM = "pack",
                        Quantity = Number.From(r[quantity]),
                        Weight_Grams = Number.From(r[weight_grams] ?? 0),
                        Unit_Price = Number.From(r[unit_price]),
                        GST_Pct = null,
                        Taxable_Amount = Number.From(r[line_total]),
                        Tax_Amount = 0,
                        Gross_Amount = Number.From(r[line_total] ?? 0),
                        Net_Amount = Number.From(r[line_total])
                    ]),
                T = Table.FromRecords(Rows),
                Indexed = Table.AddIndexColumn(T, "Line_No", 1, 1, Int64.Type)
            in
                Table.TransformColumnTypes(
                    Indexed,
                    {{"Order_Key", type text}, {"Product_Raw", type text}, {"Weight_Tier", type text}, {"UOM", type text},
                     {"Quantity", type number}, {"Weight_Grams", type number}, {"Unit_Price", type number},
                     {"GST_Pct", type number}, {"Taxable_Amount", type number}, {"Tax_Amount", type number},
                     {"Gross_Amount", type number}, {"Net_Amount", type number}})
in
    Result
