(p as nullable text) as nullable text =>
let
    base = fnNormName(p),
    stripped =
        if base = null then null
        else List.Accumulate({"(PROVISION)", "(QTY IN KG)", "(IN KG)"}, base, (s, x) => Text.Replace(s, x, "")),
    fixedSpelling = if stripped = null then null else Text.Replace(stripped, "PAWDER", "POWDER"),
    result = fnNormName(fixedSpelling)
in
    result
