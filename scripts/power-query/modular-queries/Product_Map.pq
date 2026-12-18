// OPTIONAL: drop a file whose name contains "product_map" in SourceFolder.
// Columns: Raw_Name | Clean_Name | Category   (Category optional but column must exist)
// Use it to merge spelling variants and to map Legacy ERP names to the web-store names.
let
    Files = Table.SelectRows(
        Folder.Files(SourceFolder),
        each Text.Contains(Text.Lower([Name]), "product_map")
            and not Text.StartsWith([Name], "~$")
            and List.Contains({".xlsx", ".xls", ".xlsm"}, Text.Lower([Extension]))),
    Empty = #table(type table [Raw_Key = text, Clean_Key = text, Category = text], {}),
    Loaded =
        if Table.RowCount(Files) = 0 then Empty
        else
            let
                Sheet = Excel.Workbook(Files{0}[Content], true, true){0}[Data],
                Sel = Table.SelectColumns(Sheet, {"Raw_Name", "Clean_Name", "Category"}, MissingField.UseNull),
                Rows = Table.FromRecords(
                    Table.TransformRows(Sel, (r) => [
                        Raw_Key = fnCleanProduct(if r[Raw_Name] = null then null else Text.From(r[Raw_Name])),
                        Clean_Key = fnCleanProduct(if r[Clean_Name] = null then null else Text.From(r[Clean_Name])),
                        Category = if r[Category] = null then null else Text.From(r[Category])
                    ]),
                    type table [Raw_Key = text, Clean_Key = text, Category = text]),
                Valid = Table.SelectRows(Rows, each [Raw_Key] <> null and [Clean_Key] <> null)
            in
                Table.Distinct(Valid, {"Raw_Key"})
in
    Loaded
