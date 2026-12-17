
SELECT COUNT(DISTINCT order_id)                                   AS orders,
       COUNT(DISTINCT customer_id)                                 AS active_customers,
       SUM(quantity)                                              AS units_sold,
       ROUND(SUM(revenue), 0)                                     AS revenue,
       ROUND(SUM(profit), 0)                                      AS profit,
       ROUND(100.0 * SUM(profit) / SUM(revenue), 1)               AS margin_pct,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)          AS avg_order_value
FROM vw_order_lines
WHERE status = 'Delivered';

-- name: kpi_by_year
-- Year-over-year comparison of the headline KPIs
SELECT strftime('%Y', order_date)                                 AS year,
       COUNT(DISTINCT order_id)                                   AS orders,
       COUNT(DISTINCT customer_id)                                AS active_customers,
       ROUND(SUM(revenue), 0)                                     AS revenue,
       ROUND(SUM(profit), 0)                                      AS profit,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)          AS avg_order_value
FROM vw_order_lines
WHERE status = 'Delivered'
GROUP BY year
ORDER BY year;

WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month,
           SUM(revenue)                  AS revenue,
           SUM(profit)                   AS profit,
           COUNT(DISTINCT order_id)      AS orders
    FROM vw_order_lines
    WHERE status = 'Delivered'
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 0)                                                       AS revenue,
       ROUND(profit, 0)                                                        AS profit,
       orders,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1)                          AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (PARTITION BY substr(month, 1, 4)
                                ORDER BY month), 0)                            AS ytd_revenue
FROM monthly
ORDER BY month;

WITH cat AS (
    SELECT p.category,
           SUM(CASE WHEN strftime('%Y', l.order_date) = '2024' THEN l.revenue END) AS rev_2024,
           SUM(CASE WHEN strftime('%Y', l.order_date) = '2025' THEN l.revenue END) AS rev_2025,
           SUM(l.revenue) AS revenue,
           SUM(l.profit)  AS profit
    FROM vw_order_lines l
    JOIN products p ON p.product_id = l.product_id
    WHERE l.status = 'Delivered'
    GROUP BY p.category
)
SELECT category,
       ROUND(rev_2024, 0)                                  AS revenue_2024,
       ROUND(rev_2025, 0)                                  AS revenue_2025,
       ROUND(100.0 * (rev_2025 - rev_2024) / rev_2024, 1)  AS yoy_growth_pct,
       ROUND(100.0 * profit / revenue, 1)                  AS margin_pct,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)    AS revenue_share_pct
FROM cat
ORDER BY revenue DESC;


SELECT c.region,
       COUNT(DISTINCT l.order_id)                                   AS orders,
       COUNT(DISTINCT l.customer_id)                                AS customers,
       ROUND(SUM(l.revenue), 0)                                     AS revenue,
       ROUND(SUM(l.profit), 0)                                      AS profit,
       ROUND(SUM(l.revenue) / COUNT(DISTINCT l.order_id), 2)        AS avg_order_value,
       ROUND(100.0 * SUM(l.revenue) / SUM(SUM(l.revenue)) OVER (), 1) AS revenue_share_pct
FROM vw_order_lines l
JOIN customers c ON c.customer_id = l.customer_id
WHERE l.status = 'Delivered'
GROUP BY c.region
ORDER BY revenue DESC;


SELECT RANK() OVER (ORDER BY SUM(l.revenue) DESC) AS rnk,
       p.product_name,
       p.category,
       SUM(l.quantity)                            AS units,
       ROUND(SUM(l.revenue), 0)                   AS revenue,
       ROUND(SUM(l.profit), 0)                    AS profit
FROM vw_order_lines l
JOIN products p ON p.product_id = l.product_id
WHERE l.status = 'Delivered'
GROUP BY p.product_id
ORDER BY rnk
LIMIT 10;


WITH ranked AS (
    SELECT p.category,
           p.product_name,
           ROUND(SUM(l.revenue), 0) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(l.revenue) DESC) AS rn
    FROM vw_order_lines l
    JOIN products p ON p.product_id = l.product_id
    WHERE l.status = 'Delivered'
    GROUP BY p.product_id
)
SELECT category, rn AS rank_in_category, product_name, revenue
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;

SELECT payment_method,
       COUNT(*)                                                           AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                 AS order_share_pct,
       ROUND(100.0 * SUM(status = 'Cancelled') / COUNT(*), 1)             AS cancel_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY orders DESC;


SELECT c.region,
       COUNT(*)                                                                    AS shipped_orders,
       ROUND(AVG(julianday(o.delivery_date) - julianday(o.order_date)), 1)         AS avg_delivery_days,
       ROUND(100.0 * SUM(julianday(o.delivery_date) - julianday(o.order_date) <= 3)
             / COUNT(*), 1)                                                        AS on_time_pct
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.delivery_date IS NOT NULL
GROUP BY c.region
ORDER BY avg_delivery_days;

