# Data dictionary (main exports)

Money is in GBP. The snapshot date is 2011-12-10 (the day after the last invoice).

## customer_360.csv (one row per customer with a valid purchase; 5,839 rows)
| Column | Meaning |
|---|---|
| CustomerID | Customer identifier from the source data |
| PrimaryCountry | Country with the customer's most orders |
| FirstPurchase, LastPurchase | Timestamps of first and last valid invoice |
| Recency | Days from last purchase to the snapshot date |
| Frequency | Number of distinct valid orders |
| Monetary, NetRevenue | Customer net revenue: valid sales minus partial cancellations |
| R, F, M | RFM scores from 1 (weakest) to 5 (strongest), percentile-rank bands |
| FM | ceil((F + M) / 2) |
| Segment | One of ten RFM segments (first matching rule wins) |
| InactivityTier | Active (180 days or fewer), Inactive (181 to 365), Dormant (over 365). Observed inactivity, not churn |
| KeyAccount | True for the top 1% of customers by revenue (58 customers) |
| AvgOrderValue | NetRevenue / Frequency |
| RevenueRank | 1 = highest revenue |

## monthly_customer_flow.csv (one row per month)
Month, ActiveCustomers, NewCustomers, PrevMonthActive, RetainedFromPrevMonth, ReactivatedCustomers (active, not new, not active the previous month), ReturningCustomers, MoMRetentionPct. December 2011 is a partial month.

## country_summary.csv (one row per customer main country)
PrimaryCountry, customers, orders, net_revenue, repeat_pct (customers with 2+ orders), largest_account, revenue_per_customer, largest_account_share_pct, revenue_share_pct.

## first_year_value.csv (customers first seen from Jan 2010 with 365+ days of follow-up)
CustomerID, first_ts, first_value (first order value), value_after (revenue from later orders within 365 days), reordered (value_after > 0), quarter (first-order quarter), country_group (UK or Non-UK), size_band (quartile of first-order value).

## product_affinity.csv
A, B (stock codes), orders_together, lift (pair frequency divided by the frequency expected if products were picked independently).

## dashboard_data.json
Aggregated figures behind the dashboard: KPIs, monthly series, segments, tiers, revenue-concentration curve, key accounts, pooled retention, countries, value after first order, top products, purchase gaps, affinity, model summary. No transaction-level data.
