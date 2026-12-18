# Retail Sales & Procurement Analytics (Power BI + Python)

> **Portfolio Notice:** All business names, customer/supplier identities, tax IDs, API endpoints, and financial figures in this repository have been sanitized and replaced with **synthetic sample data** (`SpiceCraft Retail (Sample)`). Zero confidential or production data is included.

---

## 1. Problem Statement

A growing retail and wholesale spice distribution business tracked daily counter sales, supplier procurement bills, and warehouse stock in disconnected **Legacy ERP** Excel exports, while preparing to launch an **Online Web Storefront** REST API. Management lacked unified visibility into:
- **Omnichannel Revenue:** Combining offline counter invoices and online storefront orders without double-counting header vs. line-item totals.
- **Data Quality & Audit Gaps:** Duplicate invoice numbers across dates/customers, duplicate supplier ledger sections in ERP trade reports, and negative physical stock balances caused by unrecorded production batches.
- **Margin & Tax Clarity:** Tracking GST input/output tax, packaging/market-cess charges, and qualified cash margin without relying on unverified inventory valuations.

---

## 2. Tech Stack & Tools Used

- **BI & Semantic Modeling:** Microsoft Power BI Desktop (`.pbip` Project Format using **TMDL** & **PBIR**)
- **ETL & Data Transformation:** Power Query (**M Language**) with modular query functions and cursor-paginated REST API ingestion
- **Analytics Engine:** **DAX** (58 unified semantic model measures across 9 business folders: Sales, Time Intelligence, Channels, Delivery Thresholds, Pack Sizes, Products/Pareto, Basket Co-occurrence, Purchases, and Stock Quality)
- **Offline Data Validation & Sample Pipeline:** **Python** (`pandas`, `openpyxl`, `urllib`)
- **Theme & UI Design:** Custom JSON report theme (`scripts/theme/SpiceCraft_Theme.json`) on a 1280 x 720 3-page layout

---

## 3. Architecture & Workflow

```
  [Legacy ERP Excel Exports]           [Storefront REST API (Optional)]
   (sample-data/excel-drop/)            (API_BASE_URL + Bearer Token)
              |                                       |
              v                                       v
   Power Query M / Python ETL              fnApiPage (Cursor Pagination)
   - Dynamic header detection ("Inv.No.")  - Safe HTTP status handling
   - Composite key deduplication           - Empty typed fallback when off
   - Product name normalization                       |
              |                                       |
              +-------------------+-------------------+
                                  |
                                  v
                     Kimball Star Schema (.pbip)
              - Dim_Date (Indian FY Apr-Mar), Dim_Product, Dim_Supplier, Dim_Channel
              - Fact_Orders, Fact_OrderItems, Fact_Purchases, Fact_PurchaseLines, Fact_Stock
                                  |
                                  v
                   3-Page Executive Power BI Report
              (Overview | Product Mix | Purchases & Stock)
```

---

## 4. Key Features & Analytical Insights

- **Composite Surrogate Key Deduplication:** Resolves duplicate ERP invoice numbers occurring on different dates/buyers (demonstrated by `INV-003` in `sample-data/`) without dropping valid transactions.
- **Fan-Trap Prevention:** Isolates invoice-level net totals (including invoice-level discounts, packaging, and delivery charges) on header tables (`Fact_Orders`) while keeping line-level quantities and item economics on `Fact_OrderItems`.
- **Automated Supplier Reconciliation:** Cross-audits Purchase Register totals against the Supplier Trade Report to isolate duplicate GSTIN sections automatically (demonstrated with `DUPLICATE VENDOR DEMO CORP` in `sample-data/`).
- **Inventory Data Quality Monitor:** Flags negative stock SKUs resulting from unrecorded production/milling entries instead of displaying misleading negative balance-sheet asset values.
- **Pareto & Market-Basket Analysis:** Classifies products into A/B/C revenue tiers (`Pareto Cumulative %`) and computes cross-product basket confidence (`Orders With Both Products` / `Basket Confidence %`).
- **Secure Zero-Secret API Connector:** Parameterized Power Query REST connector (`UseApi`, `ApiBaseUrl`, `ApiKey`) with cursor pagination (`after_id`) and graceful offline fallback.

