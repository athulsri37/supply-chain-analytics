"""
Clean and prep the DataCo Supply Chain dataset for SQL analysis + Tableau.
- Drops PII and unusable columns
- Parses dates
- Engineers delivery/fulfillment metrics
- Writes a clean CSV for loading into Postgres / Tableau
"""
import pandas as pd

RAW_PATH = "data/DataCoSupplyChainDataset.csv"
OUT_PATH = "data/orders_clean.csv"

df = pd.read_csv(RAW_PATH, encoding="latin1")

# Drop PII / unusable columns
drop_cols = [
    "Customer Email", "Customer Password", "Customer Fname", "Customer Lname",
    "Customer Street", "Product Image", "Product Description", "Product Status",
    "Order Zipcode", "Customer Zipcode",
]
df = df.drop(columns=drop_cols)

# Standardize column names to snake_case
df.columns = (
    df.columns.str.strip()
    .str.replace(r"[^\w\s]", "", regex=True)
    .str.replace(r"\s+", "_", regex=True)
    .str.lower()
)

# Parse dates
df["order_date_dateorders"] = pd.to_datetime(df["order_date_dateorders"])
df["shipping_date_dateorders"] = pd.to_datetime(df["shipping_date_dateorders"])
df = df.rename(columns={
    "order_date_dateorders": "order_date",
    "shipping_date_dateorders": "shipping_date",
})

# Engineered fields
df["delivery_delay_days"] = df["days_for_shipping_real"] - df["days_for_shipment_scheduled"]
df["is_late"] = (df["late_delivery_risk"] == 1).astype(int)
df["is_on_time_or_early"] = (df["delivery_delay_days"] <= 0).astype(int)
df["profit_margin_pct"] = (df["order_profit_per_order"] / df["sales"]).round(4)
df["order_year"] = df["order_date"].dt.year
df["order_month"] = df["order_date"].dt.to_period("M").astype(str)
df["order_year_month"] = df["order_date"].dt.strftime("%Y-%m")
df["is_cancelled_or_fraud"] = df["order_status"].isin(["CANCELED", "SUSPECTED_FRAUD"]).astype(int)

df.to_csv(OUT_PATH, index=False)
print(f"Wrote {len(df):,} rows, {len(df.columns)} columns -> {OUT_PATH}")
print(df.dtypes)
