let
    Lines = Table.SelectRows(Stg_Sales, each [Product] <> null),
    Num = (v) => try Number.From(v) otherwise null,
    N = Table.TransformColumns(
        Lines,
        {{"Qty", Num, type nullable number}, {"Taxable Amt", Num, type nullable number},
         {"IGST", Num, type nullable number}, {"CGST", Num, type nullable number},
         {"SGST", Num, type nullable number}, {"GSt%", Num, type nullable number}}),
    Shaped = Table.FromRecords(
        Table.TransformRows(N, (r) => [
            Invoice_Key = r[Invoice_Key],
            Product_Raw = Text.From(r[Product]),
            Product_Key = fnProductKey(Text.From(r[Product])),
            UOM = if r[UOM] = null then null else Text.From(r[UOM]),
            Qty = r[Qty],
            GST_Pct = r[#"GSt%"],
            Taxable_Amount = r[#"Taxable Amt"],
            Tax_Amount = (r[IGST] ?? 0) + (r[CGST] ?? 0) + (r[SGST] ?? 0),
            Gross_Amount = (r[#"Taxable Amt"] ?? 0) + (r[IGST] ?? 0) + (r[CGST] ?? 0) + (r[SGST] ?? 0),
            Weight_Grams = if Text.Lower(Text.From(r[UOM] ?? "")) = "kg" then (r[Qty] ?? 0) * 1000 else 0,
            Unit_Price = if (r[Qty] ?? 0) > 0 then (r[#"Taxable Amt"] ?? 0) / r[Qty] else null,
            Source_File = r[Source_File]
        ]),
        type table [Invoice_Key = text, Product_Raw = text, Product_Key = nullable text, UOM = nullable text,
                    Qty = nullable number, GST_Pct = nullable number, Taxable_Amount = nullable number,
                    Tax_Amount = number, Gross_Amount = number, Weight_Grams = number,
                    Unit_Price = nullable number, Source_File = text])
in
    Shaped
