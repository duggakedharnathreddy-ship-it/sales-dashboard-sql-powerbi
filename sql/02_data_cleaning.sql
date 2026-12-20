-- ============================================================================
-- 02_data_cleaning.sql
-- Deduplicate, normalize text fields, impute null discounts, and compute revenue
-- ============================================================================

-- 1. Inspect data quality issues in staging
SELECT
    COUNT(*) AS total_raw_rows,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_order_ids,
    SUM(CASE WHEN discount_pct IS NULL THEN 1 ELSE 0 END) AS null_discounts,
    SUM(CASE WHEN region <> TRIM(region) OR product_name <> TRIM(product_name) THEN 1 ELSE 0 END) AS untrimmed_text_rows
FROM staging_retail_sales;

-- 2. Populate clean table with deduplication and standardization
TRUNCATE TABLE retail_sales_clean;

WITH deduplicated AS (
    SELECT
        TRIM(order_id) AS order_id,
        CAST(TRIM(order_date) AS DATE) AS order_date,
        INITCAP(TRIM(region)) AS region,
        INITCAP(TRIM(category)) AS category,
        TRIM(product_name) AS product_name,
        INITCAP(TRIM(customer_segment)) AS customer_segment,
        quantity,
        unit_price,
        COALESCE(discount_pct, 0.00) AS discount_pct,
        ROW_NUMBER() OVER (PARTITION BY TRIM(order_id) ORDER BY order_date) AS rn
    FROM staging_retail_sales
    WHERE order_id IS NOT NULL
      AND quantity > 0
      AND unit_price > 0
)
INSERT INTO retail_sales_clean (
    order_id,
    order_date,
    region,
    category,
    product_name,
    customer_segment,
    quantity,
    unit_price,
    discount_pct,
    gross_revenue,
    discount_amount,
    net_revenue
)
SELECT
    order_id,
    order_date,
    region,
    category,
    product_name,
    customer_segment,
    quantity,
    unit_price,
    discount_pct,
    ROUND(quantity * unit_price, 2) AS gross_revenue,
    ROUND(quantity * unit_price * (discount_pct / 100.0), 2) AS discount_amount,
    ROUND(quantity * unit_price * (1 - discount_pct / 100.0), 2) AS net_revenue
FROM deduplicated
WHERE rn = 1;

-- 3. Create enriched reporting view for Power BI
CREATE OR REPLACE VIEW v_sales_enriched AS
SELECT
    order_id,
    order_date,
    EXTRACT(YEAR FROM order_date)::INTEGER AS order_year,
    EXTRACT(MONTH FROM order_date)::INTEGER AS order_month_num,
    TO_CHAR(order_date, 'YYYY-MM') AS order_year_month,
    TO_CHAR(order_date, 'Mon') AS order_month_name,
    'Q' || EXTRACT(QUARTER FROM order_date)::TEXT AS order_quarter,
    region,
    category,
    product_name,
    customer_segment,
    quantity,
    unit_price,
    discount_pct,
    gross_revenue,
    discount_amount,
    net_revenue
FROM retail_sales_clean;

-- 4. Post-cleaning sanity check
SELECT
    COUNT(*) AS clean_row_count,
    MIN(order_date) AS min_date,
    MAX(order_date) AS max_date,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue
FROM v_sales_enriched;
