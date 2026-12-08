# Retail Sales Analysis: Superstore

## Business Question
Where does the company make and lose money, and what can it change to improve profit?

## Data
Sample Superstore dataset (Kaggle): 9,994 order line items from January 2014 to December 2017, with sales, profit, discount, category, region and customer fields.

## Tools
SQL (SQLite), Python (pandas), Excel

## Approach
1. **Cleaned the data** with Python (`python/load_data.py`): checked for duplicates (0) and nulls (0), renamed columns, and standardized dates. The file mixed several date formats, so the script reads each row both ways and keeps the reading where the ship date falls 0-30 days after the order date.
2. **Loaded** the clean data into a SQLite database.
3. **Analyzed** it with SQL (`sql/analysis.sql`) using aggregations, CASE statements, grouping, and date functions.
4. **Visualized** the key findings in Excel (`outputs/`).

## Key Insights

**1. The business is profitable overall, but with a thin margin.**
It made $2.30M in sales and $286K in profit across 5,009 orders, a 12.47% margin.

**2. Three sub-categories lose money.**
Tables (-$17,725), Bookcases (-$3,473) and Supplies (-$1,189). Tables is the biggest problem: $207K in sales but a -8.6% margin. Machines also looks weak, with $189K in sales and only $3.4K in profit (a 1.8% margin).

**3. Discounts above 20% are unprofitable.**

| Discount | Line items | Profit |
|---|---|---|
| 0% | 4,798 | +$320,988 |
| 1-20% | 3,803 | +$100,785 |
| 21-40% | 460 | -$35,817 |
| 40%+ | 933 | -$99,559 |

The 1,393 line items (about 14% of all sales lines) sold at a discount above 20% lost $135K combined. Line items at 20% or less earned $422K.

![Profit by discount band](outputs/discount_profit.png)

**4. The weakest sub-categories are among the most heavily discounted.**
Tables (26.1% average discount), Bookcases (21.1%) and Machines (30.6%) are the weakest performers. Copiers, with a 16.2% average discount, earn $55.6K in profit. Binders are an exception: profitable ($30K) despite a 37.2% average discount, which suggests a high base margin and deserves a separate look.

**5. Sales are strongly seasonal.**
November ($352K) and December ($325K) are the peak months, with September ($308K) third. October to December brings in 38% of annual sales. February is the weakest month at $60K, so November sells nearly 6 times as much.

![Monthly sales](outputs/monthly_sales.png)

**6. Revenue rank is not profit rank for customers.**
The #1 customer by revenue (SM-20320, $25K) generated a $2K loss, and the #6 customer (KL-16645) earned only a 5.7% margin on $14K. Customers should be judged by profit, not revenue alone.

## Recommendations
1. **Cap discounts at 20%**, or require manager approval above it. If the 1,393 high-discount line items had only broken even, profit would be about $135K higher.
2. **Review pricing on Tables, Bookcases and Machines first**, since they combine heavy discounts with weak or negative profit.
3. **Plan around seasonality.** Build inventory and staffing before September, and use promotions in slow months (January and February) instead of discounting in the November-December peak, when demand is already high.
4. **Track customer profitability, not just revenue**, and review discount levels for large accounts such as SM-20320.

## Limitations and Next Steps
- This dataset has customer IDs but no customer names.
- Analysis covers sales, profit and discounts only; shipping costs and returns are not included.
- Next steps: analyze regions and states, test Binders' margin structure, and forecast monthly sales.

## Repo Structure
```
data/      raw CSV (not committed if large)
sql/       analysis queries
python/    data loading and cleaning
outputs/   charts and Excel workbook
```

## How to Run
1. Download "Sample - Superstore.csv" from Kaggle into the `data/` folder.
2. Install pandas: `py -m pip install pandas`
3. Build the database: `py python\load_data.py`
4. Open `superstore.db` in DB Browser for SQLite and run the queries in `sql/analysis.sql`.
