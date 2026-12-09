-- ============================================================================
-- Supply Chain & Inventory Analysis - MySQL Database Schema & Profiling Queries
-- Table: supply_chain
-- ============================================================================

CREATE DATABASE IF NOT EXISTS fnb_supply_chain;
USE fnb_supply_chain;

DROP TABLE IF EXISTS supply_chain;

CREATE TABLE supply_chain (
    Order_ID VARCHAR(20) PRIMARY KEY,
    Product_ID VARCHAR(20) NOT NULL,
    Product_Category VARCHAR(50) NOT NULL,
    Warehouse VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    Supplier VARCHAR(100) NOT NULL,
    Priority VARCHAR(20),
    Stock_Quantity INT NOT NULL,
    Reorder_Point INT NOT NULL,
    Order_Quantity INT NOT NULL,
    Unit_Price_USD DECIMAL(10, 2),
    Order_Revenue_USD DECIMAL(12, 2),
    Order_Date DATE NOT NULL,
    Delivery_Date DATE NULL,
    Planned_Lead_Time_Days INT,
    Shipping_Status VARCHAR(30),
    Quality_Issue VARCHAR(10),
    Return_Flag VARCHAR(10),
    Expired_Units INT DEFAULT 0,
    Waste_Cost_USD DECIMAL(10, 2) DEFAULT 0.00,
    Shelf_Life_Days INT,
    Lead_Time_Days INT NULL,
    Late_Days INT NULL,
    OTIF_Status VARCHAR(20),
    Stock_Cover_Ratio DECIMAL(5, 2),
    Stock_Health_Status VARCHAR(10)
);

-- ============================================================================
-- CORE REQUIRED QUERIES
-- ============================================================================

-- 1. Total inventory quantity
SELECT SUM(Stock_Quantity) AS total_stock
FROM supply_chain;

-- 2. Inventory by product category
SELECT Product_Category,
       SUM(Stock_Quantity) AS total_stock,
       ROUND(AVG(Stock_Quantity), 1) AS avg_stock_per_order
FROM supply_chain
GROUP BY Product_Category
ORDER BY total_stock DESC;

-- 3. Supplier performance (Orders, Lead Time, On-Time Rate, Quality Issues)
SELECT Supplier,
       COUNT(*) AS total_orders,
       SUM(Order_Quantity) AS total_units_ordered,
       ROUND(AVG(DATEDIFF(Delivery_Date, Order_Date)), 2) AS avg_delivery_days,
       ROUND(100.0 * SUM(CASE WHEN Shipping_Status = 'Delivered' THEN 1 ELSE 0 END) /
             NULLIF(SUM(CASE WHEN Shipping_Status <> 'In Transit' THEN 1 ELSE 0 END), 0), 1) AS on_time_pct,
       ROUND(100.0 * SUM(CASE WHEN Quality_Issue = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS quality_issue_pct
FROM supply_chain
GROUP BY Supplier
ORDER BY total_orders DESC;

-- 4. Average delivery time
SELECT ROUND(
    AVG(DATEDIFF(Delivery_Date, Order_Date)), 2
) AS average_delivery_days
FROM supply_chain
WHERE Delivery_Date IS NOT NULL
  AND Order_Date IS NOT NULL;

-- 5. Products with low stock (Defensible Threshold: Stock_Quantity < 96 units, i.e., < 80% of 120-unit Reorder Point / CRIT status)
SELECT Product_ID,
       Product_Category,
       Warehouse,
       Stock_Quantity,
       Reorder_Point,
       ROUND(Stock_Quantity / Reorder_Point, 2) AS cover_ratio
FROM supply_chain
WHERE Stock_Quantity < 96
ORDER BY Stock_Quantity ASC;

-- ============================================================================
-- EXTENDED COMMAND CENTER KPIs (OTIF, Warehouse Health, Monthly Late Trend)
-- ============================================================================

-- 6. Overall Command Center KPIs (OTIF %, Avg Late Days, Return Rate %, Quality Issue %)
SELECT 
    ROUND(100.0 * SUM(CASE WHEN OTIF_Status = 'OTIF' THEN 1 ELSE 0 END) /
          NULLIF(SUM(CASE WHEN Shipping_Status <> 'In Transit' THEN 1 ELSE 0 END), 0), 1) AS otif_pct,
    ROUND(AVG(Late_Days), 1) AS avg_late_days,
    ROUND(AVG(Lead_Time_Days), 1) AS avg_lead_time_days,
    ROUND(100.0 * SUM(CASE WHEN Return_Flag = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS return_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN Quality_Issue = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS quality_issue_pct
FROM supply_chain;

-- 7. Inventory Health by Warehouse
SELECT Warehouse,
       Region,
       ROUND(AVG(Stock_Quantity), 0) AS avg_closing_stock,
       ROUND(AVG(Reorder_Point), 0) AS reorder_point,
       ROUND(AVG(Stock_Quantity) / AVG(Reorder_Point), 2) AS cover_ratio,
       CASE 
           WHEN (AVG(Stock_Quantity) / AVG(Reorder_Point)) < 0.80 THEN 'CRIT'
           WHEN (AVG(Stock_Quantity) / AVG(Reorder_Point)) < 1.00 THEN 'LOW'
           WHEN (AVG(Stock_Quantity) / AVG(Reorder_Point)) <= 1.25 THEN 'MON'
           ELSE 'OK'
       END AS status
FROM supply_chain
GROUP BY Warehouse, Region
ORDER BY cover_ratio ASC;

-- 8. Category Lead Time vs Planned & Waste Cost
SELECT Product_Category,
       ROUND(AVG(Lead_Time_Days), 1) AS avg_lead_time,
       ROUND(AVG(Planned_Lead_Time_Days), 1) AS planned_lead_time,
       SUM(Expired_Units) AS expired_units,
       ROUND(SUM(Waste_Cost_USD), 2) AS waste_cost_usd
FROM supply_chain
GROUP BY Product_Category
ORDER BY avg_lead_time DESC;
