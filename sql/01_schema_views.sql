-- 01_schema_views.sql
-- Customer360 | Indexes and reusable views on the star schema (SQLite)

-- name: create_indexes
CREATE INDEX IF NOT EXISTS idx_line_invoice ON fact_line (Invoice);
CREATE INDEX IF NOT EXISTS idx_line_customer ON fact_line (CustomerID);
CREATE INDEX IF NOT EXISTS idx_line_product ON fact_line (StockCode);
CREATE INDEX IF NOT EXISTS idx_line_date ON fact_line (InvoiceDate);
CREATE UNIQUE INDEX IF NOT EXISTS idx_cust_pk ON dim_customer (CustomerID);

-- name: create_param_view
-- Snapshot date = day after the last invoice. partial_mi = month number (year*12+month) of that last invoice.
CREATE VIEW IF NOT EXISTS v_param AS
SELECT MAX(InvoiceTs) AS last_ts,
       date(MAX(InvoiceTs), '+1 day') AS snapshot_date,
       CAST(substr(MAX(InvoiceTs), 1, 4) AS INTEGER) * 12 + CAST(substr(MAX(InvoiceTs), 6, 2) AS INTEGER) AS partial_mi
FROM fact_line;

-- name: create_order_view
-- One row per valid order (invoice).
CREATE VIEW IF NOT EXISTS v_order AS
SELECT Invoice,
       MIN(InvoiceTs)  AS InvoiceTs,
       MIN(InvoiceDate) AS InvoiceDate,
       MAX(CustomerID) AS CustomerID,
       MAX(Country)    AS Country,
       SUM(LineValue)  AS OrderValue,
       COUNT(DISTINCT StockCode) AS Products,
       SUM(Quantity)   AS Units
FROM fact_line
GROUP BY Invoice;

-- name: create_customer_month_view
-- Which customers were active in which month (month number = year*12 + month).
CREATE VIEW IF NOT EXISTS v_customer_month AS
SELECT DISTINCT CustomerID,
       CAST(substr(InvoiceDate, 1, 4) AS INTEGER) * 12 + CAST(substr(InvoiceDate, 6, 2) AS INTEGER) AS mi
FROM fact_line
WHERE CustomerID IS NOT NULL;

-- name: create_cohort_view
-- Cohort = month of first valid purchase.
CREATE VIEW IF NOT EXISTS v_cohort AS
SELECT CustomerID, MIN(mi) AS cohort_mi
FROM v_customer_month
GROUP BY CustomerID;
