(v as any) as nullable date =>
let
    result =
        if v = null then null
        else if v is date then v
        else if v is datetime then Date.From(v)
        else if v is datetimezone then Date.From(v)
        else if v is text then
            (try Date.FromText(Text.Trim(v), [Format = "dd-MMM-yyyy", Culture = "en-US"])
             otherwise try Date.FromText(Text.Trim(v), [Culture = "en-GB"])
             otherwise null)
        else null
in
    result
