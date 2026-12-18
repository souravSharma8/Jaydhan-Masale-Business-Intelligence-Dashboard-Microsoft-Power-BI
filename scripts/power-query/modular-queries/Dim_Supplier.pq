let
    Keys = Table.Distinct(
        Table.Combine({
            Table.SelectColumns(Fact_Purchases, {"Supplier_Key"}),
            Table.SelectColumns(Supplier_Trade, {"Supplier_Key"})})),
    FromPurchases = Table.Distinct(
        Table.SelectRows(Table.SelectColumns(Fact_Purchases, {"Supplier_Key", "Supplier_GSTIN"}), each [Supplier_GSTIN] <> ""),
        {"Supplier_Key"}),
    J1 = Table.NestedJoin(Keys, {"Supplier_Key"}, FromPurchases, {"Supplier_Key"}, "P", JoinKind.LeftOuter),
    E1 = Table.ExpandTableColumn(J1, "P", {"Supplier_GSTIN"}),
    J2 = Table.NestedJoin(E1, {"Supplier_Key"}, Supplier_Trade, {"Supplier_Key"}, "S", JoinKind.LeftOuter),
    E2 = Table.ExpandTableColumn(J2, "S", {"GSTIN", "Address", "State", "Reported_Trade_Amount"}),
    Shaped = Table.FromRecords(
        Table.TransformRows(E2, (r) => [
            Supplier_Key = r[Supplier_Key],
            Supplier_Name = Text.Proper(r[Supplier_Key]),
            GSTIN = if (r[Supplier_GSTIN] ?? "") <> "" then r[Supplier_GSTIN] else r[GSTIN],
            Address = r[Address],
            State = r[State],
            Reported_Trade_Amount = r[Reported_Trade_Amount] ?? 0
        ]),
        type table [Supplier_Key = text, Supplier_Name = text, GSTIN = nullable text, Address = nullable text,
                    State = nullable text, Reported_Trade_Amount = number])
in
    Shaped