SELECT p.category,
       ROUND(SUM(CASE WHEN l.status = 'Returned' THEN l.revenue ELSE 0 END), 0) AS returned_revenue,
       ROUND(100.0 * SUM(CASE WHEN l.status = 'Returned' THEN l.revenue ELSE 0 END)
             / SUM(l.revenue), 1)                                              AS return_rate_pct
FROM vw_order_lines l
JOIN products p ON p.product_id = l.product_id
WHERE l.status IN ('Delivered', 'Returned')
GROUP BY p.category
ORDER BY return_rate_pct DESC;


WITH first_order AS (
    SELECT customer_id, MIN(order_date) AS first_date
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
),
monthly AS (
    SELECT DISTINCT strftime('%Y-%m', o.order_date) AS month,
           o.customer_id,
           strftime('%Y-%m', f.first_date)          AS first_month
    FROM orders o
    JOIN first_order f ON f.customer_id = o.customer_id
    WHERE o.status = 'Delivered'
)
SELECT month,
       SUM(month = first_month)  AS new_customers,
       SUM(month <> first_month) AS returning_customers
FROM monthly
GROUP BY month
ORDER BY month;


WITH cust AS (
    SELECT c.customer_id,
           c.customer_name,
           c.region,
           COUNT(DISTINCT l.order_id) AS orders,
           SUM(l.revenue)             AS revenue,
           MIN(l.order_date)          AS first_order,
           MAX(l.order_date)          AS last_order
    FROM vw_order_lines l
    JOIN customers c ON c.customer_id = l.customer_id
    WHERE l.status = 'Delivered'
    GROUP BY c.customer_id
)
SELECT RANK() OVER (ORDER BY revenue DESC) AS rnk,
       customer_name, region, orders,
       ROUND(revenue, 0) AS revenue,
       first_order, last_order
FROM cust
ORDER BY rnk
LIMIT 10;

WITH cust AS (
    SELECT customer_id, SUM(revenue) AS revenue
    FROM vw_order_lines
    WHERE status = 'Delivered'
    GROUP BY customer_id
),
q AS (
    SELECT revenue, NTILE(5) OVER (ORDER BY revenue DESC) AS quintile
    FROM cust
)
SELECT 'Top ' || (quintile * 20) || '%'                       AS customer_group,
       COUNT(*)                                               AS customers,
       ROUND(SUM(revenue), 0)                                 AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct
FROM q
GROUP BY quintile
ORDER BY quintile;


SELECT CAST(strftime('%w', order_date) AS INTEGER)                   AS weekday_num,
       CASE strftime('%w', order_date)
            WHEN '0' THEN 'Sun' WHEN '1' THEN 'Mon' WHEN '2' THEN 'Tue'
            WHEN '3' THEN 'Wed' WHEN '4' THEN 'Thu' WHEN '5' THEN 'Fri'
            ELSE 'Sat' END                                           AS weekday,
       COUNT(DISTINCT order_id)                                      AS orders,
       ROUND(SUM(revenue), 0)                                        AS revenue
FROM vw_order_lines
WHERE status = 'Delivered'
GROUP BY weekday_num
ORDER BY weekday_num;


SELECT c.acquisition_channel,
       COUNT(DISTINCT c.customer_id)                                       AS buying_customers,
       ROUND(SUM(l.revenue) / COUNT(DISTINCT c.customer_id), 2)            AS revenue_per_customer,
       ROUND(1.0 * COUNT(DISTINCT l.order_id) / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer
FROM vw_order_lines l
JOIN customers c ON c.customer_id = l.customer_id
WHERE l.status = 'Delivered'
GROUP BY c.acquisition_channel
ORDER BY revenue_per_customer DESC;


WITH ref AS (
    SELECT julianday(MAX(order_date)) + 1 AS ref_day FROM orders
),
cust AS (
    SELECT l.customer_id,
           CAST((SELECT ref_day FROM ref) - julianday(MAX(l.order_date)) AS INTEGER) AS recency_days,
           COUNT(DISTINCT l.order_id) AS frequency,
           ROUND(SUM(l.revenue), 2)   AS monetary
    FROM vw_order_lines l
    WHERE l.status = 'Delivered'
    GROUP BY l.customer_id
)
SELECT customer_id, recency_days, frequency, monetary,
       NTILE(5) OVER (ORDER BY recency_days DESC)          AS r_score,
       NTILE(5) OVER (ORDER BY frequency, monetary)        AS f_score,
       NTILE(5) OVER (ORDER BY monetary)                   AS m_score
FROM cust;


WITH first_order AS (
    SELECT customer_id, MIN(order_date) AS first_date
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT DISTINCT o.customer_id,
       strftime('%Y-%m', f.first_date) AS cohort_month,
       strftime('%Y-%m', o.order_date) AS order_month
FROM orders o
JOIN first_order f ON f.customer_id = o.customer_id
WHERE o.status = 'Delivered';
