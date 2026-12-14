-- 05_products_geography.sql
-- Customer360 | Top products, product concentration, country view, products bought together (SQLite)

-- name: top_products
SELECT f.StockCode, p.Description,
       ROUND(SUM(f.LineValue), 0)     AS revenue,
       COUNT(DISTINCT f.Invoice)      AS orders,
       SUM(f.Quantity)                AS units
FROM fact_line f LEFT JOIN dim_product p ON p.StockCode = f.StockCode
GROUP BY f.StockCode, p.Description
ORDER BY SUM(f.LineValue) DESC
LIMIT 10;

-- name: product_concentration
-- How many products make up 50% and 80% of valid sales?
WITH p AS (SELECT StockCode, SUM(LineValue) AS rev FROM fact_line GROUP BY StockCode),
c AS (SELECT rev, SUM(rev) OVER (ORDER BY rev DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / SUM(rev) OVER () AS cum FROM p)
SELECT COUNT(*) AS products,
       SUM(CASE WHEN cum < 0.5 THEN 1 ELSE 0 END) + 1 AS products_for_50pct,
       SUM(CASE WHEN cum < 0.8 THEN 1 ELSE 0 END) + 1 AS products_for_80pct
FROM c;

-- name: country_summary
SELECT Country,
       ROUND(SUM(LineValue), 0)                AS valid_sales,
       ROUND(100.0 * SUM(LineValue) / SUM(SUM(LineValue)) OVER (), 1) AS pct_of_sales,
       COUNT(DISTINCT Invoice)                 AS orders,
       COUNT(DISTINCT CustomerID)              AS customers
FROM fact_line
GROUP BY Country
ORDER BY SUM(LineValue) DESC
LIMIT 12;

-- name: products_bought_together
-- Among the 30 most frequently ordered products. Lift = pair frequency / (frequency A x frequency B / orders).
WITH top AS (SELECT StockCode FROM fact_line GROUP BY StockCode ORDER BY COUNT(DISTINCT Invoice) DESC LIMIT 30),
inv AS (SELECT DISTINCT Invoice, StockCode FROM fact_line WHERE StockCode IN (SELECT StockCode FROM top)),
cnt AS (SELECT StockCode, COUNT(*) AS n FROM inv GROUP BY StockCode),
tot AS (SELECT COUNT(DISTINCT Invoice) AS N FROM fact_line)
SELECT a.StockCode AS product_a, b.StockCode AS product_b,
       COUNT(*) AS orders_together,
       ROUND(1.0 * COUNT(*) * (SELECT N FROM tot) / (ca.n * cb.n), 2) AS lift
FROM inv a
JOIN inv b ON b.Invoice = a.Invoice AND a.StockCode < b.StockCode
JOIN cnt ca ON ca.StockCode = a.StockCode
JOIN cnt cb ON cb.StockCode = b.StockCode
GROUP BY a.StockCode, b.StockCode
HAVING COUNT(*) >= 20
ORDER BY lift DESC
LIMIT 10;
