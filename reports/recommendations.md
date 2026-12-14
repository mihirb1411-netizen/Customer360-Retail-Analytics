# Recommendations

Every recommendation below is tied to a measured finding in `analytical_findings.md`. None assumes an uplift, a saving or a campaign response rate: those numbers do not exist in this data. Each action is a **test or a decision to make**, with the measure that would show whether it worked.

## Priorities

| # | Action | Evidence (measured) | How to judge it |
|---|---|---|---|
| 1 | **Name an owner for each of the 58 key accounts** (top 1% of customers) and review them quarterly. Trigger a call when a key account has no order for about 90 days. | 58 customers hold 30.9% of customer revenue; 54 are active. Champions normally reorder every 44 days (median), so 90 days is twice the usual gap. | Days since last order per key account; key-account revenue retained year on year. The 90-day trigger is a hypothesis to calibrate. |
| 2 | **Contact the four lapsed key accounts personally** before any automated campaign: 16754, 17850, 13902 (dormant) and 13093 (inactive). | Together £189k of past revenue (1.2% of customer revenue). 13902 placed three of the five largest unit orders but last ordered 633 days ago. | Any reorder within 90 days. With four accounts, report individual outcomes, not a rate. |
| 3 | **Run a win-back test on the Inactive tier** (181 to 365 days) with a random holdout group. | 789 customers, £913k past revenue. In backtests 31% to 34% of customers flagged at 180 days bought again without any campaign, so a campaign must beat that baseline. | Reorder within 90 days, treatment against holdout. 789 customers is a small test: run it in two waves and expect to detect only large differences. |
| 4 | **Test a second-order prompt for new customers**, starting with small first orders. | Only 20.5% place a second order within 30 days and 43.3% within 90 (Phase 5, excluding the Dec 2009 cohort). Customers whose first order was up to £168 reordered within a year 58.5% of the time, against 78.9% for first orders above £441. Median time to a second order is 60 days. | Second order within 90 days, prompt against holdout, by first-order size band. |
| 5 | **Target reminders at the middle of the repeat-purchase ranking** (deciles D4 to D7), not the top. | Out-of-time test: 38% to 59% of these deciles bought in the next six months, against 13% to 32% in the lowest three and 88% to 97% in the top two. AUC 0.80 against 0.77 for days-since-last-purchase alone. | Lift of the reminder over a holdout inside the selected deciles. The model is a ranking aid; recency alone captures most of its signal. |
| 6 | **Keep the Dormant tier on low-cost, automated contact only** and exclude Lost customers from paid campaigns. | 1,589 dormant customers (27%) hold £1.19M of past revenue (7.3%); only 15% to 21% of customers beyond 365 days returned in backtests. Lost customers average £149. | Cost per reactivated customer against the average past revenue of the group. |
| 7 | **Plan for the autumn peak and test an August to September reactivation message.** | Sales peak every autumn (Nov 2010 £1.42M, Nov 2011 £1.44M) and fall sharply in December and January. In Nov 2011, 51% of active customers had skipped the previous month. | Reactivated customers per month against the same month last year. The restocking explanation is a hypothesis. |
| 8 | **Treat Netherlands, Australia and EIRE as account-managed markets; test Germany and France as growth markets.** | Netherlands: 95.8% of its revenue from one account; Australia 83.7%; EIRE 52.5%. Germany (106 customers, largest account 8.9%) and France (93, 11.0%) have broad bases and 78% and 71% repeat rates. | New customers and revenue per customer in Germany and France from a targeted test. Do not read the export country ranking as market demand. |
| 9 | **Merchandise product variants as sets, and review the long tail.** | Variants of one design are the strongest pairs (Roses and Green Regency Teacup and Saucer: 1,023 orders together, lift 21.2). 689 products (14.1%) appear in fewer than 10 orders. | Items per order and set sales in a display or bundle test. Whether sets raise sales is untested. |
| 10 | **Fix the data gaps** so churn can be measured: capture a Customer ID on every order, a buyer type (trade or consumer) and an account-closed or opt-out event. | 13.5% of valid sales have no Customer ID and include four of the five largest orders. No cancellation or opt-out event exists, so churn cannot be confirmed. | Share of sales with an ID; ability to separate trade from consumer buyers. |

## What not to do
- **No blanket discounts for Champions.** They already buy about every six weeks and hold 71.6% of customer revenue; discounts mostly give margin away. (Reasoning, not a tested result.)
- **Do not call inactive customers churned.** One in three customers flagged at 180 days came back.
- **Do not read the country totals as market demand.** Several rest on one or two accounts.
- **Do not quote a campaign uplift** from this analysis. Any figure must come from a holdout test.

## Measurement rules for every test
1. Randomise a holdout before the campaign starts and keep it untouched.
2. Define the success measure (reorder within a fixed window) before looking at results.
3. Report the baseline (what holdout customers did) next to the result.
4. Run seasonal tests against the same period of the previous year as well, because autumn volumes are much higher.
