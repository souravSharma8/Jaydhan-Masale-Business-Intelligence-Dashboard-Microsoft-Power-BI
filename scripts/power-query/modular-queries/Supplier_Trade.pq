// Legacy ERP "Supplier GSTIN/PAN wise Trade report" (file name contains SupplierFilePattern).
// Staging only: feeds Dim_Supplier.Reported_Trade_Amount for reconciliation with purchases.
let
    Files = Table.SelectRows(
        Folder.Files(SourceFolder),
        each Text.Contains(Text.Lower([Name]), Text.Lower(SupplierFilePattern))
            and not Text.StartsWith([Name], "~$")
            and List.Contains({".xlsx", ".xls", ".xlsm"}, Text.Lower([Extension]))),
    EmptyType = type table [Supplier_Key = text, GSTIN = nullable text, Address = nullable text,
                            State = nullable text, Reported_Trade_Amount = number],
    LoadOne = (f as record) as table =>
        let
            Sheet = Excel.Workbook(f[Content], false, true){0}[Data],
            Idx = Table.AddIndexColumn(Sheet, "#i", 0, 1, Int64.Type),
            HdrRows = Table.SelectRows(Idx, each List.Contains(Record.FieldValues(_), "Party Name")),
            HdrI = if Table.RowCount(HdrRows) = 0 then null else HdrRows{0}[#"#i"],
            Body = Table.PromoteHeaders(
                Table.Skip(Table.RemoveColumns(Idx, {"#i"}), HdrI), [PromoteAllScalars = true]),
            WithG = Table.AddColumn(
                Body, "GSTIN_Hdr",
                each List.First(List.Select(Record.FieldValues(_), each _ is text and Text.StartsWith(_, "GSTIN:")), null)),
            Filled = Table.FillDown(WithG, {"GSTIN_Hdr"}),
            Parties = Table.SelectRows(
                Filled,
                each [Party Name] <> null and not Text.StartsWith(Text.From([Party Name]), "Page ")
                     and not Text.StartsWith(Text.From([Party Name]), "GSTIN:")),
            Shaped = Table.FromRecords(
                Table.TransformRows(Parties, (r) => [
                    Supplier_Key = fnNormName(Text.From(r[Party Name])),
                    GSTIN = if r[GSTIN_Hdr] = null then null else Text.Trim(Text.AfterDelimiter(r[GSTIN_Hdr], "GSTIN:")),
                    Address = if r[Address] = null then null else Text.Trim(Text.From(r[Address])),
                    State = if r[State] = null then null else Text.Trim(Text.From(r[State])),
                    Reported_Trade_Amount = try Number.FromText(Text.Replace(Text.From(r[Trade Amount]), ",", ""), "en-US") otherwise null
                ]),
                type table [Supplier_Key = text, GSTIN = nullable text, Address = nullable text,
                            State = nullable text, Reported_Trade_Amount = nullable number])
        in
            Table.SelectRows(Shaped, each [Reported_Trade_Amount] <> null),
    Loaded = List.Transform(Table.ToRecords(Files), LoadOne),
    Combined = if List.Count(Loaded) = 0 then #table(EmptyType, {}) else Table.Combine(Loaded),
    // the report lists a party once per GSTIN group; remove exact repeats before summing
    Distinct = Table.Distinct(Combined, {"Supplier_Key", "Address", "Reported_Trade_Amount"}),
    PerSupplier = Table.Group(
        Distinct, {"Supplier_Key"},
        {{"GSTIN", each List.First(List.RemoveNulls([GSTIN]), null), type nullable text},
         {"Address", each List.First(List.RemoveNulls([Address]), null), type nullable text},
         {"State", each List.First(List.RemoveNulls([State]), null), type nullable text},
         {"Reported_Trade_Amount", each List.Sum([Reported_Trade_Amount]), type number}})
in
    PerSupplier
