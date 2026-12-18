// One call to /api/orders (cursor pagination with after_id, optional since=).
(afterId as number) as record =>
let
    BaseQuery = [limit = Text.From(ApiLimit), after_id = Text.From(afterId)],
    Query = if ApiSince <> null and Text.Length(Text.Trim(ApiSince)) > 0 and Text.Lower(Text.Trim(ApiSince)) <> "none" then Record.AddField(BaseQuery, "since", Text.Trim(ApiSince)) else BaseQuery,
    Raw = Web.Contents(
        ApiBaseUrl,
        [Query = Query,
         Headers = [Authorization = "Bearer " & ApiKey, Accept = "application/json"],
         ManualStatusHandling = {400, 401, 403, 404, 429, 500, 502, 503}]),
    Status = Value.Metadata(Raw)[Response.Status],
    Body = if Status = 200 then Json.Document(Raw)
           else error Error.Record("Storefront API", "API returned HTTP " & Text.From(Status) & " - check ApiKey / ApiBaseUrl", null)
in
    Body
