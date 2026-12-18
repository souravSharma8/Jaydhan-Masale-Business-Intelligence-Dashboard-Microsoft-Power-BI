// Canonical product key used by EVERY fact table (sales, purchases, stock, API).
(p as nullable text) as nullable text =>
let
    base = fnCleanProduct(p)
in
    if base = null then null else Record.FieldOrDefault(ProductMapRec, base, base)
