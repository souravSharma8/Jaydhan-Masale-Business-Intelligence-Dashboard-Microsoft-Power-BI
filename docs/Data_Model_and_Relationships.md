# SpiceCraft Retail (Sample) — Star Schema & Data Model Architecture

## 1. Overview
This Business Intelligence data model is engineered as a Kimball-style Star Schema that avoids bidirectional filter ambiguity, many-to-many join pitfalls, and header-vs-line double counting.

```
                      +-------------------+
                      |     Dim_Date      |
                      +-------------------+
                       | (1)           | (1)
                       |               |
                   (N) v           (N) v
    +-----------------------+     +-------------------+
    |  Fact_Sales_Invoices  |     |  Fact_Purchases   |
    +-----------------------+     +-------------------+
            | (1)                         | (1)
            |                             |
        (N) v                         (N) v
    +-----------------------+     +----------------------+
    |   Fact_Sales_Items    |     |  Fact_Purchase_Items |
    +-----------------------+     +----------------------+
         | (N)            | (N)       | (N)          | (N)
         v                v           v              v
+-------------------+  +--------------------------------+
|    Dim_Product    |  |          Dim_Supplier          |
+-------------------+  +--------------------------------+
```

*(In the unified `.pbip` Semantic Model, `Orders_Offline` and `Orders_Api` combine into `Fact_Orders` and `Fact_OrderItems`, alongside `Dim_Channel`, `Dim_Products`, `Basket_Product`, `Dim_Date`, `Dim_Supplier`, `Fact_Purchases`, `Fact_PurchaseLines`, and `Fact_Stock`.)*

---

## 2. Table Definitions (Sample Dataset Baseline)

### Dimensions
1. **`Dim_Date`**
   - **Primary Key:** `Date` (`YYYY-MM-DD`, Date)
   - **Coverage:** `2026-04-01` to `2026-10-31` (214 continuous calendar days)
   - **Attributes:** `Year`, `Month_Number`, `Month_Name`, `Month_Short`, `Year_Month`, `Day_Of_Month`, `Day_Of_Week`, `Day_Of_Week_Number`, `Quarter`, `Fiscal_Year` (`FY 2026-27`), `Fiscal_Month_Number` (`April = 1`).

2. **`Dim_Product`**
   - **Primary Key:** `Raw_Product_Name`
   - **Attributes:** `Raw_Product_Name`, `Clean_Product_Name`, `Category` (6 standardized spice categories).
   - **Sample Coverage:** 10 synthetic products mapped 100% across sales, purchases, and stock.

3. **`Dim_Supplier`**
   - **Primary Key:** `Supplier_Key` (Composite key: `Supplier_Name | GSTIN`)
   - **Attributes:** `Supplier_Key`, `Supplier_Name`, `GSTIN`, `State_No`, `State_Name`, `Address`.
   - **Design Rationale:** Distinct GSTIN/branch entities are preserved separately rather than merged heuristically by name.

---

### Fact Tables (Sample Totals)
1. **`Fact_Sales_Invoices` (Header Grain)**
   - **Primary Key:** `Sales_Invoice_Key` (`Invoice_No_Date_Customer_Seq`)
   - **Sample Row Count:** 8 invoices (`₹17,570.00` net billed)
   - **Relationship:** `Fact_Sales_Invoices[Date]` (N) -> (1) `Dim_Date[Date]` (Single Direction)

2. **`Fact_Sales_Items` (Line Item Grain)**
   - **Sample Row Count:** 12 line items (`₹16,620.00` taxable, `₹17,451.00` gross)
   - **Relationships:**
     - `Fact_Sales_Items[Sales_Invoice_Key]` (N) -> (1) `Fact_Sales_Invoices[Sales_Invoice_Key]`
     - `Fact_Sales_Items[Raw_Product_Name]` (N) -> (1) `Dim_Product[Raw_Product_Name]`

3. **`Fact_Purchases` (Header Grain)**
   - **Primary Key:** `Purchase_Invoice_Key`
   - **Sample Row Count:** 6 purchase bills (`₹18,196.50` net)
   - **Relationships:**
     - `Fact_Purchases[Date]` (N) -> (1) `Dim_Date[Date]`
     - `Fact_Purchases[Supplier_Key]` (N) -> (1) `Dim_Supplier[Supplier_Key]`

4. **`Fact_Purchase_Items` (Line Item Grain)**
   - **Sample Row Count:** 6 line items (`₹17,330.00` taxable)
   - **Relationships:**
     - `Fact_Purchase_Items[Purchase_Invoice_Key]` (N) -> (1) `Fact_Purchases[Purchase_Invoice_Key]`
     - `Fact_Purchase_Items[Raw_Product_Name]` (N) -> (1) `Dim_Product[Raw_Product_Name]`

5. **`Fact_Inventory_Stock` (Stock Audit Grain)**
   - **Sample Row Count:** 10 stock entries (6 positive `+191.0 kg`, 1 zero `0.0 kg`, 3 negative `-39.7 kg`)
   - **Relationship:** `Fact_Inventory_Stock[Raw_Product_Name]` (N) -> (1) `Dim_Product[Raw_Product_Name]`

6. **`Reconciliation_Supplier_Report`**
   - **Sample Row Count:** 4 fictional suppliers comparing Purchase Register net totals against Supplier Trade Report totals.

---

## 3. Relationship Matrix

| From Table | From Column | To Table | To Column | Cardinality | Filter Direction | Active | Rationale |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Fact_Sales_Invoices` | `Date` | `Dim_Date` | `Date` | N:1 | Single | Yes | Standard calendar slicing |
| `Fact_Purchases` | `Date` | `Dim_Date` | `Date` | N:1 | Single | Yes | Standard calendar slicing |
| `Fact_Purchases` | `Supplier_Key` | `Dim_Supplier` | `Supplier_Key` | N:1 | Single | Yes | Slices supplier procurement |
| `Fact_Sales_Items` | `Sales_Invoice_Key` | `Fact_Sales_Invoices` | `Sales_Invoice_Key` | N:1 | Single | Yes | Prevents many-to-many fan traps |
| `Fact_Sales_Items` | `Raw_Product_Name` | `Dim_Product` | `Raw_Product_Name` | N:1 | Single | Yes | Product & category slicing |
| `Fact_Purchase_Items` | `Purchase_Invoice_Key` | `Fact_Purchases` | `Purchase_Invoice_Key` | N:1 | Single | Yes | Header-to-line drill-down |
| `Fact_Purchase_Items` | `Raw_Product_Name` | `Dim_Product` | `Raw_Product_Name` | N:1 | Single | Yes | Cross-product purchase tracking |
| `Fact_Inventory_Stock` | `Raw_Product_Name` | `Dim_Product` | `Raw_Product_Name` | N:1 | Single | Yes | Stock audit by category |

---

## 4. Key Modeling Guarantees
1. **No Header Double Counting:** Invoice net totals live strictly on header tables (`Fact_Sales_Invoices` / `Fact_Orders`); line tables hold line-level quantities and amounts.
2. **Deterministic Keys for Duplicate Invoice Numbers:** Duplicate invoice numbers across different dates or parties (e.g., `INV-003` in `sample-data/`) are disambiguated with a composite surrogate key (`Invoice_No_Date_Customer_Seq`).
3. **Strict Single-Direction Star Schema:** Predictable filter propagation and clean VertiPaq performance.

