# SpiceCraft Retail (Sample) — Data Dictionary

This document details every table, attribute, data type, source field, and null/zero handling rule applied in the analytics model, illustrated using synthetic sample values.

---

## 1. `Dim_Date` (Calendar Dimension)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Date` | Date | Generated range (`2026-04-01` to `2026-10-31`) | `2026-04-01`, `2026-10-07` | Primary Key. Continuous date sequence. Non-null. |
| `Year` | Int64 | `Date.Year([Date])` | `2026` | Calendar Year. |
| `Month_Number` | Int64 | `Date.Month([Date])` | `4`, `5`, `6` | Calendar Month (1 to 12). |
| `Month_Name` | Text | `Date.MonthName([Date])` | `April`, `May` | Full month name. |
| `Month_Short` | Text | `Date.ToText([Date], "MMM")` | `Apr`, `May`, `Oct` | 3-letter month abbreviation. |
| `Year_Month` | Text | `Date.ToText([Date], "yyyy-MM")` | `2026-04`, `2026-10` | Sortable year-month string. |
| `Day_Of_Month` | Int64 | `Date.Day([Date])` | `1`, `15`, `31` | Day of month. |
| `Day_Of_Week` | Text | `Date.DayOfWeekName([Date])` | `Monday`, `Sunday` | Day name. |
| `Day_Of_Week_Number` | Int64 | Monday = 1 to Sunday = 7 | `1` to `7` | Sort order for weekday charts. |
| `Quarter` | Text | `Date.QuarterOfYear([Date])` | `Q2`, `Q3`, `Q4` | Calendar Quarter. |
| `Fiscal_Year` | Text | Condition: `Month >= 4` | `FY 2026-27` | Indian Financial Year label (Apr–Mar). |
| `Fiscal_Month_Number` | Int64 | April = 1, March = 12 | `1`, `2`, `7` | Sort order for fiscal calendar charts. |

---

## 2. `Dim_Product` (Product Master Dimension)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Raw_Product_Name` | Text | `sample_product_map.xlsx` (`Raw_Name`) | `TURMERIC POWDER`, `GARAM MASALA BLEND` | Primary Key. Exact SKU string from ERP exports. |
| `Clean_Product_Name` | Text | `sample_product_map.xlsx` (`Clean_Name`) | `Turmeric Powder`, `Garam Masala Blend` | Standardized display label. |
| `Category` | Text | `sample_product_map.xlsx` (`Category`) | `Blended Masala`, `Turmeric` | Product category; defaults to `Other Spices & Provisions` if null. |

---

## 3. `Dim_Supplier` (Supplier Master Dimension)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Supplier_Key` | Text | `Supplier_Name | GSTIN` | `APEX SPICE MILLS (SAMPLE)|27DEMO0001A1Z5` | Primary Key distinguishing distinct GSTIN entities. |
| `Supplier_Name` | Text | `sample_purchase_register.xlsx` col 3 | `APEX SPICE MILLS (SAMPLE)` | Fictional demo supplier name. |
| `GSTIN` | Text | `sample_purchase_register.xlsx` col 6 | `27DEMO0001A1Z5` | 15-character placeholder tax ID (`UNREGISTERED` if blank). |
| `State_No` | Text | `sample_purchase_register.xlsx` col 4 | `27` | State code. |
| `State_Name` | Text | `sample_purchase_register.xlsx` col 5 | `Sample State` | Operating state. |
| `Address` | Text | `sample_supplier_trade_report.xlsx` col 5 | `Plot 10, Sample Agro Hub` | Sample trading address. |

---

## 4. `Fact_Sales_Invoices` (Sales Register Headers)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Sales_Invoice_Key` | Text | `Inv_Date_Customer_Seq` | `INV-001_2026-04-10_Sample Customer A_1` | Primary Key; disambiguates duplicate invoice numbers. |
| `Invoice_No` | Text | `sample_sales_register.xlsx` col 1 | `INV-001`, `INV-003` | Invoice number from Legacy ERP. |
| `Date` | Date | `sample_sales_register.xlsx` col 2 | `2026-04-10` | Invoice date (`YYYY-MM-DD`). |
| `Customer_Name` | Text | `sample_sales_register.xlsx` col 3 | `Sample Customer A`, `Demo Retail Mart LLP` | Buyer label (`Counter Cash Customer` if blank). |
| `State_No` | Text | `sample_sales_register.xlsx` col 4 | `27` | Buyer state code. |
| `State_Name` | Text | `sample_sales_register.xlsx` col 5 | `Sample State` | Buyer state name. |
| `GSTIN` | Text | `sample_sales_register.xlsx` col 6 | `UNREGISTERED`, `27DEMO0099X1Z1` | Buyer tax ID (`UNREGISTERED` for retail cash sales). |
| `Rate_Incl_Tax` | Text | `sample_sales_register.xlsx` col 7 | `Y`, `N` | Indicates whether unit prices included tax. |
| `Tot_Taxable_Amt` | Decimal | `sample_sales_register.xlsx` col 16 | `920.00` | Header taxable total (nulls -> `0.0`). |
| `Tot_CGST` | Decimal | `sample_sales_register.xlsx` col 18 | `23.00` | Header Central GST (nulls -> `0.0`). |
| `Tot_SGST` | Decimal | `sample_sales_register.xlsx` col 19 | `23.00` | Header State GST (nulls -> `0.0`). |
| `Tot_IGST` | Decimal | `sample_sales_register.xlsx` col 17 | `0.0` | Header Integrated GST (nulls -> `0.0`). |
| `Pkg_Chg` | Decimal | `sample_sales_register.xlsx` col 21 | `50.0` | Packaging surcharge. |
| `Del_Chg` | Decimal | `sample_sales_register.xlsx` col 22 | `100.0` | Delivery charge. |
| `Other_Chg` | Decimal | `sample_sales_register.xlsx` col 20 | `0.0` | Miscellaneous adjustments/round-offs. |
| `Net_Amount` | Decimal | `sample_sales_register.xlsx` col 23 | `945.0` | Final billed invoice amount at header level. |

