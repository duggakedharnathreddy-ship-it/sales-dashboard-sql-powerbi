# Sales Dashboard using SQL and Power BI

End-to-end retail sales analytics workflow combining **SQL data cleaning and exploratory querying** with an **interactive Power BI dashboard specification and DAX measures** covering monthly revenue, top products, and regional trends.

> **Note:** This repository contains the sample retail dataset, PostgreSQL-compatible SQL schema/cleaning/analysis scripts, DAX measures, and dashboard design specification. To save a native `.pbix` file, load the cleaned `v_sales_enriched` view (or exported CSV) into Power BI Desktop and follow `powerbi/dashboard_spec.md`.

## Key KPIs & Visuals

- **Monthly Revenue & MoM Growth** — line/column trend chart across all 12 months.
- **Top Products** — ranked horizontal bar chart by net revenue and units sold.
- **Regional Performance** — revenue, order count, and share `%` across North, South, East, and West regions.
- **Category & Discount Impact** — breakdown of average order value, units, and discount rates across product categories.

## Sample Dataset

- [`data/retail_sales_raw.csv`](data/retail_sales_raw.csv) contains **183 synthetic retail order lines** (180 unique orders across 2025 plus 3 deliberate duplicate rows, whitespace/casing inconsistencies, and missing discount values) so the data cleaning script can be verified end-to-end.

## Repository Structure

```text
sales-dashboard-sql-powerbi/
├── data/
│   └── retail_sales_raw.csv          # Raw synthetic dataset (183 rows) with intentional edge cases
├── sql/
│   ├── 01_schema_and_load.sql        # Staging & clean table DDL + load instructions
│   ├── 02_data_cleaning.sql          # Deduplication, trimming, casing, null handling, view creation
│   └── 03_sales_analysis_queries.sql # Monthly revenue, top products, regional & segment queries
├── powerbi/
│   ├── dax_measures.dax              # Ready-to-paste DAX KPIs and time-intelligence measures
│   └── dashboard_spec.md             # Data model, layout blueprint, slicers, and formatting guide
├── .gitignore
└── README.md
```

## Quick Start

1. **Create schema & load raw data** (PostgreSQL example):
   ```sql
   \i sql/01_schema_and_load.sql
   \copy staging_retail_sales FROM 'data/retail_sales_raw.csv' WITH (FORMAT csv, HEADER true);
   ```
2. **Clean and validate the dataset:**
   ```sql
   \i sql/02_data_cleaning.sql
   ```
3. **Run business queries:**
   ```sql
   \i sql/03_sales_analysis_queries.sql
   ```
4. **Build the dashboard in Power BI Desktop:**
   - Connect to the database view `v_sales_enriched` (or export it as CSV).
   - Add the measures from [`powerbi/dax_measures.dax`](powerbi/dax_measures.dax).
   - Arrange visuals using [`powerbi/dashboard_spec.md`](powerbi/dashboard_spec.md).

## Author

**D. Kedharnath Reddy** — B.Tech ECE, Saveetha Institute of Medical and Technical Sciences, Chennai
- GitHub: [@duggakedharnathreddy-ship-it](https://github.com/duggakedharnathreddy-ship-it)
- LinkedIn: [kedarnadh-reddy-3b8ba0254](https://www.linkedin.com/in/kedarnadh-reddy-3b8ba0254)
