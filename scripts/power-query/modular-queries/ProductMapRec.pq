let
    Keys = List.Buffer(Table.Column(Product_Map, "Raw_Key")),
    Vals = List.Buffer(Table.Column(Product_Map, "Clean_Key"))
in
    Record.FromList(Vals, Keys)
