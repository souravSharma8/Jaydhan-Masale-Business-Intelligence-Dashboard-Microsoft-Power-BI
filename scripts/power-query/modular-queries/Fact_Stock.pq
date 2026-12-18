// Legacy ERP "Positive/Negative Stock Report" (file name contains StockFilePattern). Upload one per snapshot date.
let
    Files = Table.SelectRows(
        Folder.Files(SourceFolder),
        each Text.Contains(Text.Lower([Name]), Text.Lower(StockFilePattern))
            and not Text.StartsWith([Name], "~$")
            and List.Contains({".xlsx", ".xls", ".xlsm"}, Text.Lower([Extension]))),
    OutType = type table [Product_Key = nullable text, Grade = nullable text, Qty_Kg = number,
                          Stock_Status = text, As_Of_Date = nullable date, Source_File = text],
    LoadOne = (f as record) as table =>
        let
            Sheet = Excel.Workbook(f[Content], false, true){0}[Data],
            Idx = Table.AddIndexColumn(Sheet, "#i", 0, 1, Int64.Type),
            HdrRows = Table.SelectRows(
                Idx,
                each List.Contains(Record.FieldValues(_), "Product") and List.Contains(Record.FieldValues(_), "Qty")),
            HdrI = if Table.RowCount(HdrRows) = 0 then null else HdrRows{0}[#"#i"],
            TitleCells = List.Combine(Table.ToRows(Table.FirstN(Sheet, 10))),
            TitleText = List.First(List.Select(TitleCells, each _ is text and Text.Contains(_, "As On")), null),
            AsOf = if TitleText = null then null else fnToDate(Text.Trim(Text.AfterDelimiter(TitleText, "As On"))),
            Result =
                if HdrI = null then #table(OutType, {})
                else
                    let
                        Body = Table.PromoteHeaders(
                            Table.Skip(Table.RemoveColumns(Idx, {"#i"}), HdrI), [PromoteAllScalars = true]),
                        Sel = Table.SelectColumns(Body, {"Product", "Grade", "Qty"}),
                        Rows = Table.SelectRows(Sel, each [Product] <> null and [Product] <> "Product"),
                        Shaped = Table.FromRecords(
                            Table.TransformRows(Rows, (r) =>
                                let q = try Number.FromText(Text.Replace(Text.From(r[Qty]), ",", ""), "en-US") otherwise null
                                in [
                                    Product_Key = fnProductKey(Text.From(r[Product])),
                                    Grade = if r[Grade] = null then null else Text.From(r[Grade]),
                                    Qty_Kg = q,
                                    Stock_Status = if q = null then "Unknown" else if q < 0 then "Negative" else if q = 0 then "Zero" else "Positive",
                                    As_Of_Date = AsOf,
                                    Source_File = f[Name]
                                ]),
                            type table [Product_Key = nullable text, Grade = nullable text, Qty_Kg = nullable number,
                                        Stock_Status = text, As_Of_Date = nullable date, Source_File = text])
                    in
                        Table.SelectRows(Shaped, each [Qty_Kg] <> null)
        in
            Result,
    Loaded = List.Transform(Table.ToRecords(Files), LoadOne),
    Combined = if List.Count(Loaded) = 0 then #table(OutType, {}) else Table.Combine(Loaded)
in
    Combined
