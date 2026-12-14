# Customer360: Customer Segmentation and Retention Analytics
**Portfolio project** | Data: UCI Online Retail II (CC BY 4.0, doi 10.24432/C5CG6D), 1 Dec 2009 to 9 Dec 2011 | Tools: Python, SQL (SQLite), interactive dashboard

## 1. Summary
A UK online wholesaler of gift-ware sold £19.1M of valid product sales across 39,258 orders to 5,839 identified customers. Revenue is flat (January to November 2011 was +1.8% on 2010) and strongly seasonal. The business depends on a small group of repeat trade-style customers: **26% of customers (Champions) produce 72% of customer revenue, and the top 1% (58 customers) produce 31%.** New-customer inflow weakened in autumn 2011 and 41% of customers have not bought in 180 days, but about one in three of those still returned in backtests, so inactivity is a risk signal, not churn.

## 2. Data and method
- **Source:** two worksheets of the official file (1,067,371 rows). Every row is accounted for: 1,067,371 = 22,523 duplicated overlap + 6,045 excluded + 1,038,803 cleaned. Raw data is preserved untouched.
- **Cleaning:** cancellations, postage and fees, test codes and stock adjustments were classified, not deleted blindly. Sales later fully reversed are flagged and left out of valid sales. Outliers are flagged, never removed.
- **Definitions:** valid sales exclude reversed sales; customer revenue is also net of partial cancellations; an order is an invoice with a valid product line; customers without an ID (13.5% of valid sales) are excluded from customer analysis.
- **Analysis:** exploratory analysis (18 charts), RFM segmentation (ten rule-based segments), monthly cohort retention, observed-inactivity backtests, concentration, first-year value, a time-split repeat-purchase ranking model, geography, purchase timing and product affinity.
- **SQL:** the same questions answered in five SQL files; **26 of 26 checks matched the Python results**, including RFM scores and segments for every customer.

## 3. What the data shows
1. **Concentration.** Top 1% = 30.9% of customer revenue, top 20% = 76.6%, Gini 0.73. 275 customers (4.7%) make half of revenue. Concentration is understated because four of the five largest orders belong to no identified customer.
2. **Segments.** Champions 1,522 customers (71.6% of revenue); Loyal 1,245 (14.4%); Hibernating and Lost together 24.7% of customers and 2.5% of revenue. Only 134 customers are Recent or Promising.
3. **Retention.** About 21% of a cohort buys in month 1 and 18% in month 12; customers skip months and return (51% of November 2011 active customers had skipped the previous month). Median time to a second order is 60 days; 43.3% reorder within 90 days and 71.2% within a year.
4. **Observed inactivity.** Active 3,461 (87.2% of revenue), Inactive 181 to 365 days 789 (5.6%), Dormant 1,589 (7.3%). In backtests 31% to 34% of customers flagged at 180 days bought again, against 15% to 21% beyond 365 days.
5. **First order matters.** Customers whose first order was above £441 reordered within a year 78.9% of the time (median £1,017 later revenue); for first orders up to £168 it was 58.5% (median £123).
6. **Markets.** The UK is 83.5% of customer revenue. Netherlands, Australia and EIRE are one-account stories; Germany and France are the broad export markets.
7. **Ranking model.** Out of time, the gradient-boosting ranking reached AUC 0.80 against 0.77 for days since last purchase alone. It is a ranking aid, not a forecast.

## 4. Recommendations
Ten tests and decisions are in `recommendations.md`, each tied to evidence and a success measure. The main ones: key-account ownership and a 90-day silence trigger; personal outreach to four lapsed key accounts (£189k of past revenue); a randomised win-back test on the 789 Inactive customers; a second-order prompt tested by first-order size; and closing the data gaps so churn can be measured. No uplift or saving is claimed.

## 5. Limitations
- Two years of data: seasonality and trend cannot be separated with certainty.
- The December 2009 cohort includes existing customers; early 2010 "new" customers include earlier buyers.
- December 2011 stops on the 9th.
- Cancellations are matched by rules; the source does not link a credit to its sale.
- Inactivity is observed, not confirmed churn; thresholds come from backtests on this data.
- RFM thresholds are relative to this dataset.
- No buyer type or cost data, so margin and customer profitability are not measured.

## 6. Reproducibility
Seven notebooks run in order in Google Colab (`notebooks/`), each ending with validation checks and a saved summary. SQL is in `sql/`. The dashboard in `dashboard/` is a single HTML file built from the exported aggregates.

## Appendix: resume bullets (all figures measured)
- Reconciled and cleaned 1.07M retail transactions with every row accounted for; classified cancellations, reversed sales and non-product lines instead of deleting them, and documented each transformation.
- Built RFM segmentation, monthly cohort retention and inactivity backtests; showed that 31% to 34% of customers flagged inactive at 180 days still bought again, so recommended tiered rules instead of a single churn flag.
- Quantified revenue concentration (top 1% of customers = 30.9% of revenue; 54 of 58 key accounts active) and found four lapsed key accounts worth £189k of past revenue for personal outreach.
- Re-implemented the analysis in SQL (window functions, cohorts, RFM) and validated 26 of 26 checks against pandas; built an interactive three-page dashboard.
