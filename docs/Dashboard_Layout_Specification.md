# SpiceCraft Retail (Sample) — Dashboard Layout Specification

This specification outlines the 1280 x 720 report grid and visual components implemented in `scripts/powerbi-project/SpiceCraft_Retail_Analytics.pbip`, illustrated with the synthetic sample dataset figures.

---

## Page 1: Executive Overview
**Purpose:** High-level pulse on billed revenue, order volume, average order value (AOV), weight sold, B2B share, monthly trends, and channel mix.

```
+--------------------------------------------------------------------------------------------------+
|  SPICECRAFT RETAIL (SAMPLE) | EXECUTIVE OVERVIEW                                                 |
+--------------------------------------------------------------------------------------------------+
|  KPI CARD 1      | KPI CARD 2      | KPI CARD 3       | KPI CARD 4        | KPI CARD 5           |
|  Total Revenue   | Total Orders    | Avg Order Value  | Total Spices Sold | B2B Revenue Share %  |
|  Rs. 17,570      | 8 Orders        | Rs. 2,196        | 37.5 kg           | 72.6% (Sample)       |
+--------------------------------------------------------------------------------------------------+
|  CHART 1: Monthly Revenue Trend (Column)              | CHART 2: Channel Revenue Mix (Bar)       |
|  X-Axis: Dim_Date[Year_Month]                         | Offline Retail Storefront vs Online Web  |
|  Values: _Measures[Total Revenue]                     +------------------------------------------+
|                                                       | KPI: Implied Discount (Gross vs Billed)  |
+-------------------------------------------------------+------------------------------------------+
```

---

## Page 2: Product Mix
**Purpose:** Category sales distribution, top-performing SKUs, and physical volume sold in kilograms.

```
+--------------------------------------------------------------------------------------------------+
|  SPICECRAFT RETAIL (SAMPLE) | PRODUCT MIX                                                        |
+--------------------------------------------------------------------------------------------------+
|  KPI CARD 1: Product Revenue    | KPI CARD 2: Product Quantity (kg) | KPI CARD 3: Products Sold  |
+--------------------------------------------------------------------------------------------------+
|  CHART 1: Top Products by Revenue (Horizontal Bar)    | CHART 2: Revenue by Category (Column)    |
|  Y-Axis: Dim_Products[Product_Name]                   | X-Axis: Dim_Products[Category]           |
|  X-Axis: _Measures[Product Revenue]                   | Y-Axis: _Measures[Product Revenue]       |
+-------------------------------------------------------+------------------------------------------+
```

---

## Page 3: Purchases & Stock
**Purpose:** Supplier concentration tracking, monthly procurement seasonality, and negative-stock anomaly monitoring.

```
+--------------------------------------------------------------------------------------------------+
|  SPICECRAFT RETAIL (SAMPLE) | PURCHASES & STOCK                                                  |
+--------------------------------------------------------------------------------------------------+
|  KPI 1: Total Purchases | KPI 2: Bills | KPI 3: Suppliers | KPI 4: Stock Qty | KPI 5: Neg Items  |
|  Rs. 18,197             | 6 Bills      | 4 Suppliers      | 151.3 kg         | 3 Items (Sample)  |
+--------------------------------------------------------------------------------------------------+
|  CHART 1: Monthly Purchases      | CHART 2: Top Suppliers         | CHART 3: Stock Qty by SKU    |
|  Dim_Date[Year_Month]            | Dim_Supplier[Supplier_Name]    | Highlights negative balances |
+----------------------------------+--------------------------------+------------------------------+
```

