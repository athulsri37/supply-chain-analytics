# Tableau Dashboard Build Blueprint

This is a page-by-page spec for building the dashboard in Tableau Public. Connect Tableau
to `data/orders_clean.csv` (generate it by running `scripts/clean_data.py` on the raw
dataset — see main README for the download link since the file is too large to commit
to GitHub directly).

## Setup
1. Open Tableau Public → **Connect to Data** → Text File → select `orders_clean.csv`.
2. Confirm `order_date` and `shipping_date` are recognized as Date fields (Tableau usually
   auto-detects this; if not, right-click the field → Change Data Type → Date).
3. Create a Tableau **Dashboard** with 3 sheets/tabs as described below, then a 4th
   "Overview" dashboard that combines KPI cards + 2 supporting charts.

---

## Page 1 — Fulfillment Performance
**Goal: where is the business missing delivery promises?**

- **KPI cards (top row):** Total Orders, Late Delivery Rate %, Avg Delivery Delay (days)
  - Late Delivery Rate = `SUM([is_late]) / COUNT([order_id])`
- **Bar chart:** Late Delivery Rate % by `order_region`, sorted descending, colored by `market`
- **Bar chart:** Late Delivery Rate % by `shipping_mode`
  - This is your standout finding — First Class shipping has the *highest* late rate (95.3%),
    not the lowest. Lead with this insight in the README and interviews.
- **Filter controls:** Market, Order Region, Shipping Mode, Order Year

## Page 2 — Profitability
**Goal: where does the business make (or lose) money?**

- **KPI cards:** Total Sales, Total Profit, Avg Profit Margin %
- **Bar chart:** Total Profit by `category_name` (top 15, descending)
- **Scatter plot:** Avg Margin % (y-axis) vs Total Sales (x-axis) by category — size by
  order count. This quickly shows high-revenue-but-low-margin categories worth flagging.
- **Line chart:** Total Sales & Total Profit by `order_year_month` (dual axis)
- **Filter controls:** Category, Customer Segment, Market

## Page 3 — Order Fulfillment Funnel & Discounting
**Goal: what's happening to orders operationally, and is discounting working?**

- **Bar/donut chart:** Order count by `order_status` with % of total labels
  - Flag `CANCELED` and `SUSPECTED_FRAUD` combined (~4.3% of orders) as an operational
    risk callout
- **Bar chart:** Avg Margin % by discount bucket (0%, 1-10%, 11-20%, 21-30%, 30%+)
  - Shows margin erosion as discount rate increases — a direct, actionable insight
- **Filter controls:** Order Status, Order Year

## Page 4 — Overview (combine into one dashboard view)
Combine the KPI cards from Pages 1–2 at the top, plus the Late Delivery by Region chart
and the Profit by Category chart underneath. This is the page you screenshot for your
README and link first when sharing.

---

## Design notes
- Use a consistent color palette: one color for "good" (on-time/profitable) and one for
  "bad" (late/loss) throughout — don't let Tableau's default rainbow palette carry meaning.
- Add tooltips with the underlying numbers (order count, exact %) so hovering tells a
  complete story.
- Publish via **Server → Publish Workbook** in Tableau Public, then grab the shareable
  link for your README and resume.

## Story to tell in interviews
"I analyzed 180K+ order records from a global distributor and found that late deliveries
affected 55% of all orders — and counterintuitively, First Class shipping had the worst
on-time performance of any shipping mode (95% late vs. 38% for Standard Class), suggesting
a fulfillment process or carrier issue rather than a demand problem. I also found margin
erosion past a 20% discount threshold, which I flagged as a pricing policy risk."
