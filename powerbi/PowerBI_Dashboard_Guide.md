# Power BI Dashboard Blueprint — F&B Supply Command Center

This guide replicates the exact executive layout in the reference screenshot across **3 structured report pages** using `data/clean_supply_chain_data.csv`.

---

## 1. Visual Theme & Layout Architecture
- **Canvas Size:** 16:9 (`1280 x 720` or `1600 x 900`)
- **Left Navigation Rail (Dark Navy `#182232`, Width `175px`):**
  - Top Brand Header: **F&B SUPPLY COMMAND CENTER**
  - Page Switcher Icons:
    1. **Inventory Overview** (Command Center Executive View)
    2. **Supplier Analysis** (Supplier Orders, OTIF & Lead Time)
    3. **Product Analysis** (Category Stock, Demand Peaks & Quality/Waste)
  - Slicers Panel: `Year`, `Product_Category`, `Region`
- **Top Header Strip:**
  - Title: **Supply Chain Analytics**
  - Subtitle: `Logistics • Inventory • Fulfilment • Waste • Lead Time`
  - Top-Right Priority Pill Slicer: `High` | `Medium` | `Low` (`Priority` column)

---

## 2. Core DAX Measures (`_Measures` Table)

```dax
Total Stock = SUM(clean_supply_chain_data[Stock_Quantity])

Total Orders = COUNTROWS(clean_supply_chain_data)

Completed Orders = 
CALCULATE(
    COUNTROWS(clean_supply_chain_data),
    clean_supply_chain_data[Shipping_Status] <> "In Transit"
)

OTIF % = 
DIVIDE(
    CALCULATE(COUNTROWS(clean_supply_chain_data), clean_supply_chain_data[OTIF_Status] = "OTIF"),
    [Completed Orders],
    0
)

Avg Lead Time = AVERAGE(clean_supply_chain_data[Lead_Time_Days])

Avg Late Days = AVERAGE(clean_supply_chain_data[Late_Days])

Late Order Rate % = 
DIVIDE(
    CALCULATE(COUNTROWS(clean_supply_chain_data), clean_supply_chain_data[Shipping_Status] = "Delayed"),
    [Completed Orders],
    0
)

Return Rate % = 
DIVIDE(
    CALCULATE(COUNTROWS(clean_supply_chain_data), clean_supply_chain_data[Return_Flag] = "Yes"),
    [Total Orders],
    0
)

Quality Issue Rate % = 
DIVIDE(
    CALCULATE(COUNTROWS(clean_supply_chain_data), clean_supply_chain_data[Quality_Issue] = "Yes"),
    [Total Orders],
    0
)

Stock Cover Ratio = 
DIVIDE(
    AVERAGE(clean_supply_chain_data[Stock_Quantity]),
    AVERAGE(clean_supply_chain_data[Reorder_Point]),
    0
)

Waste Cost $ = SUM(clean_supply_chain_data[Waste_Cost_USD])
Expired Units = SUM(clean_supply_chain_data[Expired_Units])
Avg Shelf Life = AVERAGE(clean_supply_chain_data[Shelf_Life_Days])
```

---

## 3. Three-Page Visual Breakdown

### Page 1: Inventory Overview (Main Command Center — Matches Reference Screenshot)
1. **Top KPI Card Row (5 Cards):**
   - `OTIF %` | `Avg Late Days` | `Avg Lead Time` | `Return Rate %` | `Quality Issue Rate %`
2. **Middle-Left Combo Chart — Waste Rate & Seasonal Demand Peaks:**
   - X-Axis: `Order_Date` (Year / Month)
   - Column/Line Y-Axis 1: `SUM(Order_Revenue_USD)` (Teal `#0D9488`)
   - Line Y-Axis 2: `Waste Cost $` / `Order_Revenue_USD` (Blue `#3B82F6`) with `0.6%` target constant line
   - Right KPI Callouts: `Waste Cost ($)`, `Expired Units`, `Avg Shelf Life`
3. **Middle-Right Table — Inventory Health by Warehouse:**
   - Rows: `Warehouse` (`Vilnius DC`, `Tallinn Cross-Dock`, `Riga Central DC`, `Warsaw Hub`, `Berlin Export Hub`)
   - Columns: `Avg Stock`, `Stock Cover Ratio`, `Stock_Health_Status` (`CRIT`, `LOW`, `MON`, `OK` with conditional badge fills)
4. **Bottom-Left Horizontal Bar Chart — Avg Lead Time by Category:**
   - Y-Axis: `Product_Category` (`Frozen`, `Snacks`, `Beverages`, `Dairy`, `Bakery`)
   - X-Axis: `Avg Lead Time` with vertical average reference line
5. **Bottom-Center Area Chart — Late Order Rate % Trend:**
   - X-Axis: `Order_Date` (Month) | Y-Axis: `Late Order Rate %` (Coral `#E11D48`)
6. **Bottom-Right Clustered Bar Chart — Returns & Quality Issues:**
   - Y-Axis: `Product_Category` | X-Axis: `Return Rate %` (Teal) & `Quality Issue Rate %` (Dark Red `#991B1B`) with `3.0%` vertical target line

### Page 2: Supplier Analysis
- **KPI Row:** Total Suppliers (`6`), Total Order Volume, Avg Supplier Lead Time, Supplier On-Time Delivery %
- **Left Visual:** Clustered Bar Chart — `Total Orders` & `Order_Quantity` by `Supplier`
- **Right Visual:** Lollipop / Bar Chart — `Avg Lead Time` vs `Planned_Lead_Time_Days` by `Supplier`
- **Bottom Matrix:** Supplier Scorecard (`Supplier`, `Product_Category`, `Total Orders`, `Avg Lead Time`, `Late Order Rate %`, `Quality Issue Rate %`, `Return Rate %`)

### Page 3: Product Analysis
- **KPI Row:** Total Stock Units, Total SKUs (`75`), Low-Stock SKUs (`< 96 units`), Total Waste Cost ($)
- **Top-Left Visual:** Stacked Column Chart — `Total Stock` by `Product_Category` and `Warehouse`
- **Top-Right Visual:** Line Chart — Monthly Demand Trends (`Order_Quantity`) by `Product_Category` showing Summer and December seasonal peaks
- **Bottom Table:** SKU-Level Replenishment Alert Table (`Product_ID`, `Product_Category`, `Warehouse`, `Stock_Quantity`, `Reorder_Point`, `Stock Cover Ratio`, `Stock_Health_Status`)
