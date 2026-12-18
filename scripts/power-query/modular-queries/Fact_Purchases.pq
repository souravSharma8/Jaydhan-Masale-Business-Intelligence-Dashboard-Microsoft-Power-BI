let
    Num = (v) => try Number.From(v) otherwise null,
    Hdr = Table.SelectRows(Stg_Purchase, each [#"Inv.No."] <> null),
    Shaped = Table.FromRecords(
        Table.TransformRows(Hdr, (r) => [
            Purchase_Key = "PUR|" & r[Invoice_Key],
            Invoice_No = Text.From(r[#"Inv.No."]),
            Purchase_Date = r[Hdr_Date],
            Supplier_Key = fnNormName(Text.From(r[#"Party Name"] ?? "UNKNOWN")),
            Supplier_GSTIN = Text.Trim(Text.From(r[GSTIN] ?? "")),
            Basic_Amount = Num(r[#"Tot. Basic Amt."]),
            Discount = Num(r[Discount]) ?? 0,
            Packing = Num(r[PACKING]) ?? 0,
            APMC_Fee = Num(r[APMC]) ?? 0,
            Taxable_Amount = Num(r[#"Tot. Taxable Amt."]),
            Tax_Amount = (Num(r[#"Tot. IGST"]) ?? 0) + (Num(r[#"Tot. CGST"]) ?? 0) + (Num(r[#"Tot. SGST"]) ?? 0),
            Other_Adjustment = Num(r[Other]) ?? 0,
            Net_Amount = Num(r[#"Net Amt"]),
            Source_File = r[Source_File]
        ]),
        type table [Purchase_Key = text, Invoice_No = text, Purchase_Date = nullable date, Supplier_Key = text,
                    Supplier_GSTIN = text, Basic_Amount = nullable number, Discount = number, Packing = number,
                    APMC_Fee = number, Taxable_Amount = nullable number, Tax_Amount = number,
                    Other_Adjustment = number, Net_Amount = nullable number, Source_File = text])
in
    Shaped
