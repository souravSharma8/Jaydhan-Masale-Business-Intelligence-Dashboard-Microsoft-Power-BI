// NOTE: in the Legacy ERP purchase register "Qty" is often 1 per lot even for large amounts, so use
// amounts (not Qty) for purchase analysis. Quantity is kept as-exported.
let
    Num = (v) => try Number.From(v) otherwise null,
    Lines = Table.SelectRows(Stg_Purchase, each [Product] <> null),
    Indexed = Table.AddIndexColumn(Lines, "Line_No", 1, 1, Int64.Type),
    Shaped = Table.FromRecords(
        Table.TransformRows(Indexed, (r) => [
            Purchase_Key = "PUR|" & r[Invoice_Key],
            Line_No = r[Line_No],
            Product_Key = fnProductKey(Text.From(r[Product])),
            Product_Raw = Text.From(r[Product]),
            UOM = if r[UOM] = null then null else Text.From(r[UOM]),
            Quantity = Num(r[Qty]),
            GST_Pct = Num(r[#"GSt%"]),
            Taxable_Amount = Num(r[#"Taxable Amt"]),
            Tax_Amount = (Num(r[IGST]) ?? 0) + (Num(r[CGST]) ?? 0) + (Num(r[SGST]) ?? 0),
            Line_Amount = (Num(r[#"Taxable Amt"]) ?? 0) + (Num(r[IGST]) ?? 0) + (Num(r[CGST]) ?? 0) + (Num(r[SGST]) ?? 0),
            Source_File = r[Source_File]
        ]),
        type table [Purchase_Key = text, Line_No = Int64.Type, Product_Key = nullable text, Product_Raw = text,
                    UOM = nullable text, Quantity = nullable number, GST_Pct = nullable number,
                    Taxable_Amount = nullable number, Tax_Amount = number, Line_Amount = number,
                    Source_File = text])
in
    Shaped
