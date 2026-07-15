-- ============================================================
-- Supply Chain / Order Fulfillment Performance Analysis
-- Dataset: DataCo Global (2015-2017), 180,519 order-line records
-- ============================================================

-- 1. OVERVIEW KPIs
-- Headline numbers for the dashboard's top KPI cards
SELECT
    COUNT(DISTINCT order_id)                                   AS total_orders,
    ROUND(SUM(sales)::numeric, 0)                               AS total_sales,
    ROUND(SUM(order_profit_per_order)::numeric, 0)              AS total_profit,
    ROUND(AVG(profit_margin_pct) * 100, 1)                      AS avg_profit_margin_pct,
    ROUND(AVG(is_late) * 100, 1)                                AS late_delivery_rate_pct,
    ROUND(AVG(delivery_delay_days)::numeric, 2)                 AS avg_delivery_delay_days,
    ROUND(AVG(is_cancelled_or_fraud) * 100, 1)                  AS cancel_fraud_rate_pct
FROM orders_clean;

-- 2. LATE DELIVERY RATE BY REGION
-- Which regions have the worst fulfillment performance
SELECT
    order_region,
    market,
    COUNT(*)                                   AS order_count,
    ROUND(AVG(is_late) * 100, 1)               AS late_delivery_rate_pct,
    ROUND(AVG(delivery_delay_days)::numeric, 2) AS avg_delay_days
FROM orders_clean
GROUP BY order_region, market
ORDER BY late_delivery_rate_pct DESC;

-- 3. LATE DELIVERY RATE BY SHIPPING MODE
SELECT
    shipping_mode,
    COUNT(*)                                    AS order_count,
    ROUND(AVG(is_late) * 100, 1)                AS late_delivery_rate_pct,
    ROUND(AVG(days_for_shipping_real)::numeric, 2)   AS avg_actual_days,
    ROUND(AVG(days_for_shipment_scheduled)::numeric, 2) AS avg_scheduled_days
FROM orders_clean
GROUP BY shipping_mode
ORDER BY late_delivery_rate_pct DESC;

-- 4. PROFITABILITY BY PRODUCT CATEGORY
SELECT
    category_name,
    COUNT(*)                                    AS order_count,
    ROUND(SUM(sales)::numeric, 0)               AS total_sales,
    ROUND(SUM(order_profit_per_order)::numeric, 0) AS total_profit,
    ROUND(AVG(profit_margin_pct) * 100, 1)       AS avg_margin_pct,
    ROUND(AVG(is_late) * 100, 1)                 AS late_delivery_rate_pct
FROM orders_clean
GROUP BY category_name
ORDER BY total_profit DESC;

-- 5. LOSS-MAKING CATEGORIES (negative margin — where money is being lost)
SELECT
    category_name,
    ROUND(SUM(order_profit_per_order)::numeric, 0) AS total_profit,
    ROUND(AVG(profit_margin_pct) * 100, 1)          AS avg_margin_pct,
    COUNT(*) AS order_count
FROM orders_clean
GROUP BY category_name
HAVING SUM(order_profit_per_order) < 0
ORDER BY total_profit ASC;

-- 6. ORDER STATUS FUNNEL (cancellations / fraud / on-hold as % of orders)
SELECT
    order_status,
    COUNT(*)                                          AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total
FROM orders_clean
GROUP BY order_status
ORDER BY order_count DESC;

-- 7. DISCOUNT IMPACT ON PROFIT MARGIN
-- Buckets discount rate to see where discounting stops paying off
SELECT
    CASE
        WHEN order_item_discount_rate = 0 THEN '0% (no discount)'
        WHEN order_item_discount_rate <= 0.10 THEN '1-10%'
        WHEN order_item_discount_rate <= 0.20 THEN '11-20%'
        WHEN order_item_discount_rate <= 0.30 THEN '21-30%'
        ELSE '30%+'
    END AS discount_bucket,
    COUNT(*)                              AS order_count,
    ROUND(AVG(profit_margin_pct) * 100, 1) AS avg_margin_pct
FROM orders_clean
GROUP BY discount_bucket
ORDER BY discount_bucket;

-- 8. MONTHLY TREND — sales, profit, late delivery rate over time
SELECT
    order_year_month,
    COUNT(*)                                     AS order_count,
    ROUND(SUM(sales)::numeric, 0)                AS total_sales,
    ROUND(SUM(order_profit_per_order)::numeric, 0) AS total_profit,
    ROUND(AVG(is_late) * 100, 1)                 AS late_delivery_rate_pct
FROM orders_clean
GROUP BY order_year_month
ORDER BY order_year_month;

-- 9. CUSTOMER SEGMENT PERFORMANCE
SELECT
    customer_segment,
    COUNT(*)                                     AS order_count,
    ROUND(SUM(sales)::numeric, 0)                AS total_sales,
    ROUND(AVG(profit_margin_pct) * 100, 1)       AS avg_margin_pct,
    ROUND(AVG(is_late) * 100, 1)                 AS late_delivery_rate_pct
FROM orders_clean
GROUP BY customer_segment
ORDER BY total_sales DESC;

-- 10. TOP 15 PRODUCTS BY SALES vs LATE DELIVERY RATE
-- Surfaces high-revenue products that ALSO have fulfillment problems
SELECT
    product_name,
    COUNT(*)                              AS order_count,
    ROUND(SUM(sales)::numeric, 0)         AS total_sales,
    ROUND(AVG(is_late) * 100, 1)          AS late_delivery_rate_pct
FROM orders_clean
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 15;
