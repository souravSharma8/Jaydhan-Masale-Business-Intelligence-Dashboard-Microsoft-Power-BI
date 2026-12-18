// All pages of the API response, followed via next_after_id. Empty list when UseApi = false.
let
    Pages =
        if not UseApi then {}
        else List.Generate(
            () => [n = 1, page = fnApiPage(0)],
            each [page] <> null and [n] <= ApiMaxPages,
            each [n = [n] + 1,
                  page = let nx = Record.FieldOrDefault([page], "next_after_id", null)
                         in if nx = null then null else fnApiPage(nx)],
            each [page])
in
    Pages
