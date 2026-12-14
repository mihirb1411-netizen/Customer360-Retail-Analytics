# Power BI build guide (template)

**Status: untested template.** Power BI Desktop runs only on Windows, and this guide was written without opening Power BI, so check each step. The finished, working dashboard is `dashboard/customer360_dashboard.html`. Use this folder if you get access to Windows (a lab PC or a virtual machine) or to Power BI Service (app.powerbi.com, which needs a work or school licence that your college account may not include).

## Data to import (from `data/exports/`)
| File | Grain | Used for |
|---|---|---|
| `customer_360.csv` | one row per customer | segments, tiers, key accounts, concentration |
| `monthly_customer_flow.csv` | one row per month | active, new and reactivated customers, month-over-month retention |
| `country_summary.csv` | one row per country | markets and account dependence |
| `first_year_value.csv` | one row per customer first seen from Jan 2010 | value after the first order |
| `monthly_sales.csv` | one row per month | sales trend (check its column names after loading, then adjust measures) |

In Power Query: set `KeyAccount` to True/False; set `FirstPurchase` and `LastPurchase` to Date/Time; for `monthly_customer_flow`, convert `Month` ("YYYY-MM") to a date with `Date.FromText([Month] & "-01")` and add a column `IsPartialMonth = [Month] = "2011-12"`.

## Model
Flat tables are enough. Add one small `Segment order` table (Segment, SortOrder) and relate it to `customer_360[Segment]` many-to-one so segments sort logically. `monthly_customer_flow[MonthDate]` should be marked as a date column. `country_summary` stands alone.

## DAX measures
See `dax_measures.dax`.

## Pages
1. **Executive overview:** cards (Customer Revenue, Customers, Repeat Rate %, Median Customer Revenue); monthly active vs new customers (line/column, filter out the partial month); country bars with Largest Account Share % as a tooltip.
2. **Customer segments and value:** Customers and Revenue Share % by Segment; the three inactivity tiers as cards; Pareto line (Customers ranked by revenue, cumulative share); key-account table filtered to `KeyAccount = TRUE`.
3. **Retention and inactivity:** Month-over-Month Retention % by month; Reactivated Customers; value after first order by first-order size band; table of inactive and dormant key accounts.

Add a text box with the attribution: Online Retail II, UCI Machine Learning Repository, doi 10.24432/C5CG6D, CC BY 4.0.
