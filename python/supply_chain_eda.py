import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# Load raw dataset
raw_path = os.path.join("data", "raw_supply_chain_data.csv")
df = pd.read_csv(raw_path)

print("=== 1. INITIAL DATA PROFILING & MISSING VALUES ===")
print("Raw Shape:", df.shape)
print("Missing Values per Column:\n", df.isnull().sum()[df.isnull().sum() > 0])
print("Exact Duplicate Order_IDs:", df.duplicated(subset=["Order_ID"]).sum())

# Data Cleaning
df_clean = df.drop_duplicates(subset=["Order_ID"]).copy()
df_clean["Stock_Quantity"] = df_clean["Stock_Quantity"].fillna(df_clean["Stock_Quantity"].median()).abs().astype(int)
df_clean["Supplier"] = df_clean["Supplier"].fillna("BalticFresh Foods")

# Date parsing & Lead Time calculation
df_clean["Order_Date"] = pd.to_datetime(df_clean["Order_Date"])
df_clean["Delivery_Date"] = pd.to_datetime(df_clean["Delivery_Date"], errors="coerce")
df_clean["Lead_Time_Days"] = (df_clean["Delivery_Date"] - df_clean["Order_Date"]).dt.days
df_clean["Late_Days"] = np.maximum(0, df_clean["Lead_Time_Days"] - df_clean["Planned_Lead_Time_Days"])

print("\n=== 2. DELIVERY TIME & COMMAND CENTER METRICS ===")
print(f"Average Lead Time (Days): {df_clean['Lead_Time_Days'].mean():.2f}")
print(f"Average Late Days: {df_clean['Late_Days'].mean():.2f}")
print(f"Return Rate (%): {(df_clean['Return_Flag'] == 'Yes').mean() * 100:.2f}%")
print(f"Quality Issue Rate (%): {(df_clean['Quality_Issue'] == 'Yes').mean() * 100:.2f}%")

print("\n=== 3. PRODUCT CATEGORY COMPARISON ===")
cat_summary = df_clean.groupby("Product_Category").agg(
    Total_Stock=("Stock_Quantity", "sum"),
    Avg_Stock=("Stock_Quantity", "mean"),
    Total_Orders=("Order_ID", "count"),
    Avg_Lead_Time=("Lead_Time_Days", "mean"),
    Quality_Issue_Pct=("Quality_Issue", lambda s: (s == "Yes").mean() * 100),
    Waste_Cost_USD=("Waste_Cost_USD", "sum")
).round(2)
print(cat_summary)

# Generate Visualizations
os.makedirs("python/charts", exist_ok=True)
plt.style.use("seaborn-v0_8-whitegrid")

# Chart 1: Stock Distribution by Category
fig, ax = plt.subplots(figsize=(8, 4.5))
cat_stock = df_clean.groupby("Product_Category")["Stock_Quantity"].sum().sort_values(ascending=True)
cat_stock.plot(kind="barh", color="#0D9488", ax=ax)
ax.set_title("Total Stock Quantity by Product Category", fontsize=12, fontweight="bold")
ax.set_xlabel("Total Stock Units")
ax.set_ylabel("Product Category")
plt.tight_layout()
plt.savefig("python/charts/01_stock_by_category.png", dpi=150)
plt.close()

# Chart 2: Average Lead Time by Category vs Overall Average
fig, ax = plt.subplots(figsize=(8, 4.5))
cat_lt = df_clean.groupby("Product_Category")["Lead_Time_Days"].mean().sort_values(ascending=True)
cat_lt.plot(kind="barh", color="#1B2A4A", ax=ax)
ax.axvline(df_clean["Lead_Time_Days"].mean(), color="#DC2626", linestyle="--", label=f"Avg: {df_clean['Lead_Time_Days'].mean():.1f}d")
ax.set_title("Average Delivery Lead Time by Category (Days)", fontsize=12, fontweight="bold")
ax.set_xlabel("Days Order to Ship")
ax.legend()
plt.tight_layout()
plt.savefig("python/charts/02_lead_time_by_category.png", dpi=150)
plt.close()

# Chart 3: Stock Distribution Histogram with Low-Stock Threshold (96 units)
fig, ax = plt.subplots(figsize=(8, 4.5))
ax.hist(df_clean["Stock_Quantity"], bins=25, color="#3B82F6", edgecolor="white", alpha=0.85)
ax.axvline(96, color="#DC2626", linestyle="--", linewidth=2, label="Critical Low-Stock Threshold (96 units)")
ax.set_title("Stock Quantity Distribution Across Warehouse Orders", fontsize=12, fontweight="bold")
ax.set_xlabel("Stock Quantity (Units)")
ax.set_ylabel("Frequency")
ax.legend()
plt.tight_layout()
plt.savefig("python/charts/03_stock_distribution.png", dpi=150)
plt.close()

print("\nCharts saved in python/charts/")
