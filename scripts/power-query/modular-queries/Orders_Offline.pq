// One row per Legacy ERP sales invoice, in the unified Fact_Orders shape.
// NOTE: Net_Amount is the BILLED amount from the invoice header. Product lines are at list price
// (before the counter discount), so Line_Gross_Amount >= Net_Amount.
let
    Num = (v) => try Number.From(v) otherwise null,
    Mask = (n as text) as text =>
        "Customer-" & Text.PadStart(
            Text.From(List.Accumulate(Text.ToList(Text.Upper(n)), 7,
                (s, c) => Number.Mod(s * 31 + Character.ToNumber(c), 100003))),
            5, "0"),
    Hdr = Table.SelectRows(Stg_Sales, each [#"Inv.No."] <> null),
    Agg = Table.Group(
        Stg_SalesLines, {"Invoice_Key"},
        {{"Line_Gross_Amount", each List.Sum([Gross_Amount]), type nullable number},
         {"Weight_Grams", each List.Sum([Weight_Grams]), type nullable number}}),
    Joined = Table.NestedJoin(Hdr, {"Invoice_Key"}, Agg, {"Invoice_Key"}, "Agg", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Joined, "Agg", {"Line_Gross_Amount", "Weight_Grams"}),
    Shaped = Table.FromRecords(
        Table.TransformRows(Expanded, (r) =>
            let
                gstin = Text.Trim(Text.From(r[GSTIN] ?? "")),
                isB2B = gstin <> "",
                party = Text.Trim(Text.From(r[#"Party Name"] ?? "Unknown"))
            in [
                Order_Key = "ERP|" & r[Invoice_Key],
                Order_Code = Text.From(r[#"Inv.No."]),
                Order_Date = r[Hdr_Date],
                Channel = "Offline Retail Storefront",
                Customer_Label = if MaskCustomerNames and not isB2B then Mask(party) else party,
                Buyer_Type = if isB2B then "B2B (GST registered)" else "Retail / Walk-in",
                Status = "Billed",
                Payment_Method = "Counter (Legacy ERP)",
                Total_Weight_Grams = r[Weight_Grams] ?? 0,
                Taxable_Amount = Num(r[#"Tot. Taxable Amt."]),
                Tax_Amount = (Num(r[#"Tot. IGST"]) ?? 0) + (Num(r[#"Tot. CGST"]) ?? 0) + (Num(r[#"Tot. SGST"]) ?? 0),
                Delivery_Fee = Num(r[#"Del.Chg."]) ?? 0,
                Net_Amount = Num(r[#"Net Amount"]),
                Line_Gross_Amount = r[Line_Gross_Amount] ?? 0,
                Source_File = r[Source_File]
            ]),
        type table [Order_Key = text, Order_Code = text, Order_Date = nullable date, Channel = text,
                    Customer_Label = text, Buyer_Type = text, Status = text, Payment_Method = text,
                    Total_Weight_Grams = number, Taxable_Amount = nullable number, Tax_Amount = number,
                    Delivery_Fee = number, Net_Amount = nullable number, Line_Gross_Amount = number,
                    Source_File = text])
in
    Shaped
