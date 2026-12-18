// Reads every Legacy ERP "Sale Register" / "Purchase Register" export found in SourceFolder
// whose file name contains NamePattern, and returns ONE flat table.
//  * finds the header row by the text "Inv.No." (title rows can change)
//  * drops the GST-summary / product-totals appendix Legacy ERP adds after the last invoice
//  * fills the invoice key down onto every product line
//  * if the same invoice appears in several files (overlapping exports) the NEWEST file wins
(NamePattern as text, RequiredCols as list) as table =>
let
    Files = Table.SelectRows(
        Folder.Files(SourceFolder),
        each Text.Contains(Text.Lower([Name]), Text.Lower(NamePattern))
            and not Text.StartsWith([Name], "~$")
            and List.Contains({".xlsx", ".xls", ".xlsm"}, Text.Lower([Extension]))),

    ExtraCols = {"Row_Idx", "Hdr_Date", "Invoice_Key", "Source_File", "Source_Rank"},

    LoadOne = (f as record) as table =>
        let
            Sheet = Excel.Workbook(f[Content], false, true){0}[Data],
            HdrIdx = List.PositionOf(Table.Column(Sheet, "Column1"), "Inv.No."),
            Promoted = Table.PromoteHeaders(Table.Skip(Sheet, HdrIdx), [PromoteAllScalars = true]),
            Ensured = List.Accumulate(
                RequiredCols, Promoted,
                (t, c) => if Table.HasColumns(t, c) then t else Table.AddColumn(t, c, each null)),
            Idx = Table.AddIndexColumn(Ensured, "Row_Idx", 0, 1, Int64.Type),
            Marked = Table.AddColumn(
                Idx, "Hdr_Date",
                each if [#"Inv.No."] <> null then fnToDate([Date]) else null,
                type nullable date),
            // Legacy ERP appends a "GST %" summary + product totals after the last invoice. Those rows have an
            // Inv.No. cell but no parseable date AND no taxable total (a real invoice always has one).
            AppendixRows = Table.SelectRows(
                Marked,
                each [#"Inv.No."] <> null and [Hdr_Date] = null and [#"Tot. Taxable Amt."] = null)[Row_Idx],
            Cutoff = if List.Count(AppendixRows) = 0 then Table.RowCount(Marked) else List.Min(AppendixRows),
            Kept = Table.SelectRows(Marked, each [Row_Idx] < Cutoff),
            Keyed = Table.AddColumn(
                Kept, "Invoice_Key",
                each if [#"Inv.No."] <> null then
                        Text.From([#"Inv.No."]) & "|"
                        & (if [Hdr_Date] = null then "NODATE" else Date.ToText([Hdr_Date], [Format = "yyyy-MM-dd"])) & "|"
                        & (fnNormName(if [Party Name] = null then null else Text.From([Party Name])) ?? "")
                     else null,
                type nullable text),
            Filled = Table.FillDown(Keyed, {"Invoice_Key"}),
            Tagged = Table.AddColumn(
                Table.AddColumn(Filled, "Source_File", each f[Name], type text),
                "Source_Rank",
                each DateTime.ToText(f[Date modified], [Format = "yyyyMMddHHmmss"]) & "|" & f[Name],
                type text)
        in
            Tagged,

    Loaded = List.Transform(Table.ToRecords(Files), LoadOne),
    Combined =
        if List.Count(Loaded) = 0
        then Table.FromRows({}, List.Combine({RequiredCols, ExtraCols}))
        else Table.Combine(Loaded),

    WithKey = Table.SelectRows(Combined, each [Invoice_Key] <> null),
    Latest = Table.Group(WithKey, {"Invoice_Key"}, {{"Max_Rank", each List.Max([Source_Rank]), type nullable text}}),
    Joined = Table.NestedJoin(WithKey, {"Invoice_Key", "Source_Rank"}, Latest, {"Invoice_Key", "Max_Rank"}, "L", JoinKind.Inner),
    Result = Table.RemoveColumns(Joined, {"L"})
in
    Result
