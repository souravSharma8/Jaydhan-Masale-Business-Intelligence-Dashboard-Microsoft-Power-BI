(t as nullable text) as nullable text =>
let
    up = if t = null then null else Text.Upper(Text.Trim(t)),
    squeezed = if up = null then null else Text.Combine(List.Select(Text.Split(up, " "), each _ <> ""), " "),
    result = if squeezed = "" then null else squeezed
in
    result
