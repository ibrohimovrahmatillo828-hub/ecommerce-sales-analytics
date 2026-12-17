🌐 **English** | [O'zbekcha](README.uz.md)

# E-commerce Sales & Customer Analytics

End-to-end analytics project for an online store selling across the 14 regions of Uzbekistan (Jan 2024 – Dec 2025):
**SQL** for data modelling and business queries, **Python / Jupyter** for analysis, RFM segmentation and cohort retention,
and an interactive **Power BI** dashboard.

`SQL (SQLite)` · `Python` · `pandas` · `NumPy` · `Matplotlib` · `Jupyter` · `Power BI` · `DAX`

📄 **[View the full dashboard as PDF](powerbi/Ecommerce_Dashboard.pdf)** (2 pages, opens in the browser) · 📊 [Power BI file (.pbix)](powerbi/Ecommerce_Dashboard.pbix)

![Dashboard - Sales Overview](images/dashboard_overview.png)

![Dashboard - Customers & Operations](images/dashboard_customers.png)

---

## Business questions

1. How big is the business and how fast is it growing?
2. When do customers buy (seasonality, weekdays)?
3. Which categories, products and regions drive revenue and profit?
4. How well do operations work: delivery time, cancellations, returns?
5. Who are the most valuable customers, do they come back, and which channels bring them?

## Dataset

Synthetic but realistic data generated in `notebooks/01_data_generation.ipynb` (fixed random seed, fully reproducible):

| Table | Rows | Description |
|---|---:|---|
| customers | 4,000 | region, city, gender, age, acquisition channel, signup date |
| products | 80 | 6 categories, 22 subcategories, price and unit cost |
| orders | 30,000 | order/delivery date, status, payment method, shipping cost |
| order_items | 49,626 | product, quantity, price, discount |

Built-in patterns: year-over-year growth, Navruz / Black Friday / New Year seasonality, a long tail of loyal customers,
distance-based delivery times and higher cancellations for cash-on-delivery.

## Project structure

```
ecommerce-sales-analytics/
├── sql/
│   ├── 01_schema.sql               # tables, constraints, indexes, vw_order_lines view
│   └── 02_analysis.sql             # 17 named business queries (CTEs, window functions)
├── notebooks/
│   ├── 01_data_generation.ipynb    # generate data, build SQLite DB, data quality checks
│   ├── 02_sql_sales_analysis.ipynb # run SQL queries + charts
│   └── 03_customer_analytics_rfm_cohort.ipynb  # RFM, cohort retention, Power BI export
├── data/raw/                       # source CSVs
├── powerbi/
│   ├── data/                       # star schema for Power BI (fact + dimensions)
│   ├── DAX_measures.md             # data model, relationships, DAX measures
│   ├── ecommerce_theme.json        # custom report theme (colours, fonts, card style)
│   ├── icons/                      # KPI card icons
│   ├── Ecommerce_Dashboard.pbix    # Power BI report
│   └── Ecommerce_Dashboard.pdf     # PDF export of the report
└── images/                         # charts and dashboard screenshots
```

## SQL techniques used

- Normalised schema with primary/foreign keys, `CHECK` and `UNIQUE` constraints, indexes
- Reusable view (`vw_order_lines`) that computes revenue, cost and profit once
- CTEs, conditional aggregation (`CASE WHEN`), date functions
- Window functions: `LAG` (MoM growth), running totals (`SUM() OVER`), `RANK`, `ROW_NUMBER() OVER (PARTITION BY)`, `NTILE`
- Data quality checks: orphan keys, impossible dates, status consistency

## Key insights

| | |
|---|---|
| **Revenue** | **$5.48M**, profit **$1.70M** (31.0% margin), 27,035 delivered orders, AOV **$203** |
| **Growth** | 2025 vs 2024: revenue **+34.9%**, profit **+53.9%**, active customers **+64%** |
| **Seasonality** | November (Black Friday) is the peak month: revenue **+77% MoM** in 2025; June–July are the weakest |
| **Category mix** | Electronics is **50% of revenue** but only a **17% margin**; Beauty & Health earns **55%** and Fashion **49%** |
| **Regions** | Tashkent City alone brings **30%** of revenue |
| **Delivery** | Tashkent City: 1.8 days avg, 95% on time. Karakalpakstan, Khorezm and Surkhandarya: 5.8–6.8 days, 0% within 3 days |
| **Payments** | Cash-on-delivery orders are cancelled **3× more often** (7.8% vs ~2.5%) |
| **Customers** | Top 20% of customers generate **58%** of revenue. Referral customers spend **56% more** than Google Ads customers |
| **RFM** | *Champions* are 22% of customers and 49% of revenue. *At Risk* (18% of customers, ~20% of revenue) is the main churn threat |
| **Retention** | About **36%** of new customers buy again in the following month |

## Analysis charts (Python)

| Monthly revenue trend | Revenue by category |
|---|---|
| ![Monthly trend](images/monthly_trend.png) | ![Category](images/category.png) |
| **Revenue by region** | **New vs returning customers** |
| ![Regions](images/regions.png) | ![New vs returning](images/new_vs_returning.png) |
| **RFM segments** | **Cohort retention** |
| ![RFM segments](images/rfm_segments.png) | ![Cohort retention](images/cohort_retention.png) |

## Recommendations

1. **Grow high-margin categories.** Cross-sell Beauty and Fashion to Electronics buyers to lift the overall margin.
2. **Win back *At Risk* customers.** Run a targeted campaign for this segment, which holds about 20% of revenue.
3. **Reduce cash-on-delivery cancellations.** Offer a small discount for prepaid card or wallet payments.
4. **Improve delivery to remote regions.** Open a regional pickup hub (for example in Urgench or Nukus) for the regions that wait 6+ days.
5. **Invest in referral marketing.** Referral customers have the highest lifetime value.
6. **Prepare stock and logistics for November.** The Black Friday peak nearly doubles order volume.

## How to run

```bash
pip install pandas numpy matplotlib jupyter
cd notebooks
jupyter notebook    # run 01 → 02 → 03 in order
```

Notebook 01 creates `data/ecommerce.db`, and notebook 03 writes the Power BI tables to `powerbi/data/`.
Open `powerbi/Ecommerce_Dashboard.pbix` in Power BI Desktop. If the CSV paths differ on your machine, update them under
*Transform data → Data source settings*.
