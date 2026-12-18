# Secure Website API Configuration Guide

**Endpoint Placeholder:** `https://api.example.com/v1/orders`  
**Authentication Type:** HTTP `Authorization: Bearer <token>`  
**Security Policy:** Zero-Secret Repository Governance

---

## 1. Security Context & Policy

1. No API tokens, passwords, or production URLs are committed to source control or stored in `.pbip` / `.tmdl` / `.pq` files.
2. Power BI uses parameterized Power Query expressions (`UseApi`, `ApiBaseUrl`, `ApiKey`, `ApiLimit`, `ApiMaxPages`, `ApiSince`).
3. When `UseApi = false` (default for offline/portfolio demos), `Orders_Api` and `Items_Api` return empty typed tables so report refreshes succeed without network access.
4. For Python validation (`scripts/python/generate_clean_model.py`), configuration is read exclusively from environment variables (`API_BASE_URL` and `API_BEARER_TOKEN` — see `.env.example`).

---

## 2. Configuring Parameters in Power BI Desktop

1. Open `scripts/powerbi-project/SpiceCraft_Retail_Analytics.pbip` in **Power BI Desktop**.
2. On the **Home** ribbon, click **Transform Data -> Edit Parameters**.
3. Set:
   - `SourceFolder`: local path to `sample-data/excel-drop`
   - `UseApi`: `TRUE` (only when connecting a live API) or `FALSE` (for local sample data)
   - `ApiBaseUrl`: your target orders API URL (placeholder: `https://api.example.com/v1/orders`)
   - `ApiKey`: paste your read-only Bearer token in memory only (never save secrets into Git-tracked files)
4. Click **OK** -> **Apply Changes**.

---

## 3. Expected Online Orders JSON Schema

| Field Name | Type | Description |
| :--- | :--- | :--- |
| `order_code` | Text | Unique customer order identifier (e.g., `ORD-1001`) |
| `status` | Text | Fulfillment state (`Delivered`, `Pending`, `Cancelled`) |
| `payment_method` | Text | Payment gateway (`UPI`, `NetBanking`, `COD`, `Card`) |
| `created_at` | DateTime | ISO-8601 order timestamp (converted to IST in Power Query) |
| `subtotal` | Decimal | Order product subtotal |
| `delivery_fee` | Decimal | Delivery charge |
| `grand_total` | Decimal | Final transaction amount |
| `order_items` | List | Nested array of ordered items, quantities, and weights |

