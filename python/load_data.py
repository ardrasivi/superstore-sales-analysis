"""Clean the Superstore CSV and load it into SQLite."""
import sqlite3
import pandas as pd

CSV_PATH = "data/Sample - Superstore.csv"
DB_PATH = "superstore.db"

df = pd.read_csv(CSV_PATH, encoding="latin-1")

# snake_case column names
df.columns = (df.columns.str.strip().str.lower()
              .str.replace(" ", "_").str.replace("-", "_"))

print("Rows:", len(df))
print("Duplicates:", df.duplicated().sum())
print("Nulls per column:\n", df.isnull().sum())

df = df.drop_duplicates().reset_index(drop=True)

# --- Dates: this file mixes formats (e.g. 11-08-2016 and 4/15/2017) ---
# Try month-first and day-first. Keep the reading where the ship date is
# 0-30 days after the order date (prefer month-first if both work).
def parse(col, dayfirst):
    return pd.to_datetime(df[col].astype(str).str.strip(),
                          format="mixed", dayfirst=dayfirst, errors="coerce")

o_m, s_m = parse("order_date", False), parse("ship_date", False)
o_d, s_d = parse("order_date", True), parse("ship_date", True)

ok_m = ((s_m - o_m).dt.days.between(0, 30))
ok_d = ((s_d - o_d).dt.days.between(0, 30))

use_m = ok_m | ~ok_d
order_date = o_m.where(use_m, o_d)
ship_date = s_m.where(use_m, s_d)

bad = (~(ok_m | ok_d)).sum()
print("Rows with unclear dates (kept month-first):", bad)
print("Rows read day-first:", (~use_m).sum())

df["order_date"] = order_date.dt.strftime("%Y-%m-%d")
df["ship_date"] = ship_date.dt.strftime("%Y-%m-%d")
print("Date range:", df["order_date"].min(), "to", df["order_date"].max())

with sqlite3.connect(DB_PATH) as conn:
    df.to_sql("orders", conn, if_exists="replace", index=False)

print(f"Loaded {len(df)} rows into {DB_PATH}")
