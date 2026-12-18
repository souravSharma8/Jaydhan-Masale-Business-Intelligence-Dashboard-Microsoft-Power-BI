// Every product seen in sales, purchases, stock or the API (after name cleaning / Product_Map).
// Category: Product_Map file first, otherwise a simple keyword rule you can refine.
let
    Keys = Table.Combine({
        Table.SelectColumns(Items_Offline, {"Product_Key"}),
        Table.SelectColumns(Items_Api, {"Product_Key"}),
        Table.SelectColumns(Fact_PurchaseLines, {"Product_Key"}),
        Table.SelectColumns(Fact_Stock, {"Product_Key"})}),
    Distinct = Table.Distinct(Table.SelectRows(Keys, each [Product_Key] <> null and [Product_Key] <> "")),
    MapCat = Table.Distinct(
        Table.SelectRows(Product_Map, each [Category] <> null),
        {"Clean_Key"}),
    Joined = Table.NestedJoin(Distinct, {"Product_Key"}, MapCat, {"Clean_Key"}, "M", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Joined, "M", {"Category"}, {"Mapped_Category"}),
    Rule = (k as text) as text =>
        if Text.Contains(k, "MIRCHI") or Text.Contains(k, "CHILLI") or Text.Contains(k, "CHILI") then "Chilli"
        else if Text.Contains(k, "HALDI") or Text.Contains(k, "TURMERIC") then "Turmeric"
        else if Text.Contains(k, "MASALA") then "Blended Masala"
        else "Other Spices & Provisions",
    Shaped = Table.FromRecords(
        Table.TransformRows(Expanded, (r) => [
            Product_Key = r[Product_Key],
            Product_Name = Text.Proper(r[Product_Key]),
            Category = r[Mapped_Category] ?? Rule(r[Product_Key])
        ]),
        type table [Product_Key = text, Product_Name = text, Category = text])
in
    Shaped
