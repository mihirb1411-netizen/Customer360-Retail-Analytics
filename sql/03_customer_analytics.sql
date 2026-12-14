-- 03_customer_analytics.sql
-- Customer360 | RFM scoring, segments, revenue concentration, inactivity tiers (SQLite)
-- RFM rebuilt in SQL to match the Python method: percentile-rank scores (ties share a score), FM = ceil((F+M)/2), ten ordered rules.

-- name: create_rfm_view
CREATE VIEW IF NOT EXISTS v_rfm AS
WITH base AS (
    SELECT f.CustomerID,
           CAST(julianday((SELECT snapshot_date FROM v_param)) - julianday(substr(MAX(f.InvoiceTs), 1, 10)) AS INTEGER) AS Recency,
           COUNT(DISTINCT f.Invoice) AS Frequency,
           c.NetRevenue              AS Monetary,
           c.Country                 AS Country
    FROM fact_line f
    JOIN dim_customer c ON c.CustomerID = f.CustomerID
    GROUP BY f.CustomerID
),
ranked AS (
    SELECT *,
           COUNT(*) OVER () AS n,
           -- average rank for ties: RANK + (ties - 1) / 2. Recency: fewer days = higher rank.
           RANK() OVER (ORDER BY Recency DESC)  + (COUNT(*) OVER (PARTITION BY Recency)   - 1) / 2.0 AS r_rank,
           RANK() OVER (ORDER BY Frequency)     + (COUNT(*) OVER (PARTITION BY Frequency) - 1) / 2.0 AS f_rank,
           RANK() OVER (ORDER BY Monetary)      + (COUNT(*) OVER (PARTITION BY Monetary)  - 1) / 2.0 AS m_rank
    FROM base
),
raw AS (
    SELECT *, (r_rank / n) * 5 AS r_x, (f_rank / n) * 5 AS f_x, (m_rank / n) * 5 AS m_x FROM ranked
),
scored AS (
    -- ceiling of x, clipped to 1..5
    SELECT CustomerID, Country, Recency, Frequency, Monetary,
           MAX(1, MIN(5, CAST(r_x AS INTEGER) + (r_x > CAST(r_x AS INTEGER)))) AS R,
           MAX(1, MIN(5, CAST(f_x AS INTEGER) + (f_x > CAST(f_x AS INTEGER)))) AS F,
           MAX(1, MIN(5, CAST(m_x AS INTEGER) + (m_x > CAST(m_x AS INTEGER)))) AS M
    FROM raw
),
fm AS (SELECT *, (F + M + 1) / 2 AS FM FROM scored)
SELECT *,
       CASE WHEN R >= 4 AND FM >= 4 THEN 'Champions'
            WHEN R = 1  AND FM >= 4 THEN 'Cannot Lose Them'
            WHEN R <= 2 AND FM >= 3 THEN 'At Risk'
            WHEN R >= 3 AND FM >= 3 THEN 'Loyal Customers'
            WHEN R >= 4 AND FM = 2  THEN 'Potential Loyalists'
            WHEN R = 5  AND FM = 1  THEN 'Recent Customers'
            WHEN R = 4  AND FM = 1  THEN 'Promising Customers'
            WHEN R = 3  AND FM <= 2 THEN 'Customers Needing Attention'
            WHEN R = 1  AND FM = 1  THEN 'Lost Customers'
            ELSE 'Hibernating' END AS Segment,
       CASE WHEN Recency <= 180 THEN 'Active'
            WHEN Recency <= 365 THEN 'Inactive (181-365 days)'
            ELSE 'Dormant (>365 days)' END AS InactivityTier
FROM fm;

-- name: rfm_segment_summary
SELECT Segment,
       COUNT(*)                                AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_customers,
       ROUND(SUM(Monetary), 0)                 AS revenue,
       ROUND(100.0 * SUM(Monetary) / SUM(SUM(Monetary)) OVER (), 1) AS pct_revenue,
       ROUND(AVG(Frequency), 1)                AS avg_orders,
       ROUND(AVG(Recency), 0)                  AS avg_days_since_last
FROM v_rfm
GROUP BY Segment
ORDER BY revenue DESC;

-- name: inactivity_tiers
SELECT InactivityTier,
       COUNT(*)                AS customers,
       ROUND(SUM(Monetary), 0) AS past_revenue,
       ROUND(AVG(Frequency), 1) AS avg_orders
FROM v_rfm
GROUP BY InactivityTier
ORDER BY MIN(Recency);

-- name: revenue_concentration
-- Share of customer revenue held by the top 1%, 10% and 20% of customers.
WITH c AS (
    SELECT NetRevenue,
           ROW_NUMBER() OVER (ORDER BY NetRevenue DESC) AS rn,
           COUNT(*) OVER () AS n
    FROM dim_customer
)
SELECT COUNT(*)                                                                              AS customers,
       CAST(MAX(n) * 0.01 AS INTEGER)                                                        AS key_accounts_top_1pct,
       ROUND(100.0 * SUM(CASE WHEN rn <= CAST(n * 0.01 AS INTEGER) THEN NetRevenue END) / SUM(NetRevenue), 1) AS top_1pct_share,
       ROUND(100.0 * SUM(CASE WHEN rn <= CAST(n * 0.10 AS INTEGER) THEN NetRevenue END) / SUM(NetRevenue), 1) AS top_10pct_share,
       ROUND(100.0 * SUM(CASE WHEN rn <= CAST(n * 0.20 AS INTEGER) THEN NetRevenue END) / SUM(NetRevenue), 1) AS top_20pct_share
FROM c;

-- name: top_key_accounts
SELECT CustomerID, Country, Recency AS days_since_last, Frequency AS orders, ROUND(Monetary, 0) AS revenue, Segment, InactivityTier
FROM v_rfm
ORDER BY Monetary DESC
LIMIT 10;
