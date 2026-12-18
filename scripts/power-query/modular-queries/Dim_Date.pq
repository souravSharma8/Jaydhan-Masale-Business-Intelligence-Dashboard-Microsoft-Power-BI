// Calendar covering every order/purchase date, plus the current year. Indian fiscal year (Apr-Mar).
let
    Dates = List.RemoveNulls(
        List.Combine({
            Table.Column(Orders_Offline, "Order_Date"),
            Table.Column(Orders_Api, "Order_Date"),
            Table.Column(Fact_Purchases, "Purchase_Date")})),
    Today = Date.From(DateTime.LocalNow()),
    MinD = if List.Count(Dates) = 0 then #date(2026, 4, 1) else List.Min(Dates),
    MaxD = if List.Count(Dates) = 0 then Today else List.Max({List.Max(Dates), Today}),
    StartD = Date.StartOfYear(MinD),
    EndD = Date.EndOfYear(MaxD),
    DateList = List.Dates(StartD, Duration.Days(EndD - StartD) + 1, #duration(1, 0, 0, 0)),
    Shaped = Table.FromRecords(
        List.Transform(DateList, (d) =>
            let fy = if Date.Month(d) >= 4 then Date.Year(d) else Date.Year(d) - 1
            in [
                Date = d,
                Year = Date.Year(d),
                Quarter = "Q" & Text.From(Date.QuarterOfYear(d)),
                Month_Number = Date.Month(d),
                Month_Name = Date.ToText(d, [Format = "MMM", Culture = "en-US"]),
                Year_Month = Date.ToText(d, [Format = "yyyy-MM"]),
                Year_Month_Sort = Date.Year(d) * 100 + Date.Month(d),
                Day = Date.Day(d),
                Day_Name = Date.ToText(d, [Format = "ddd", Culture = "en-US"]),
                Day_Of_Week_Number = Date.DayOfWeek(d, Day.Monday) + 1,
                Is_Weekend = Date.DayOfWeek(d, Day.Monday) >= 5,
                Fiscal_Year = "FY " & Text.From(fy) & "-" & Text.End(Text.From(fy + 1), 2),
                Fiscal_Month_Number = Number.Mod(Date.Month(d) - 4, 12) + 1
            ]),
        type table [Date = date, Year = Int64.Type, Quarter = text, Month_Number = Int64.Type, Month_Name = text,
                    Year_Month = text, Year_Month_Sort = Int64.Type, Day = Int64.Type, Day_Name = text,
                    Day_Of_Week_Number = Int64.Type, Is_Weekend = logical, Fiscal_Year = text,
                    Fiscal_Month_Number = Int64.Type])
in
    Shaped
