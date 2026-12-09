# Supply Chain and Inventory Analysis — F&B Supply Command Center

## Business Problem
How can a multi-warehouse Food & Beverage (F&B) distribution company continuously monitor **stock availability**, **supplier performance**, and **delivery efficiency** while minimizing cold-chain quality issues and seasonal perishable waste?

This end-to-end analytics project demonstrates **Excel data cleaning & validation**, **MySQL data profiling**, **Python exploratory analysis**, and a **3-page executive Power BI Command Center dashboard**.

---

## Power BI Command Center Preview
![F&B Supply Command Center Dashboard](powerbi/dashboard_preview.png)

> **3-Page Report Structure:** Page 1 (*Inventory Overview — shown above*), Page 2 (*Supplier Analysis*), and Page 3 (*Product Analysis*). See [`powerbi/PowerBI_Dashboard_Guide.md`](powerbi/PowerBI_Dashboard_Guide.md) for the complete layout and DAX measures.

---

## Dataset Attribution & Licence
- **Reference Benchmark:** Inspired by open-source retail and F&B supply chain schemas (`nikhilsabban/supplychain_analysis` & DataCo Supply Chain Dataset).
- **Dataset Construction & Licence:** The `data/raw_supply_chain_data.csv` (3,215 rows) and `data/clean_supply_chain_data.csv` (3,200 cleaned records across 2024–2025) files are synthetically modeled after European F&B distribution operations across 5 hubs (`Vilnius DC`, `Tallinn Cross-Dock`, `Riga Central DC`, `Warsaw Hub`, `Berlin Export Hub`) and 5 product categories (`Frozen`, `Snacks`, `Beverages`, `Dairy`, `Bakery`). Released under the **MIT License** for open portfolio and educational use.

---

## Repository Structure
```text
Supply-Chain-Inventory-Analysis/
├── data/
│   ├── raw_supply_chain_data.csv         # Raw dataset with duplicates, missing values & negative stock anomalies
│   └── clean_supply_chain_data.csv       # Validated dataset ready for MySQL & Power BI
├── excel/
│   └── Supply_Chain_Inventory_Analysis.xlsx  # 4-tab workbook (Executive Dashboard, Cleaning Audit, Clean Data, Raw Data)
├── sql/
│   └── supply_chain_analysis.sql         # MySQL table DDL + core & command-center KPI queries
├── python/
│   ├── supply_chain_eda.py               # Pandas validation, profiling & Matplotlib chart generator
│   └── charts/                           # Generated PNG visualizations
├── powerbi/
│   ├── dashboard_preview.png             # Executive Command Center dashboard preview
│   └── PowerBI_Dashboard_Guide.md        # 3-page layout blueprint & complete DAX measure library
└── README.md
