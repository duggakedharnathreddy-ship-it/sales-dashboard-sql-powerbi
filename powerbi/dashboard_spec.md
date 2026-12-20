# Power BI Dashboard Specification

## 1. Data Model

- **Fact table:** `v_sales_enriched` (imported from PostgreSQL or exported CSV).
- **Date table:** Create a dedicated calendar table `DimDate` spanning `2025-01-01` to `2025-12-31`:
  ```dax
  DimDate =
  ADDCOLUMNS (
      CALENDAR ( DATE ( 2025, 1, 1 ), DATE ( 2025, 12, 31 ) ),
      "Year", YEAR ( [Date] ),
      "MonthNum", MONTH ( [Date] ),
      "MonthName", FORMAT ( [Date], "MMM" ),
      "Quarter", "Q" & FORMAT ( [Date], "Q" ),
      "YearMonth", FORMAT ( [Date], "YYYY-MM" )
  )
  ```
- **Relationship:** `DimDate[Date]` (1) → `v_sales_enriched[order_date]` (*), single cross-filter direction.
- **Sort order:** Sort `DimDate[MonthName]` by `DimDate[MonthNum]`.

## 2. Page Layout (16:9 Canvas — 1280×720)

| Zone | Visual Type | Fields / Measures | Purpose |
| --- | --- | --- | --- |
| Header | Title banner + Slicers | `Region`, `Category`, `Quarter`, `Customer Segment` | Interactive cross-filtering |
| KPI Row | 4 Card visuals | `Total Net Revenue`, `Total Orders`, `Avg Order Value`, `MoM Revenue Growth %` | Executive snapshot |
| Main Left | Line & Clustered Column Chart | X: `MonthName`, Col: `Total Net Revenue`, Line: `MoM Revenue Growth %` | Monthly revenue trend |
| Main Right | Clustered Bar Chart | Y: `product_name`, X: `Total Net Revenue` (Top 10 filter) | Top-selling products |
| Bottom Left | Donut / Bar Chart | `region` vs `Total Net Revenue`, tooltip `Regional Revenue Share %` | Regional contribution |
| Bottom Right | Matrix Table | Rows: `category`, Cols: `customer_segment`, Vals: `Total Net Revenue`, `Effective Discount Rate %` | Segment & discount analysis |

## 3. Recommended Styling

- Primary accent: `#1D4ED8` (Royal Blue)
- Secondary accent: `#0EA5E9` (Sky Blue)
- Positive / Negative variance: `#16A34A` / `#DC2626`
- Canvas background: `#F8FAFC`, visual cards: `#FFFFFF` with subtle border `#E2E8F0`
