-- ============================================================================
-- 01_schema_and_load.sql
-- Retail Sales Dashboard - Staging and Clean Schema (PostgreSQL syntax)
-- ============================================================================

DROP VIEW IF EXISTS v_sales_enriched;
DROP TABLE IF EXISTS retail_sales_clean;
DROP TABLE IF EXISTS staging_retail_sales;

-- Staging table mirrors raw CSV columns as text where dirty data may exist
CREATE TABLE staging_retail_sales (
    order_id         VARCHAR(30),
    order_date       VARCHAR(20),
    region           VARCHAR(50),
    category         VARCHAR(80),
    product_name     VARCHAR(120),
    customer_segment VARCHAR(50),
    quantity         INTEGER,
    unit_price       NUMERIC(12, 2),
    discount_pct     NUMERIC(5, 2)
);

-- Clean analytical table with strict constraints
CREATE TABLE retail_sales_clean (
    order_id         VARCHAR(30)    PRIMARY KEY,
    order_date       DATE           NOT NULL,
    region           VARCHAR(50)    NOT NULL,
    category         VARCHAR(80)    NOT NULL,
    product_name     VARCHAR(120)   NOT NULL,
    customer_segment VARCHAR(50)    NOT NULL,
    quantity         INTEGER        NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(12, 2) NOT NULL CHECK (unit_price > 0),
    discount_pct     NUMERIC(5, 2)  NOT NULL DEFAULT 0 CHECK (discount_pct >= 0 AND discount_pct <= 100),
    gross_revenue    NUMERIC(14, 2) NOT NULL,
    discount_amount  NUMERIC(14, 2) NOT NULL,
    net_revenue      NUMERIC(14, 2) NOT NULL
);

-- Load command (run inside psql):
-- \copy staging_retail_sales FROM 'data/retail_sales_raw.csv' WITH (FORMAT csv, HEADER true);
