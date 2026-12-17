# Power BI: data model and DAX measures

## Tables (`powerbi/data/`)

| Table | Grain | Key |
|---|---|---|
| `fact_sales` | one row per order line | `order_item_id` |
| `dim_customer` | one row per customer, with RFM segment | `customer_id` |
| `dim_product` | one row per product | `product_id` |
| `dim_date` | one row per day, 2024-01-01 … 2025-12-31 | `date` |
| `cohort_retention` | cohort month × months since first purchase | – (standalone) |

## Relationships (all many-to-one, single direction)

```
fact_sales[customer_id] → dim_customer[customer_id]
fact_sales[product_id]  → dim_product[product_id]
fact_sales[order_date]  → dim_date[date]
```

`dim_date` is marked as the date table (Table tools → Mark as date table → `date`).
Sort `dim_date[month_name]` by `month_num` and `dim_date[weekday_name]` by `weekday_num`.

## Measures (table `fact_sales`)

Revenue counts **Delivered** orders only. Cancelled orders never shipped and returned orders were refunded.

```DAX
Total Revenue = CALCULATE ( SUM ( fact_sales[revenue] ), fact_sales[status] = "Delivered" )

Total Profit = CALCULATE ( SUM ( fact_sales[profit] ), fact_sales[status] = "Delivered" )

Profit Margin % = DIVIDE ( [Total Profit], [Total Revenue] )

Orders = CALCULATE ( DISTINCTCOUNT ( fact_sales[order_id] ), fact_sales[status] = "Delivered" )

Active Customers = CALCULATE ( DISTINCTCOUNT ( fact_sales[customer_id] ), fact_sales[status] = "Delivered" )

Units Sold = CALCULATE ( SUM ( fact_sales[quantity] ), fact_sales[status] = "Delivered" )

Avg Order Value = DIVIDE ( [Total Revenue], [Orders] )

Revenue LY = CALCULATE ( [Total Revenue], SAMEPERIODLASTYEAR ( dim_date[date] ) )

-- Compares the latest selected year with the year before (avoids a misleading 2024+2025 vs 2024 result)
Revenue YoY % =
VAR CurYear = MAX ( dim_date[year] )
VAR Cur  = CALCULATE ( [Total Revenue], dim_date[year] = CurYear )
VAR Prev = CALCULATE ( [Total Revenue], dim_date[year] = CurYear - 1 )
RETURN DIVIDE ( Cur - Prev, Prev )   -- format: +0.0%;-0.0%;0.0%

Return Rate % =
DIVIDE (
    CALCULATE ( SUM ( fact_sales[revenue] ), fact_sales[status] = "Returned" ),
    CALCULATE ( SUM ( fact_sales[revenue] ), fact_sales[status] IN { "Delivered", "Returned" } )
)

Cancel Rate % =
DIVIDE (
    CALCULATE ( DISTINCTCOUNT ( fact_sales[order_id] ), fact_sales[status] = "Cancelled" ),
    DISTINCTCOUNT ( fact_sales[order_id] )
)

Avg Delivery Days =
AVERAGEX (
    SUMMARIZE ( FILTER ( fact_sales, NOT ISBLANK ( fact_sales[delivery_days] ) ),
                fact_sales[order_id], fact_sales[delivery_days] ),
    fact_sales[delivery_days]
)
```

Formats: currency `$#,0` for revenue/profit/AOV, percentage with 1 decimal for the `%` measures.

## Dashboard layout

**Page 1: Sales Overview**
- Slicers: Year, Category, Region
- KPI cards: Total Revenue, Total Profit, Profit Margin %, Orders, Avg Order Value, Revenue YoY %
- Line chart: Total Revenue and Total Profit by `dim_date[year_month]`
- Bar chart: Total Revenue by `dim_product[category]`
- Bar chart: Total Revenue by `dim_customer[region]`
- Donut: Orders by `fact_sales[payment_method]`
- Table: top products (`product_name`, Units Sold, Total Revenue, Profit Margin %)

**Page 2: Customers & Operations**
- KPI cards: Active Customers, Return Rate %, Cancel Rate %, Avg Delivery Days
- Bar chart: Active Customers and Total Revenue by `dim_customer[segment]` (RFM)
- Bar chart: Total Revenue by `dim_customer[acquisition_channel]`
- Column chart: Avg Delivery Days by region
- Matrix: `cohort_retention` with `cohort_month` as rows, `month_index` as columns and `retention_pct` as values, with a background-colour scale


## Theme

Import `powerbi/ecommerce_theme.json` (Design → Import theme): navy `#1F4E79`, orange `#F28C28`, teal `#2BA3A8`, light page background `#EEF3F8`, rounded white cards.