---

## 5. Repository Structure

```
Retail-Sales-Analytics-portfolio/
├── .env.example                                  # Environment variable names only (no secrets)
├── .gitignore                                    # Ignores binaries (.pbix), real data, .env, cache
├── README.md
├── docs/
│   ├── API_Authentication_Resolution.md          # Bearer auth & Anonymous credential fix in Power BI
│   ├── Dashboard_Layout_Specification.md         # Wireframes for Overview, Product Mix, Purchases & Stock
│   ├── Data_Dictionary.md                        # Field definitions & null-handling rules
│   ├── Data_Model_and_Relationships.md           # Star schema diagram & cardinality matrix
│   ├── Secure_Website_API_Configuration.md       # Parameterized zero-secret API setup guide
│   └── Validation_and_Reconciliation_Report.md   # Data quality & reconciliation methodology
├── sample-data/
│   ├── README.md                                 # Guide to synthetic sample Excel & CSV files
│   ├── Sample_Data_Model_Master.xlsx             # Consolidated 12-sheet dummy workbook
│   ├── excel-drop/                               # Synthetic Legacy ERP input Excels
│   └── model-csvs/                               # Clean star-schema CSVs generated from excel-drop/
├── screenshots/
│   └── README.md                                 # Instructions for capturing dummy-data screenshots
└── scripts/
    ├── dax/                                      # DAX measure repositories (.dax)
    ├── power-query/                              # Combined & 28 modular Power Query M scripts (.pq)
    ├── powerbi-project/                          # Sanitized .pbip project (Report + SemanticModel TMDL)
    ├── python/                                   # ETL generator & report visual audit scripts
    └── theme/                                    # Custom Power BI theme JSON
```

---

## 6. Dashboard Screenshots

> See [screenshots/README.md](screenshots/README.md) for instructions on generating sanitized screenshots from `sample-data/` in Power BI Desktop (`Overview`, `Product Mix`, and `Purchases & Stock`).

---

## 7. How to Run with Sample Data

### Option A: Open the Power BI Project (`.pbip`)
1. Enable **Power BI Project (.pbip) save option** in Power BI Desktop (**File -> Options -> Preview features**).
2. Open `scripts/powerbi-project/SpiceCraft_Retail_Analytics.pbip`.
3. Click **Transform data -> Edit parameters** and set `SourceFolder` to the full local path of `sample-data/excel-drop/` on your machine (keep `UseApi = false`).
4. Click **Refresh** to load the synthetic sample dataset into all 3 report pages.

### Option B: Run the Python ETL & Validation Pipeline
1. Install Python dependencies: `pip install pandas openpyxl`
2. (Optional) Copy `.env.example` to `.env` if testing a mock API endpoint (`API_BASE_URL`, `API_BEARER_TOKEN`).
3. Run the ETL script:
   ```bash
   python scripts/python/generate_clean_model.py
   ```
   This reads `sample-data/excel-drop/*.xlsx` and regenerates the star-schema CSVs in `sample-data/model-csvs/` plus `sample-data/Sample_Data_Model_Master.xlsx`.
4. Run the PBIP visual audit helpers:
   ```bash
   python scripts/python/audit_page_visuals.py
   python scripts/python/list_all_visuals_pos.py
   ```

---

## 8. What I Learned

- **Real-world ERP data is messy:** Header rows shift, summary appendices appear at the bottom of registers, invoice numbers repeat across dates, and stock ledgers can go negative when manufacturing entries lag behind POS billing. Writing defensive Power Query M parsers (`fnLoadRegister`, `Supplier_Trade`) prevented silent corruption.
- **Grain discipline matters in BI:** Separating header-level net amounts (`Fact_Orders`) from line-item quantities (`Fact_OrderItems`) eliminates fan-trap double counting while still letting analysts inspect implied discounts.
- **Power BI REST authentication nuances:** Passing `Authorization: Bearer <token>` in `Web.Contents` requires setting Power BI Desktop's Data Source Credential to `Anonymous` rather than `Web API`.
- **Source-control-ready BI (`.pbip` + TMDL + PBIR):** Using `.pbip` instead of monolithic `.pbix` binaries enables clean code reviews, visual layout audits in Python, and strict secret hygiene.