---

## 5. `Fact_Sales_Items` (Sales Register Line Items)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Sales_Invoice_Key` | Text | FK to `Fact_Sales_Invoices` | `INV-001_2026-04-10_Sample Customer A_1` | Links each line item to its invoice header. |
| `Invoice_No` | Text | Inherited from header | `INV-001` | Invoice reference. |
| `Date` | Date | Inherited from header | `2026-04-10` | Transaction date. |
| `Customer_Name` | Text | Inherited from header | `Sample Customer A` | Buyer label. |
| `Raw_Product_Name` | Text | `sample_sales_register.xlsx` col 27 | `TURMERIC POWDER` | FK to `Dim_Product`. |
| `HSN_SAC` | Text | `sample_sales_register.xlsx` col 26 | `09103030` | Harmonized System Code. |
| `Quantity` | Decimal | `sample_sales_register.xlsx` col 28 | `2.0`, `5.0` | Quantity sold. |
| `UOM` | Text | `sample_sales_register.xlsx` col 29 | `kg` | Unit of measure (`kg` default). |
| `GST_Rate_Pct` | Decimal | `sample_sales_register.xlsx` col 30 | `5.0` | Tax percentage. |
| `Taxable_Amount` | Decimal | `sample_sales_register.xlsx` col 31 | `500.0` | Line taxable value. |
| `CGST_Amount` | Decimal | `sample_sales_register.xlsx` col 33 | `12.50` | Item CGST. |
| `SGST_Amount` | Decimal | `sample_sales_register.xlsx` col 34 | `12.50` | Item SGST. |
| `IGST_Amount` | Decimal | `sample_sales_register.xlsx` col 32 | `0.0` | Item IGST. |
| `Total_Tax_Amount` | Decimal | `CGST + SGST + IGST` | `25.00` | Sum of line taxes. |
| `Line_Gross_Amount` | Decimal | `Taxable + Total_Tax` | `525.00` | Line gross total before invoice-level adjustments. |

---

## 6. `Fact_Purchases` & `Fact_Purchase_Items`

- **`Fact_Purchases`**: Header-level procurement records (`Purchase_Invoice_Key`, `Supplier_Key`, `Invoice_No`, `Date`, `Supplier_Name`, `GSTIN`, `Basic_Amount`, `Discount`, `Packing_Chg`, `APMC_Chg`, `Tot_Taxable_Amt`, `Tot_CGST`, `Tot_SGST`, `Tot_IGST`, `Other_Chg`, `Net_Amount`).
- **`Fact_Purchase_Items`**: Line-level procured items linked via `Purchase_Invoice_Key`, `Supplier_Key`, and `Raw_Product_Name`.

---

## 7. `Fact_Inventory_Stock` (Inventory Audit Snapshot)

| Column Name | Data Type | Source / Derivation | Sample Values | Description & Null Handling |
| :--- | :--- | :--- | :--- | :--- |
| `Raw_Product_Name` | Text | `sample_stock_report.xlsx` col 2 | `GARAM MASALA BLEND` | FK to `Dim_Product`. |
| `Grade` | Text | `sample_stock_report.xlsx` col 4 | `NONE`, `A` | Warehouse grade label. |
| `Stock_Qty` | Decimal | `sample_stock_report.xlsx` col 8 | `-18.5`, `42.5` | Physical ledger quantity. |
| `Stock_Status_Flag` | Text | Conditional on `Stock_Qty` | `Negative Stock (Data Issue)`, `Positive Stock`, `Zero Stock` | Flags unrecorded production anomalies. |
| `Report_Date` | Date | Report header cutoff | `2026-10-07` | Stock snapshot date. |

---

## 8. `Reconciliation_Supplier_Report`

Compares `Purchase_Register_Net` against `Supplier_Trade_Report_Amt` per supplier (`Variance`, `Reconciliation_Status`) to surface duplicate-section ERP export issues automatically.

