# Supply Chain \& Order Fulfillment Performance Analytics

Analysis of 180,519 order-line records from a global distributor (DataCo Global,
2015–2018) to identify where the business is losing money and missing delivery
commitments — and where recommend fixes.

[**Live Tableau Dashboard →**](#) *https://public.tableau.com/app/profile/athul.sriram.sampathkumar/viz/SupplyChainFulfillmentProfitabilityAnalysis/SupplyChainFulfillmentPerformance?publish=yes\&showOnboarding=true* 

## Business Questions

1. Which regions and shipping modes have the worst on-time delivery performance?
2. Which product categories drive the most profit, and which barely break even?
3. Is discounting past a certain threshold actually hurting margin?
4. What share of orders are lost to cancellations or fraud, and where?

## Data Source

[DataCo Smart Supply Chain Dataset](https://data.mendeley.com/datasets/8gx2fvg2k6/5)
(Constante, Silva, Pereira — Mendeley Data, 2019). 180,519 order-line records,
53 columns, spanning 2015–2018 across 5 markets and 23 regions.

The raw CSV (\~90MB) isn't committed to this repo. To reproduce:

1. Download `DataCoSupplyChainDataset.csv` from the source above (or the
[GitHub mirror](https://github.com/ashishpatel26/DataCo-SMART-SUPPLY-CHAIN-FOR-BIG-DATA-ANALYSIS))
into `data/`
2. Run `python scripts/clean\_data.py` to produce `data/orders\_clean.csv`

## Methodology

* **Cleaning (Python/Pandas):** dropped PII and unusable columns (customer email,
password, name, street, product image/description), parsed order and shipping
dates, and engineered fields for delivery delay, on-time flag, profit margin %,
and order year/month.
* **Analysis (SQL / PostgreSQL):** wrote aggregate queries covering fulfillment
performance, category profitability, order status funnel, and discount impact
on margin. Full queries in `sql/analysis\_queries.sql`.
* **Visualization (Tableau Public):** built a 4-page interactive dashboard —
see `docs/tableau\_dashboard\_blueprint.md` for the full spec.

## Key Findings

**1. Late deliveries affect 55% of all orders.**
Across the full dataset, 54.8% of orders were delivered late relative to their
scheduled window, with an average delay of \~0.6 days beyond the scheduled date.

**2. First Class shipping has the worst on-time rate of any shipping mode —
not the best.**

|Shipping Mode|Orders|Late Delivery Rate|
|-|-|-|
|First Class|27,814|**95.3%**|
|Second Class|35,216|76.6%|
|Same Day|9,737|45.7%|
|Standard Class|107,752|38.1%|

This is counterintuitive — the premium shipping tier is the least reliable,
which points to a carrier or fulfillment-process issue rather than a capacity
or demand problem. This would be my top operational recommendation to flag.

**3. Central Africa, South Asia, and Western Europe have the highest late
delivery rates by region** (56–58%), while Canada performs best (48.8%).

**4. Margin erodes as discount rate increases.**

|Discount Bucket|Orders|Avg Margin %|
|-|-|-|
|0% (no discount)|10,028|12.7%|
|1–10%|80,230|11.6%|
|11–20%|70,203|10.1%|
|21–30%|20,058|9.2%|

Margin drops by roughly a quarter (12.7% → 9.2%) between no discount and
21–30% discount tiers — suggesting current discount policy past \~20% is
eating into profitability faster than it's driving volume.

**5. Fishing, Cleats, and Camping \& Hiking are the top 3 categories by both
sales and profit**, together contributing over $1.6M in profit. No category
was loss-making at the aggregate level in this dataset.

**6. 4.3% of orders are cancellations or suspected fraud**, concentrated
enough to be worth a dedicated fraud/cancellation review process.

## Repo Structure

```
├── data/                      # raw + cleaned data (gitignored — see Data Source)
├── scripts/
│   └── clean\_data.py          # cleaning + feature engineering
├── sql/
│   ├── schema.sql             # Postgres table schema
│   └── analysis\_queries.sql   # all analysis queries
├── exports/                   # small aggregate CSVs (dashboard-ready)
├── docs/
│   └── tableau\_dashboard\_blueprint.md   # page-by-page dashboard spec
└── README.md
```

## Tools

Python (Pandas) · PostgreSQL · SQL · Tableau Public

