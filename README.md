# Supply Chain and Inventory Analysis - F&B Supply Command Center

## Business Problem
How can a multi-warehouse Food & Beverage (F&B) distribution company continuously monitor **stock availability**, **supplier performance**, and **delivery efficiency** while minimizing cold-chain quality issues and seasonal perishable waste?

This end-to-end analytics project demonstrates **Excel data cleaning & validation**, **MySQL data profiling**, **Python exploratory analysis**, and a **3-page executive Power BI Command Center dashboard**.

---

## Power BI Command Center Preview
![F&B Supply Command Center Dashboard](powerbi/dashboard_preview.png)

> **3-Page Report Structure:** Page 1 (*Inventory Overview - shown above*), Page 2 (*Supplier Analysis*), and Page 3 (*Product Analysis*). See [powerbi/Dashboard_Architecture_and_DAX.md](powerbi/Dashboard_Architecture_and_DAX.md) for the complete layout and DAX measures.

---

## Dataset Attribution & Licence
- **Reference Benchmark:** Inspired by open-source retail and F&B supply chain schemas (nikhilsabban/supplychain_analysis & DataCo Supply Chain Dataset).
- **Dataset Construction & Licence:** The data/raw_supply_chain_data.csv (3,215 rows) and data/clean_supply_chain_data.csv (3,200 cleaned records across 2024-2025) files are synthetically modeled after European F&B distribution operations across 5 hubs (Vilnius DC, Tallinn Cross-Dock, Riga Central DC, Warsaw Hub, Berlin Export Hub) and 5 product categories (Frozen, Snacks, Beverages, Dairy, Bakery). Released under the **MIT License** for open portfolio and educational use.

---

## Repository Structure
    Supply-Chain-Inventory-Analysis/
    |-- data/
    |   |-- raw_supply_chain_data.csv            # Raw dataset with duplicates, missing values & negative stock anomalies
    |   |-- clean_supply_chain_data.csv          # Validated dataset ready for MySQL & Power BI
    |-- excel/
    |   |-- Supply_Chain_Inventory_Analysis.xlsx # 4-tab workbook (Executive Dashboard, Cleaning Audit, Clean Data, Raw Data)
    |-- sql/
    |   |-- supply_chain_analysis.sql            # MySQL table DDL + core & command-center KPI queries
    |-- python/
    |   |-- supply_chain_eda.py                  # Pandas validation, profiling & Matplotlib chart generator
    |   |-- charts/                              # Generated PNG visualizations
    |-- powerbi/
    |   |-- dashboard_preview.png                # Executive Command Center dashboard preview
    |   |-- Dashboard_Architecture_and_DAX.md    # 3-page layout blueprint & complete DAX measure library
    |-- LICENSE
    |-- README.md

---

## Step-by-Step Implementation

### Step 1 - Excel: Data Cleaning & Validation (excel/Supply_Chain_Inventory_Analysis.xlsx)
- **Duplicate Removal:** Identified and removed 15 duplicate Order_ID rows (3,215 -> 3,200 unique orders).
- **Missing-Value Imputation:** Resolved missing Stock_Quantity (imputed median 108 units) and missing Supplier records.
- **Stock Quantity Validation:** Detected and corrected negative inventory entry (-15 units).
- **Date Standardization & Lead Time:** Formatted Order_Date and Delivery_Date to YYYY-MM-DD and calculated delivery lead time (=Delivery_Date - Order_Date), preserving blanks for active In Transit shipments.
- **Defensible Low-Stock Threshold:** Established a standard warehouse reorder point of **120 units** (~2.5 days of average demand) and defined a **Critical Low-Stock Threshold of < 96 units** (Stock_Cover_Ratio < 0.80, flagged as CRIT), with 96-119 units (0.80-0.99) flagged as LOW.

### Step 2 - MySQL: SQL Profiling & KPI Queries (sql/supply_chain_analysis.sql)
- Built the supply_chain relational table and authored queries for total inventory, category-level stock distribution, supplier order volume & on-time delivery %, average lead time (DATEDIFF), low-stock alerts (Stock_Quantity < 96), and warehouse stock cover ratios.

### Step 3 - Power BI: 3-Page Command Center Dashboard (powerbi/Dashboard_Architecture_and_DAX.md)
1. **Inventory Overview:** Top KPI strip (OTIF %, Avg Late Days, Avg Lead Time, Return Rate %, Quality Issue Rate %), Waste Rate & Seasonal Demand Peaks trend, and Warehouse Inventory Health status table (CRIT, LOW, MON, OK).
2. **Supplier Analysis:** Order volume, delivery lead time vs. SLA target, on-time delivery rate, and supplier quality scorecards.
3. **Product Analysis:** Category stock distribution, seasonal demand surges (Summer & December peaks), and SKU-level replenishment alerts.

### Step 4 - Python: Pandas EDA & Visualization (python/supply_chain_eda.py)
- Automated missing-value auditing, lead-time calculation, category aggregation, and distribution plotting using pandas and matplotlib.

---

## Key Analytical Findings
- **Cold-Chain & Dry Lead Times:** Frozen (10.1 days), Snacks (9.6 days), and Beverages (9.2 days) carry the longest delivery lead times compared to fast-turn Dairy (5.7 days) and Bakery (2.1 days).
- **Warehouse Replenishment Risk:** Vilnius DC (0.76 cover ratio - CRIT) and Tallinn Cross-Dock, Riga Central DC, and Warsaw Hub (0.83-0.93 - LOW) require immediate stock transfers or purchase order acceleration.
- **Quality & Waste Hotspots:** Frozen, Dairy, and Snacks exceed the 3.0% quality issue threshold, while perishable expiration spikes during Summer and December demand peaks.
