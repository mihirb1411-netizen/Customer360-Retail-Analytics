-- 04_cohort_retention.sql
-- Customer360 | Monthly cohort retention and time to second order (SQLite)
-- Retention in month k = customers of a cohort active k months after their first purchase / cohort size.
-- The December 2009 cohort contains customers who bought before the data starts, so pooled retention leaves it out.
-- The partial last month is excluded from every retention cell.

-- name: retention_long
WITH prm  AS (SELECT partial_mi - 1 AS last_full FROM v_param),
sizes AS (SELECT cohort_mi, COUNT(*) AS cohort_size FROM v_cohort GROUP BY cohort_mi),
act   AS (SELECT h.cohort_mi, m.mi - h.cohort_mi AS k, COUNT(*) AS active
          FROM v_customer_month m JOIN v_cohort h ON h.CustomerID = m.CustomerID
          WHERE m.mi <= (SELECT last_full FROM prm)
          GROUP BY h.cohort_mi, m.mi - h.cohort_mi)
SELECT printf('%04d-%02d', (s.cohort_mi - 1) / 12, (s.cohort_mi - 1) % 12 + 1) AS cohort,
       s.cohort_size, a.k, a.active,
       ROUND(100.0 * a.active / s.cohort_size, 1) AS retention_pct
FROM act a JOIN sizes s ON s.cohort_mi = a.cohort_mi
WHERE s.cohort_mi <= (SELECT last_full FROM prm)
ORDER BY s.cohort_mi, a.k;

-- name: retention_pooled
WITH RECURSIVE ks(k) AS (SELECT 0 UNION ALL SELECT k + 1 FROM ks WHERE k < 22),
prm   AS (SELECT partial_mi - 1 AS last_full, (SELECT MIN(cohort_mi) FROM v_cohort) AS first_mi FROM v_param),
sizes AS (SELECT cohort_mi, COUNT(*) AS cohort_size FROM v_cohort GROUP BY cohort_mi),
act   AS (SELECT h.cohort_mi, m.mi - h.cohort_mi AS k, COUNT(*) AS active
          FROM v_customer_month m JOIN v_cohort h ON h.CustomerID = m.CustomerID
          WHERE m.mi <= (SELECT last_full FROM prm)
          GROUP BY h.cohort_mi, m.mi - h.cohort_mi)
SELECT ks.k,
       ROUND(100.0 * (SELECT SUM(active) FROM act WHERE act.k = ks.k AND act.cohort_mi > (SELECT first_mi FROM prm))
             / (SELECT SUM(cohort_size) FROM sizes WHERE cohort_mi > (SELECT first_mi FROM prm)
                                                      AND cohort_mi + ks.k <= (SELECT last_full FROM prm)), 1) AS pooled_retention_pct,
       (SELECT COUNT(*) FROM sizes WHERE cohort_mi > (SELECT first_mi FROM prm)
                                    AND cohort_mi + ks.k <= (SELECT last_full FROM prm)) AS cohorts_included
FROM ks
WHERE (SELECT COUNT(*) FROM sizes WHERE cohort_mi > (SELECT first_mi FROM prm)
                                    AND cohort_mi + ks.k <= (SELECT last_full FROM prm)) > 0
ORDER BY ks.k;

-- name: second_order_window
-- Share of customers placing a second order within N days of the first, among customers whose first order is at least N days before the snapshot.
WITH o AS (SELECT CustomerID, Invoice, MIN(InvoiceDate) AS d, MIN(InvoiceTs) AS ts
           FROM fact_line WHERE CustomerID IS NOT NULL GROUP BY CustomerID, Invoice),
r AS (SELECT CustomerID, d, ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY ts, Invoice) AS rn FROM o),
f AS (SELECT CustomerID, d AS d1 FROM r WHERE rn = 1),
s AS (SELECT CustomerID, d AS d2 FROM r WHERE rn = 2)
SELECT w.days_window,
       COUNT(*) AS eligible_customers,
       SUM(CASE WHEN s.d2 IS NOT NULL AND julianday(s.d2) - julianday(f.d1) <= w.days_window THEN 1 ELSE 0 END) AS placed_second_order,
       ROUND(100.0 * SUM(CASE WHEN s.d2 IS NOT NULL AND julianday(s.d2) - julianday(f.d1) <= w.days_window THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct
FROM f
LEFT JOIN s ON s.CustomerID = f.CustomerID
CROSS JOIN (SELECT 30 AS days_window UNION ALL SELECT 90 UNION ALL SELECT 365) w
WHERE julianday((SELECT snapshot_date FROM v_param)) - julianday(f.d1) >= w.days_window
GROUP BY w.days_window
ORDER BY w.days_window;

-- name: second_order_median_days
WITH o AS (SELECT CustomerID, Invoice, MIN(InvoiceDate) AS d, MIN(InvoiceTs) AS ts
           FROM fact_line WHERE CustomerID IS NOT NULL GROUP BY CustomerID, Invoice),
r AS (SELECT CustomerID, d, ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY ts, Invoice) AS rn FROM o),
g AS (SELECT a.CustomerID, CAST(julianday(b.d) - julianday(a.d) AS INTEGER) AS days
      FROM r a JOIN r b ON b.CustomerID = a.CustomerID AND a.rn = 1 AND b.rn = 2),
m AS (SELECT days, ROW_NUMBER() OVER (ORDER BY days) AS rn, COUNT(*) OVER () AS cnt FROM g)
SELECT COUNT(*) AS repeat_customers, ROUND(AVG(days), 1) AS mean_days,
       (SELECT AVG(days) FROM m WHERE rn IN ((cnt + 1) / 2, (cnt + 2) / 2)) AS median_days
FROM g;
