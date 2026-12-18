// Unified orders: Excel (Legacy ERP counter invoices) + live API (web store). One row per order/invoice.
let
    Combined = Table.Combine({Orders_Offline, Orders_Api}),
    Bucket = (g as nullable number) as number =>
        if g = null or g <= 0 then 0
        else if g < 500 then 1
        else if g < 1000 then 2
        else if g < 2000 then 3
        else if g < 3000 then 4
        else if g < 5000 then 5
        else 6,
    Labels = {"No kg weight", "< 500 g", "500 g - 1 kg", "1 - 2 kg", "2 - 3 kg", "3 - 5 kg", "5 kg +"},
    WithBucket = Table.AddColumn(Combined, "Weight_Bucket_Sort", each Bucket([Total_Weight_Grams]), Int64.Type),
    WithLabel = Table.AddColumn(WithBucket, "Weight_Bucket", each Labels{[Weight_Bucket_Sort]}, type text),
    Typed = Table.TransformColumnTypes(
        WithLabel,
        {{"Order_Key", type text}, {"Order_Code", type text}, {"Order_Date", type date}, {"Channel", type text},
         {"Customer_Label", type text}, {"Buyer_Type", type text}, {"Status", type text},
         {"Payment_Method", type text}, {"Total_Weight_Grams", type number}, {"Taxable_Amount", type number},
         {"Tax_Amount", type number}, {"Delivery_Fee", type number}, {"Net_Amount", type number},
         {"Line_Gross_Amount", type number}, {"Source_File", type text}})
in
    Typed
