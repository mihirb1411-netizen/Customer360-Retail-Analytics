-- 02_kpis_revenue.sql
-- Customer360 | Headline KPIs, monthly trend, year-over-year, weekday pattern (SQLite)
-- All revenue here is VALID sales (gross sales minus sales later fully reversed).

-- name: kpi_headline
SELECT ROUND(SUM(LineValue), 2)       AS valid_sales,
       COUNT(DISTINCT Invoice)        AS valid_orders,
       COUNT(DISTINCT CustomerID)     AS identified_customers,
       ROUND(100.0 * SUM(CASE WHEN CustomerID IS NULL THEN LineValue ELSE 0 END) / SUM(LineValue), 2) AS pct_sales_without_customer_id
FROM fact_line;

-- name: order_value_stats
-- Mean and median order value (median = average of the middle row or rows).
SELECT ROUND(AVG(OrderValue), 2) AS mean_order,
       (SELECT ROUND(AVG(OrderValue), 2)
          FROM (SELECT OrderValue,
                       ROW_NUMBER() OVER (ORDER BY OrderValue) AS rn,
                       COUNT(*) OVER () AS cnt
                FROM v_order)
         WHERE rn IN ((cnt + 1) / 2, (cnt + 2) / 2)) AS median_order
FROM v_order;

-- name: monthly_sales
-- Month-over-month change uses LAG over the monthly totals. The last month is partial.
SELECT substr(InvoiceDate, 1, 7)             AS month,
       ROUND(SUM(LineValue), 2)              AS valid_sales,
       COUNT(DISTINCT Invoice)               AS orders,
       COUNT(DISTINCT CustomerID)            AS active_customers,
       ROUND(100.0 * (SUM(LineValue) - LAG(SUM(LineValue)) OVER (ORDER BY substr(InvoiceDate, 1, 7)))
             / LAG(SUM(LineValue)) OVER (ORDER BY substr(InvoiceDate, 1, 7)), 1) AS mom_change_pct
FROM fact_line
GROUP BY substr(InvoiceDate, 1, 7)
ORDER BY month;

-- name: yoy_like_for_like
-- January to November of 2011 against the same months of 2010 (December 2011 is partial).
SELECT ROUND(SUM(CASE WHEN substr(InvoiceDate, 1, 4) = '2010' THEN LineValue END), 0) AS jan_nov_2010,
       ROUND(SUM(CASE WHEN substr(InvoiceDate, 1, 4) = '2011' THEN LineValue END), 0) AS jan_nov_2011,
       ROUND(100.0 * (SUM(CASE WHEN substr(InvoiceDate, 1, 4) = '2011' THEN LineValue END)
                    / SUM(CASE WHEN substr(InvoiceDate, 1, 4) = '2010' THEN LineValue END) - 1), 1) AS change_pct
FROM fact_line
WHERE substr(InvoiceDate, 6, 2) <= '11';

-- name: weekday_pattern
-- strftime('%w'): 0 = Sunday ... 6 = Saturday
SELECT CASE strftime('%w', InvoiceDate) WHEN '0' THEN 'Sun' WHEN '1' THEN 'Mon' WHEN '2' THEN 'Tue' WHEN '3' THEN 'Wed'
                                        WHEN '4' THEN 'Thu' WHEN '5' THEN 'Fri' ELSE 'Sat' END AS weekday,
       COUNT(DISTINCT Invoice)  AS orders,
       ROUND(SUM(LineValue), 0) AS valid_sales
FROM fact_line
GROUP BY strftime('%w', InvoiceDate)
ORDER BY strftime('%w', InvoiceDate);
