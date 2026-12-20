-- ============================================================================
-- 03_sales_analysis_queries.sql
-- Business queries powering the Power BI sales dashboard
-- ============================================================================

-- 1. Executive KPI Summary
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(gross_revenue), 2) AS total_gross_revenue,
    ROUND(SUM(discount_amount), 2) AS total_discount_given,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(AVG(net_revenue), 2) AS avg_order_value
FROM v_sales_enriched;

-- 2. Monthly Revenue Trend & Month-over-Month (MoM) Growth %
WITH monthly AS (
    SELECT
        order_year_month,
        COUNT(DISTINCT order_id) AS orders,
        SUM(quantity) AS units_sold,
        ROUND(SUM(net_revenue), 2) AS net_revenue
    FROM v_sales_enriched
    GROUP BY order_year_month
)
SELECT
    order_year_month,
    orders,
    units_sold,
    net_revenue,
    LAG(net_revenue) OVER (ORDER BY order_year_month) AS prev_month_revenue,
    ROUND(
        100.0 * (net_revenue - LAG(net_revenue) OVER (ORDER BY order_year_month))
        / NULLIF(LAG(net_revenue) OVER (ORDER BY order_year_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly
ORDER BY order_year_month;

-- 3. Top 10 Products by Net Revenue
SELECT
    product_name,
    category,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(100.0 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 2) AS revenue_share_pct
FROM v_sales_enriched
GROUP BY product_name, category
ORDER BY net_revenue DESC
LIMIT 10;

-- 4. Regional Revenue Breakdown & Contribution Share
SELECT
    region,
    COUNT(DISTINCT order_id) AS orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(AVG(net_revenue), 2) AS avg_order_value,
    ROUND(100.0 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 2) AS revenue_share_pct
FROM v_sales_enriched
GROUP BY region
ORDER BY net_revenue DESC;

-- 5. Category & Customer Segment Matrix
SELECT
    category,
    customer_segment,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(AVG(discount_pct), 2) AS avg_discount_pct,
    ROUND(SUM(net_revenue), 2) AS net_revenue
FROM v_sales_enriched
GROUP BY category, customer_segment
ORDER BY category, net_revenue DESC;

-- 6. Top Product in Each Region (Window Function)
WITH regional_products AS (
    SELECT
        region,
        product_name,
        ROUND(SUM(net_revenue), 2) AS net_revenue,
        RANK() OVER (PARTITION BY region ORDER BY SUM(net_revenue) DESC) AS rnk
    FROM v_sales_enriched
    GROUP BY region, product_name
)
SELECT region, product_name, net_revenue
FROM regional_products
WHERE rnk = 1
ORDER BY net_revenue DESC;
