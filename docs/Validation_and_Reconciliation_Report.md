# SpiceCraft Retail (Sample) — Validation & Reconciliation Report

**Audit Scope:** Synthetic Legacy ERP Excel Exports (`sample-data/excel-drop/`) & Storefront API Schema  
**Validation Script:** `scripts/python/generate_clean_model.py`

---

## 1. Sample Dataset Reconciliation Summary

| Source Report | Raw Sample Total | Clean Model Total | Variance | Reconciliation Status |
| :--- | :--- | :--- | :--- | :--- |
| **Sales Register (Invoices)** | ₹17,570.00 (8 invoices) | ₹17,570.00 | ₹0.00 | **100.0% Exact Match** |
| **Sales Register (Taxable)** | ₹16,620.00 (12 items) | ₹16,620.00 | ₹0.00 | **100.0% Exact Match** |
| **Purchase Register (Invoices)** | ₹18,196.50 (6 bills) | ₹18,196.50 | ₹0.00 | **100.0% Exact Match** |
| **Purchase Register (Taxable)** | ₹17,330.00 (6 items) | ₹17,330.00 | ₹0.00 | **100.0% Exact Match** |
| **Supplier Trade Report** | ₹21,871.50 (5 sections) | ₹18,196.50 (Reconciled) | -₹3,675.00 | **Duplicate GSTIN section isolated** |
| **Product Hierarchy Map** | 10 Sample Products | 10 Mapped Products | 0 unmapped | **100.0% Coverage** |
| **Inventory Stock Report** | 10 Grade-Level Items | 10 Audit Records | 0 missing | **Negative stock flags verified** |

---

## 2. Key Data Engineering Challenges Solved

### A. Duplicate Invoice Numbers Across Dates/Buyers
- In the sample Sales Register (`sample-data/excel-drop/sample_sales_register.xlsx`), invoice number `INV-003` intentionally appears twice on separate dates for different customers (`Sample Customer B` on `2026-05-05` and `Sample Customer C` on `2026-05-19`).
- **Solution:** Rather than dropping rows or merging distinct sales, the ETL builds a deterministic composite key (`Invoice_No | Date | Normalized_Party`) so all transactions are preserved cleanly.

### B. Supplier Trade Report vs. Purchase Register Variance
- In `sample-data/excel-drop/sample_supplier_trade_report.xlsx`, 3 out of 4 fictional suppliers match the Purchase Register to the exact penny (`APEX SPICE MILLS (SAMPLE)`, `GOLDEN HARVEST TRADERS (SAMPLE)`, `METRO BULK SPICES (SAMPLE)`).
- The 4th vendor (`DUPLICATE VENDOR DEMO CORP`) appears twice under two GSTIN suffixes (`27DEMO0004D1Z8` and `27DEMO0004D1Z9`), doubling its trade total from `₹3,675.00` to `₹7,350.00` (`-₹3,675.00` variance).
- **Solution:** `Reconciliation_Supplier_Report.csv` and the Power Query `Supplier_Trade` staging pipeline surface this variance transparently while keeping `Fact_Purchases` as the authoritative source of truth.

### C. Negative Physical Stock Balances & Unverified Valuation
- In `sample-data/excel-drop/sample_stock_report.xlsx`, 3 out of 10 sample SKUs carry negative balances (`-39.7 kg` total deficit), caused by retail counter sales occurring before inward blending/milling batches are posted in the ERP.
- **Solution:** Rather than reporting misleading negative balance-sheet inventory valuations, the model tags inventory with explicit `Stock_Status_Flag` values (`Positive`, `Zero`, `Negative`) and surfaces an operational exception monitor.

### D. Header-vs-Line Discount Apportioning
- Invoice headers store the final net billed amount (`₹17,570.00` in sample data), while line items reflect list prices plus GST (`₹17,451.00` gross before packaging/delivery surcharges).
- **Solution:** Header net amounts live exclusively on `Fact_Orders` / `Fact_Sales_Invoices`, and `Implied Discount` measures reconcile list price vs. billed amount without fan-trap inflation.

