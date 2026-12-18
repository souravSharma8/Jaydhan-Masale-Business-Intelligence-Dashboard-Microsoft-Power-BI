// One row per product line of an Legacy ERP sales invoice, in the unified Fact_OrderItems shape.
// Net_Amount = line list-price share of the invoice's BILLED amount, so lines add up to the header.
let
    Ord = Table.RenameColumns(
        Table.SelectColumns(Orders_Offline, {"Order_Key", "Net_Amount", "Line_Gross_Amount"}),
        {{"Net_Amount", "Ord_Net"}, {"Line_Gross_Amount", "Ord_Gross"}}),
    WithKey = Table.AddColumn(Stg_SalesLines, "Order_Key", each "ERP|" & [Invoice_Key], type text),
    Joined = Table.NestedJoin(WithKey, {"Order_Key"}, Ord, {"Order_Key"}, "O", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Joined, "O", {"Ord_Net", "Ord_Gross"}),
    Indexed = Table.AddIndexColumn(Expanded, "Line_No", 1, 1, Int64.Type),
    Shaped = Table.FromRecords(
        Table.TransformRows(Indexed, (r) => [
            Order_Key = r[Order_Key],
            Line_No = r[Line_No],
            Product_Key = r[Product_Key],
            Product_Raw = r[Product_Raw],
            Weight_Tier = "Loose (per kg)",
            UOM = r[UOM],
            Quantity = r[Qty],
            Weight_Grams = r[Weight_Grams],
            Unit_Price = r[Unit_Price],
            GST_Pct = r[GST_Pct],
            Taxable_Amount = r[Taxable_Amount],
            Tax_Amount = r[Tax_Amount],
            Gross_Amount = r[Gross_Amount],
            Net_Amount = if (r[Ord_Gross] ?? 0) = 0 then 0 else r[Gross_Amount] * (r[Ord_Net] ?? 0) / r[Ord_Gross]
        ]),
        type table [Order_Key = text, Line_No = Int64.Type, Product_Key = nullable text, Product_Raw = text,
                    Weight_Tier = text, UOM = nullable text, Quantity = nullable number, Weight_Grams = number,
                    Unit_Price = nullable number, GST_Pct = nullable number, Taxable_Amount = nullable number,
                    Tax_Amount = number, Gross_Amount = number, Net_Amount = nullable number])
in
    Shaped
