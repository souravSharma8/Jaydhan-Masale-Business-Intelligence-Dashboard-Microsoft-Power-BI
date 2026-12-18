# Synthetic Sample Data (`sample-data/`)

> **IMPORTANT:** All files in this folder contain **100% synthetic dummy data** created strictly for portfolio demonstration. No real customer, supplier, GSTIN, invoice, or business financial data is included.

## Folder Contents

- **`excel-drop/`** — Mock Legacy ERP Excel exports used by the Power BI `.pbip` project (`scripts/powerbi-project/`) and the Python ETL script (`scripts/python/generate_clean_model.py`):
  - `sample_sales_register.xlsx` (8 sample sales invoices, 12 line items; includes an intentional duplicate `INV-003` across two dates to demonstrate composite-key deduplication)
  - `sample_purchase_register.xlsx` (6 sample purchase bills across 4 fictional vendors)
  - `sample_supplier_trade_report.xlsx` (reproduces a duplicate-GSTIN vendor section on `DUPLICATE VENDOR DEMO CORP` to demonstrate reconciliation auditing)
  - `sample_stock_report.xlsx` (10 sample stock rows including 3 negative stock balances to demonstrate unrecorded-production anomaly flags)
  - `sample_product_map.xlsx` (10 standardized spice SKUs across 6 categories)
  - `sample_product_summary.xlsx` (4 hierarchical product summary blocks)

- **`model-csvs/`** — Clean star-schema CSV outputs generated from `excel-drop/` by `scripts/python/generate_clean_model.py`:
  - `Dim_Date.csv`, `Dim_Product.csv`, `Dim_Supplier.csv`
  - `Fact_Sales_Invoices.csv`, `Fact_Sales_Items.csv`
  - `Fact_Purchases.csv`, `Fact_Purchase_Items.csv`
  - `Fact_Inventory_Stock.csv`, `Fact_Product_Summary.csv`
  - `Reconciliation_Supplier_Report.csv`
  - `Fact_Online_Orders.csv`, `Fact_Online_Order_Items.csv` (schema-only placeholders when `API_BEARER_TOKEN` is unset)

- **`Sample_Data_Model_Master.xlsx`** — Consolidated 12-sheet workbook generated from the dummy tables above for 1-click Power BI import.

