# Web API Authentication & Power BI Credential Resolution

**Error Diagnosed:**  
`"A web API key can only be specified when a web API key name is provided."`

---

## 1. Root Cause in Power BI Desktop

When connecting `Web.Contents` to a REST API and selecting **"Web API"** in **Data source settings -> Edit Permissions**:
- Power BI expects a custom header/query parameter name (such as `x-api-key`).
- Standard **HTTP Bearer authentication** (`Authorization: Bearer <token>`) does not use a custom key-name field, so selecting "Web API" causes Power BI to reject the credential configuration.

---

## 2. Authentication Verification Matrix

| Scenario | Header / Query Sent | Expected Server Response | Notes |
| :--- | :--- | :--- | :--- |
| **HTTP Authorization Header** | `Authorization: Bearer <token>` | `200 OK` | Supported standard method |
| **Header `x-api-key`** | `x-api-key: <token>` | `401 Unauthorized` | Rejected |
| **URL Query `?api_key=`** | `?api_key=<token>` | `401 Unauthorized` | Rejected |

### Resolution
1. Construct the `Authorization` header explicitly in Power Query M (`fnApiPage.pq`):
   ```powerquery
   AuthHeaders =
       if ApiKey <> null and Text.Length(Text.Trim(ApiKey)) > 0
       then [Authorization = "Bearer " & Text.Trim(ApiKey), Accept = "application/json", #"User-Agent" = "PowerBI-Client/1.0"]
       else [Accept = "application/json", #"User-Agent" = "PowerBI-Client/1.0"]
   ```
2. Set the Power BI Desktop **Data Source Credential Type** for `ApiBaseUrl` to **`Anonymous`** (since authentication is handled dynamically via the `ApiKey` parameter in the request header).
3. Include `ManualStatusHandling = {400, 401, 403, 404, 429, 500, 502, 503}` so HTTP errors surface clear diagnostic messages rather than opaque refresh failures.

