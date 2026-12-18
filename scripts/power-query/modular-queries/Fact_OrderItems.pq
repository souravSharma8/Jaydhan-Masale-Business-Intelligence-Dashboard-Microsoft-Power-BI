// Unified product lines: Excel (Legacy ERP) + live API order_items.
let
    Combined = Table.Combine({Items_Offline, Items_Api}),
    Typed = Table.TransformColumnTypes(
        Combined,
        {{"Order_Key", type text}, {"Line_No", Int64.Type}, {"Product_Key", type text}, {"Product_Raw", type text},
         {"Weight_Tier", type text}, {"UOM", type text}, {"Quantity", type number}, {"Weight_Grams", type number},
         {"Unit_Price", type number}, {"GST_Pct", type number}, {"Taxable_Amount", type number},
         {"Tax_Amount", type number}, {"Gross_Amount", type number}, {"Net_Amount", type number}})
in
    Typed
