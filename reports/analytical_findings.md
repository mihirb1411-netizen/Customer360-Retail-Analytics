# Analytical Findings

Status: Phases 3 to 7 complete (exploratory analysis, RFM, cohorts and inactivity, advanced analytics, SQL). Recommendations are in `recommendations.md`.

All numbers come from the cleaned dataset (`transactions_clean.parquet`) and are reproduced in `eda_summary.md`. Statements marked *hypothesis* are interpretations that this data cannot confirm.

## Revenue definitions

| Measure | Definition |
|---|---|
| Gross product sales | Positive product sale lines: £19,700,954 |
| Net product sales | Gross minus product cancellations and inferred manual-credit reversals: £18,942,261 |
| Valid sales | Gross minus sales later fully reversed: £19,112,520 |
| Order | Invoice with at least one valid product line: 39,258 |

## Headline measures

| Measure | Value |
|---|---|
| Mean order value | £486.84 |
| Median order value | £300.42 |
| Identified customers | 5,839 |
| Customers with 2+ orders | 4,225 (72.4%) |
| Mean / median customer net revenue | £2,809 / £848 |
| UK share of valid sales | 85.5% |
| Valid sales without Customer ID | 13.5% |
| Cancellation value / gross sales | 3.85% |

## Main messages

1. **Revenue is flat, not growing.** Jan-Nov 2011 was +1.7% on the same months of 2010.

2. **Autumn drives the year**, followed by a sharp December-January fall.

3. **Typical order is £300, not £487.** Orders and customer spend are strongly skewed; use medians alongside means.

4. **Existing customers sustain activity**; new-customer acquisition weakened (with a data-start caveat).

5. **Repeat buying is common** (72% ever re-ordered), but this is not monthly retention.

6. **Country revenue outside the UK rests on few accounts.**

7. **Product revenue is broadly spread**; customer revenue appears far more concentrated (to be measured in Phase 6).

8. **Cancellations are frequent but small** (15.8% of invoices, 3.85% of value).


## Chart-by-chart findings

### A1. Monthly net product sales

**Question:** How much do we sell each month, and what is the yearly picture?

- **Measured:** Sales peak every autumn: Oct-Nov 2010 were £1.07M and £1.40M; Sep-Nov 2011 were £1.01M, £1.06M and £1.43M. Weakest full months: Feb 2010 (£527k), Feb 2011 (£501k), Apr 2011 (£483k). Net sales were £9.17M in 2010 and £8.99M in 2011 up to 9 December.
- **Interpretation:** The autumn peak is consistent with customers stocking up before Christmas (hypothesis, not tested).
- **Caveat:** December 2011 stops on the 9th, so 2011 and December 2011 are not comparable with full periods.

### A2. Like-for-like year-over-year

**Question:** Is the business growing?

- **Measured:** January to November 2011 net sales were £8.55M against £8.41M in the same months of 2010: +1.7%. Months were uneven: January to April 2011 were below 2010 (-4% to -24%), May and September were about 20% above.
- **Interpretation:** Revenue is essentially flat, not growing. A weak spring was offset by a stronger summer and early autumn. The reason for the spring shortfall is not visible in this data.
- **Caveat:** Only two years of history; one year-over-year comparison cannot separate trend from one-off events.

### A3. Month-over-month change

**Question:** Which months jump or fall sharply?

- **Measured:** Largest rises: May 2011 +51.6%, Sep 2011 +44.2%, Mar 2010 +43.2%. Largest falls: Dec 2010 -45.7%, Apr 2011 -29.0%, Jan 2011 -23.7%, Jan 2010 -22.4%.
- **Interpretation:** Sales are lumpy. Sharp falls follow the autumn peak (December, January), and the April 2011 fall was followed by a May rebound. A single month's move should not be read as a trend.
- **Caveat:** December 2011 is excluded because it is partial.

### A4. Order value over time

**Question:** How much does an average order bring in, and is it changing?

- **Measured:** Mean order value ranged £416 to £585 by month; the median stayed within £253 to £324. In Aug-Nov 2011 the mean (£527 to £564) was above Aug-Nov 2010 (£471 to £526), while the median was about flat (£297 to £324 vs £299 to £311).
- **Interpretation:** The rise in average order value came from larger orders at the top, not from the typical order growing. Report the median next to the mean.
- **Caveat:** The mean is sensitive to a handful of very large orders.

### A5. Order value distribution

**Question:** What does a typical order look like?

- **Measured:** Median order £300, mean £487 (62% higher). 10% of orders are under £63; 90th percentile £900; 99th £4,018; 99.9th £13,887.
- **Interpretation:** Order values are strongly right-skewed: many small and mid-sized orders and a few very large ones. 'Average order value' alone overstates the typical order.
- **Caveat:** Orders are invoices with at least one valid product line.

### B1. New vs returning customers

**Question:** Is activity driven by new customers or returning ones?

- **Measured:** In Sep-Nov, active identified customers were about the same in both years (4,217 in 2010; 4,267 in 2011), but new customers fell from 932 to 596 (-36%) and the new share of active customers from 22% to 14%.
- **Interpretation:** Activity is held up by existing customers while acquisition of new customers weakened.
- **Caveat:** Data starts in December 2009, so customers who bought earlier look 'new' in 2010. That inflates 2010 'new' counts, so the true drop is smaller than 36%. Treat Dec 2009 and early 2010 as unreliable.

### B2. Orders per customer

**Question:** How often do customers come back?

- **Measured:** 27.6% of customers (1,614) ordered once; 72.4% (4,225) ordered at least twice. Median 3 orders, mean 6.2, maximum 369.
- **Interpretation:** Repeat buying is the norm over two years, which fits business customers re-ordering stock (hypothesis). The 1,614 one-time customers are the natural pool for repeat-purchase campaigns.
- **Caveat:** This is 'ever bought again', not monthly retention (Phase 5). Customers who joined late had less time to repeat, so the rate depends on the window.

### B3. Customer spend distribution

**Question:** How much does a customer spend?

- **Measured:** Median customer net revenue £848, mean £2,809 (3.3x the median). 90th percentile £5,274; 99th £26,495.
- **Interpretation:** A minority of customers account for a large share of revenue. The mean is not a typical customer's value; the share held by the top customers is measured in Phase 6.
- **Caveat:** Customers without an ID are not included (13.5% of valid sales).

### B4. Country view

**Question:** Which countries matter by revenue and customers?

- **Measured:** The UK is 85.5% of valid sales and 5,326 of 5,839 identified customers (91%). Largest others by sales: EIRE £607k, Netherlands £547k, Germany £381k, France £296k, Australia £167k. EIRE has 3 customers, Netherlands 22, Australia 15. Order value: UK £454, EIRE £1,051, Netherlands £2,544, Australia £1,940, Germany £506, France £498.
- **Interpretation:** Several non-UK totals rest on very few accounts. For example, customer 14646 alone has £523k of net revenue against £547k of Netherlands sales. Those country ranks reflect individual accounts, not market demand. Germany and France have 106 and 93 customers with order sizes similar to the UK.
- **Caveat:** Customer counts use each customer's main country; sales use the invoice country.

### C1. Top products by revenue

**Question:** Which products earn the most?

- **Measured:** The top 10 products are 7.6% of valid sales. #1 Regency Cakestand 3 Tier £323k (1.7%), #2 White Hanging Heart T-Light Holder £249k (1.3%), #3 Jumbo Bag Red Retrospot £179k.
- **Interpretation:** No product is critical on its own. The best sellers are home decor, party and bag items.
- **Caveat:** Product revenue is valid sales before partial cancellations; a product is a stock code.

### C2. Top products by units

**Question:** Which products sell the most units?

- **Measured:** World War 2 Gliders sold 105,995 units but only £24k. Only 4 of the top 10 by units are also top 10 by revenue (Jumbo Bag Red Retrospot, White Hanging Heart T-Light Holder, Small Popcorn Holder, Assorted Colour Bird Ornament).
- **Interpretation:** Unit volume and value differ because low-priced items drive volume. Use revenue for commercial priority and units for warehouse and stock planning.
- **Caveat:** Units include bulk orders by a small number of customers.

### C3. Product revenue concentration

**Question:** How concentrated is revenue across products?

- **Measured:** 294 products (6.0%) generate 50% of revenue and 1,052 (21.5%) generate 80%; the top 1% (48 products) generate 18.4%.
- **Interpretation:** Revenue is spread across a broad range, less concentrated than the classic 80/20 rule. Customer-level concentration looks stronger (see B3) and is measured in Phase 6.
- **Caveat:** 4,888 products had valid sales.

### C4. Product purchase frequency

**Question:** How often is each product bought?

- **Measured:** The median product appears in 83 orders. 689 products (14.1%) appear in fewer than 10 orders; 158 appear in at least 1,000.
- **Interpretation:** There is a core of frequently bought products and a long tail of rarely ordered items, a candidate area for range review.
- **Caveat:** Seasonal or discontinued products naturally have few orders.

### D1. Weekday pattern

**Question:** Which weekdays carry the business?

- **Measured:** Thursday is highest (8,105 orders, £3.94M), then Tuesday (£3.75M), Monday (£3.36M), Wednesday (£3.35M) and Friday (£2.91M). Sunday has 4,806 orders worth £1.78M at £371 per order, against £474 to £542 on weekdays. Saturday has 30 orders.
- **Interpretation:** Orders follow a business-week rhythm, and Sunday orders are smaller. The near-absence of Saturday orders looks like how invoices are created, not a demand signal.
- **Caveat:** Timestamps are when the invoice was created, which may reflect operations rather than customer choice.

### D2. Hour of day

**Question:** At what time of day do customers order?

- **Measured:** 78% of orders fall between 10:00 and 15:59; the peak hour is 12:00 (6,328 orders). Only 2% are after 18:00.
- **Interpretation:** Ordering follows business hours, again consistent with trade customers (hypothesis).
- **Caveat:** Invoice time, not necessarily when the customer decided to buy.

### D3. Basket size

**Question:** How big is a typical basket?

- **Measured:** Median order has 15 different products and 149 units (mean 25 and 276). 75% of orders have 28 products or fewer. The largest order has 1,108 products and 87,167 units.
- **Interpretation:** Baskets are bulk-sized rather than consumer-sized, and a few huge orders lift the means. The largest orders deserve inspection in Phase 6.
- **Caveat:** Based on valid product lines only.

### D4. Cancellation rate

**Question:** How often are orders cancelled?

- **Measured:** 7,406 of 46,922 product invoices (15.8%) are cancellations, but cancelled value is only 3.85% of gross sales, so most credits are small. The monthly invoice cancellation share fell from 15-21% (Dec 2009 to Jun 2010) to 12.6-15.2% (Jul to Nov 2011).
- **Interpretation:** Cancellations are frequent but small, and the rate appears to be improving.
- **Caveat:** Cancellations of late-2011 sales may fall after the data ends, so the latest months can be understated.

### D5. Weekday and hour heatmap

**Question:** When should campaigns land?

- **Measured:** The busiest slots are Wednesday, Thursday and Tuesday at 12:00 (1,201, 1,131 and 1,102 orders).
- **Interpretation:** Ordering concentrates around midday Tuesday to Thursday. As a hypothesis for campaign timing, an email test around late morning is worth running before relying on this.
- **Caveat:** Invoice times may reflect operations rather than customer behaviour.


## RFM segmentation findings (Phase 4)

**Method.** Snapshot date 10 Dec 2011. Recency = days since last valid purchase, Frequency = distinct valid invoices, Monetary = customer net revenue. Scores 1-5 from percentile-rank bands (customers with equal values share a score). FM = rounded-up average of F and M scores. Ten segments from ordered rules on R and FM (first match wins). 5,839 customers scored; segment customers and revenue reconcile to Phase 2 totals (£16,402,605).

### Segment results (measured)

| Segment | Customers | % of customers | Revenue | % of revenue | Avg orders | Avg revenue per customer | Avg days since last purchase |
|---|---|---|---|---|---|---|---|
| Champions | 1,522 | 26.1% | £11.74M | 71.6% | 15.0 | £7,714 | 21 |
| Loyal Customers | 1,245 | 21.3% | £2.36M | 14.4% | 5.2 | £1,899 | 79 |
| Potential Loyalists | 267 | 4.6% | £105k | 0.6% | 1.7 | £395 | 27 |
| Recent Customers | 37 | 0.6% | £6k | 0.0% | 1.0 | £160 | 12 |
| Promising Customers | 97 | 1.7% | £16k | 0.1% | 1.0 | £161 | 38 |
| Customers Needing Attention | 336 | 5.8% | £106k | 0.6% | 1.4 | £317 | 110 |
| At Risk | 779 | 13.3% | £1.32M | 8.0% | 4.4 | £1,694 | 353 |
| Cannot Lose Them | 116 | 2.0% | £335k | 2.0% | 6.3 | £2,892 | 492 |
| Hibernating | 1,003 | 17.2% | £346k | 2.1% | 1.3 | £345 | 411 |
| Lost Customers | 437 | 7.5% | £65k | 0.4% | 1.0 | £149 | 572 |

### Key findings
1. **Revenue is concentrated in Champions:** 26.1% of customers produce 71.6% of revenue. Champions plus Loyal produce 86.0%.
2. **The top 1% (58 customers) hold 30.9% of scored revenue** (about £5.07M). 54 of them are Champions, 3 are At Risk and 1 is Cannot Lose Them. The largest customer, ID 18102, has £578k.
3. **Lapsed high-value customers exist:** At Risk plus Cannot Lose Them are 895 customers (15.3%) with £1.65M of past revenue (10.1%). They were repeat buyers (4.4 and 6.3 orders on average) who last bought about 12 to 16 months ago.
4. **Hibernating and Lost are mostly one-time buyers** (1.3 and 1.0 orders): 24.7% of customers but 2.5% of revenue.
5. **Few recent new customers:** Recent plus Promising are 134 customers (2.3%), which fits the weak new-customer inflow in the EDA.
6. **40.0% of customers (2,335) last bought more than 187 days before the data ends.** This is observed inactivity, not confirmed churn (see Phase 5).

### Suggested actions (hypotheses to test; no uplift is assumed)

| Segment | Suggested action | Linked finding |
|---|---|---|
| Champions | Protect: priority service, early access to autumn ranges, dedicated account management for the largest accounts. Avoid blanket discounts to customers who already buy. | 71.6% of revenue |
| Loyal Customers | Cross-sell and basket-building; nudge frequency toward Champion level. | Avg 5.2 orders, £1,899 |
| Potential Loyalists | Second and third order prompts with relevant products. | 1.7 orders, bought within about 4 weeks |
| Recent and Promising | Welcome and second-order sequence. The group is small, so acquisition is the larger issue. | Only 134 customers |
| Needing Attention | Reminder timed to typical re-order intervals (typical re-order gaps are measured in Phase 5). | Last bought about 110 days ago |
| At Risk | Reactivation, prioritising the highest-spending accounts first, with personal outreach to the top accounts. | £1.32M past revenue |
| Cannot Lose Them | Personal contact and feedback calls: past value was higher than Loyal customers. | £2,892 average, last bought about 492 days ago |
| Hibernating | Low-cost automated campaign ahead of the autumn peak. | Mostly one-time buyers |
| Lost | Minimal spend; exclude from paid campaigns. | £149 average |

### Weaknesses in the method (to be checked)
- **Champions is broad:** 1,522 customers, median £3,227 but mean £7,714, so it mixes ordinary good customers with a few very large accounts. A separate key-account tier for the top 1% is worth considering.
- **One-order customers can still be labelled Loyal or At Risk** because Monetary raises the FM average. Measured in Phase 5: only 18 Loyal and 24 At Risk customers are affected (see Phase 5).
- **Segments are relative to this dataset**; a recency score of 1 here means 410 to 739 days, not a universal threshold.
- RFM is descriptive. It does not predict who will return.

## Cohort retention and inactivity findings (Phase 5)

### Answers to the Phase 4 follow-up questions (measured)
- **One-order customers labelled Loyal or At Risk: a minor issue.** 18 of 1,245 Loyal customers (1.0%) and 24 of 779 At Risk customers (3.0%) have a single order, together £116k (0.7% of scored revenue). Champions and Cannot Lose Them have none. One-order customers sit mostly in Hibernating (672, 67%), Needing Attention (231, 69%) and Potential Loyalists (98, 37%).
- **Champions skew is confirmed.** All Champions: mean £7,713, median £3,227. Without the top 1%: 1,468 customers, £6.86M, mean £4,670, median £3,118. The top-1% accounts inflate the mean by about 65%, so Champions is two groups: a broad core and a few very large accounts.
- **Four top-1% accounts are lapsed:** 16754 (UK, 373 days since last order, 27 orders, £54.7k), 13093 (UK, 276 days, 55 orders, £53.3k), 17850 (UK, 373 days, 155 orders, £50.6k), 13902 (Denmark, 633 days, 5 orders, £30.4k). Together £189k of past revenue (1.2%). These are the first accounts to contact personally.

### Retention (measured)

| Measure | Result |
|---|---|
| Monthly cohorts | 24 cohorts, 5,812 customers (27 first purchases in partial Dec 2011 left out) |
| Pooled retention, months 1 / 3 / 6 / 12 (excluding Dec 2009 cohort) | 20.9% / 21.1% / 18.4% / 18.4%; lowest 13.4% at month 10 |
| Dec 2009 cohort (includes existing customers) | 34.8% at month 1, about 37% at months 6 to 12 |
| Month-over-month retention | 31% to 45% of a month's customers buy the next month |
| Reactivated customers per month | 136 to 852; in Nov 2011, 852 of 1,657 active customers (51%) |
| Second order within 30 / 60 / 90 / 180 / 365 days | 20.5% / 34.6% / 43.3% / 58.1% / 71.2% |
| Days to second order (repeat customers) | median 60, 25th pct 25, 75th pct 139, 90th pct 267 |
| Gap between purchase days | median 32, 75th pct 71, 90th pct 148, 95th pct 222 |
| Longest gap per repeat customer | median 153.5 days, 75th pct 247, 90th pct 353 |

Retention by cohort quarter (% active in month k):

| Cohort | Month 1 | Month 3 | Month 6 | Month 12 |
|---|---|---|---|---|
| 2010 Q1 | 21.0 | 28.2 | 23.5 | 19.3 |
| 2010 Q2 | 17.4 | 18.1 | 20.8 | 14.9 |
| 2010 Q3 | 19.9 | 23.8 | 11.8 | 17.3 |
| 2010 Q4 | 20.5 | 10.9 | 12.4 | n/a |
| 2011 Q1 | 16.7 | 19.1 | 18.0 | n/a |
| 2011 Q2 | 23.9 | 20.8 | n/a | n/a |
| 2011 Q3 | 25.4 | n/a | n/a | n/a |

### Do customers stop returning, and when?
Not at a single point. Retention falls quickly from 100% to about 21% in month 1, then stays between 18% and 22% for the first seven months and drifts down to 13% to 14% around months 10 and 11. Customers return irregularly: the median repeat customer's longest silence is about 154 days and one in four has been silent for 247 days or more at some point. Half of the busiest month (Nov 2011) was customers who had skipped at least one month.

### Is retention improving or getting worse? (hypothesis, not established)
Month-1 retention is higher for April to October 2011 cohorts than for the same months of 2010 (7 of 7 months) and lower for January to March (3 of 3). Second order within 90 days is 54.6% for the 2011 Q3 cohort against 35% to 49% for earlier quarters. This hints at better early repeat behaviour from spring 2011 but is not proof: 2011 cohorts have only 73 to 221 customers, the September and October 2011 cohorts fall in the autumn peak, and early 2010 cohorts include older customers counted as new. Part of the retention pattern is calendar seasonality (the November 2010 column is high for every cohort).

### Observed inactivity versus churn
The source data has no cancellation or opt-out event, so churn cannot be confirmed. Backtests show what inactivity means in practice (share of flagged customers who bought again):

| Rule (no purchase for more than) | Customers flagged at snapshot | Backtest A (as of 10 Jun 2011, ~6 months follow-up) | Backtest B (as of 10 Dec 2010, ~12 months follow-up) |
|---|---|---|---|
| 60 days | 3,471 (59%) | 39.1% returned | 46.0% |
| 90 days | 2,963 (51%) | 35.9% | 39.7% |
| 120 days | 2,736 (47%) | 33.4% | 36.9% |
| 180 days | 2,378 (41%) | 30.7% | 33.5% |
| 270 days | 1,904 (33%) | 18.2% | 24.2% |
| 365 days | 1,589 (27%) | 14.5% | 20.8% (only 53 customers) |

Customers not flagged at 180 days bought again at 70.6% and 69.7%, so inactivity does lower the chance of return, but about one in three customers beyond 180 days still came back. Customers between 181 and 365 days returned at 36.6% (A) and 34.4% (B), and customers beyond 365 days at 14.5% and 20.8%.

**Proposed definition (to be confirmed):** three observed states, not "churn".
- **Active:** last purchase within 180 days (3,461 customers).
- **Inactive, at risk:** 181 to 365 days (789 customers); roughly one in three returned in the backtests, so this is the win-back window.
- **Dormant:** more than 365 days (1,589 customers, £1.19M past revenue); 15% to 21% returned. Probably lapsed but still not confirmed churn.

All Hibernating, Lost, At Risk and Cannot Lose Them customers are inactive at 180 days, so the flag adds little beyond the RFM recency score; its value is the extra 365-day tier.

### Suggested actions (hypotheses; no uplift is assumed)
- Contact the four lapsed top-1% accounts personally before any automated campaign.
- Test win-back messages on the 181 to 365 day group first, because it still returns at about one in three. Use a holdout group so the campaign effect can be measured.
- Time re-order reminders to the typical gap (median 32 days between purchase days, median 60 days to a second order) rather than a fixed 180 days.
- Treat the 71% of customers who reorder within a year as the baseline, and test whether a second-order prompt at around 30 to 60 days lifts the 20.5% / 34.6% second-order rates.

### Weaknesses in the Phase 5 method
- Early cohorts (Dec 2009 to Mar 2010) include customers who bought before the data starts, so their retention is overstated.
- Cohorts are small (73 to 441 customers), so a cell moves by a few customers.
- Backtest A's follow-up window includes the autumn peak; the two backtests have different lengths and cannot be compared with each other, only thresholds within each.
- Backtest B at 365 days rests on 53 customers.
- "Bought again" counts any purchase, including a small one; it does not measure value.

## Advanced analytics findings (Phase 6)

### Revenue concentration (measured)
- The top 1% of customers (58 key accounts) hold **30.9%** of customer revenue, the top 5% hold 50.9%, the top 10% hold 63.0% and the top 20% hold 76.6%. 275 customers (4.7%) produce half of revenue and 1,384 (23.7%) produce 80%. Gini coefficient 0.73.
- Of the 58 key accounts, 54 are active (£4.88M), 1 is inactive (13093, £53k) and 3 are dormant (16754, 17850, 13902; £136k). The largest are 18102 (UK, £578k) and 14646 (Netherlands, £523k).
- Concentration is understated: 13.5% of valid sales have no Customer ID, and four of the five largest orders by value (£45k to £53k each, Nov 2010 and Nov 2011) belong to no identified customer. 80 orders above £10,000 make up 7.2% of valid sales.
- *Suggested action (hypothesis):* a named key-account tier with personal account management, and a dependency watch on the top 10 accounts.

### Observed inactivity tiers (measured)

| Tier | Customers | % of customers | Past revenue | % of revenue |
|---|---|---|---|---|
| Active (bought within 180 days) | 3,461 | 59.3% | £14.30M | 87.2% |
| Inactive (181 to 365 days) | 789 | 13.5% | £0.91M | 5.6% |
| Dormant (over 365 days) | 1,589 | 27.2% | £1.19M | 7.3% |

Segment names overstate recency: 378 of the 779 "At Risk" customers and all 116 "Cannot Lose Them" customers are already dormant. Tiers are observed inactivity, not churn (Phase 5 backtests: 31% to 34% of customers flagged at 180 days bought again; 15% to 21% beyond 365 days).

### Value after the first order (measured; realised, not forecast)
Customers first seen from January 2010 with 365 days of follow-up (n = 3,322). The first order is excluded from the value.
- 69.9% ordered again within 365 days. Mean value after the first order £1,049, median £370 (the mean is 2.8 times the median).
- **First-order size separates later behaviour:** reorder rate and median value rise from 58.5% and £123 (first order up to £168) to 78.9% and £1,017 (first order above £441).
- UK customers (3,043): 69.6% reorder, median £351. Non-UK (279): 72.8%, median £591.
- Reorder rate falls by acquisition quarter, from 80.3% (2010 Q1) to 55.9% (2010 Q4). *Caveat:* early 2010 "new" customers include earlier buyers, and Q4 buyers may be one-off Christmas shoppers, so this does not show weaker customers.
- *Hypothesis:* a large first order may mark a trade buyer. The data has no buyer type, so this cannot be confirmed.

### Repeat-purchase ranking model (optional; tested out of time)
Trained at 10 Dec 2010 (4,273 customers, 46.4% bought in the next 183 days), tested at 10 Jun 2011 (4,935 customers, 52.0% bought).

| Model | AUC | Top-decile repurchase rate | Lift vs base |
|---|---|---|---|
| Days since last purchase only | 0.768 | 83.4% | 1.60 |
| Logistic regression | 0.796 | 94.5% | 1.82 |
| Gradient boosting | 0.803 | 97.2% | 1.87 |

The model clears the pre-set bar (AUC at least 0.6 and 0.01 above the recency rule) but the gain over recency alone is modest (+0.035 AUC). Repurchase rate rises from 13% in the lowest score decile to 97% in the highest. It is a ranking aid, not a forecast: base rates differ between periods and the test window contains the autumn peak. *Suggested test:* target the middle deciles (D4 to D7, 38% to 59%), where a reminder is most likely to change behaviour; the top deciles buy anyway.

### Geography (measured)
- UK: 5,326 customers, £13.70M (83.5% of customer revenue), largest account 4.2%.
- **Several export markets are single-account stories:** Netherlands 22 customers, £546k, 95.8% from one account; Australia 15 customers, 83.7%; EIRE 3 customers, £568k, 52.5%; Sweden 54.5%; Denmark 48.1%.
- Germany (106 customers, £375k, largest account 8.9%) and France (93, £293k, 11.0%) are the broad non-UK markets, with repeat rates of 78% and 71%. Sweden's repeat rate is the lowest of the top ten (42%).

### Purchase timing and products (measured)
- Median gap between purchases: Cannot Lose Them 41 days, Champions 44, At Risk 81, Loyal 91, Hibernating 116, Potential Loyalists 119, Needing Attention 175. *Hypothesis:* a Champion silent for about 90 days (twice the usual gap) is an early warning worth testing.
- Products most often ordered together are variants of one design (Roses and Green Regency Teacup and Saucer: 1,023 orders together, lift 21.2; three Hand Warmer designs; Red and Green Bakelike Alarm Clock; Spaceboy and Dolly Girl Lunch Box). *Suggested action:* display and bundle variant sets; test before assuming sales impact.
- The largest order by units (87,167 units) is 0.80% of all units and only £11,881 (paper cups, plates and pen cases). Customer 13902 (Denmark, dormant for 633 days) placed three of the five largest unit orders.

### Weaknesses in the Phase 6 method
- Value after the first order uses valid sales without partial cancellations, and covers only customers with 365 days of follow-up.
- Model windows are six months; probabilities from one period do not transfer to another.
- Affinity pairs depend on the product set examined (top 150 here, top 30 in SQL); variants dominate the top lift values.
- Country figures use each customer's main country.

## SQL analytics findings (Phase 7)
- Five SQL files (schema and views, KPIs, customer analytics, cohort retention, products and geography) run on SQLite over a star schema (`fact_line`, `dim_customer`, `dim_product`).
- **26 of 26 validation checks passed**: row counts, valid sales, orders, customers, monthly sales, median order value, top-5 countries, RFM recency, frequency, R, F, M and segment for every customer (0 differences), top-1% share, inactivity tiers, pooled retention for months 0 to 22, cohort sizes, second-order timing, product concentration, top products and the top product pair.
- Earlier-phase figures reproduce: pooled retention month 1 and 6 (20.9% and 18.4%), 294 and 1,052 products for 50% and 80% of sales, 30.9% top-1% share, 3,461 / 789 / 1,589 tiers.
- Differences that are definitions, not errors: the SQL second-order shares (46.6% within 90 days, 75.3% within 365) include the December 2009 cohort (951 customers), while Phase 5 (43.3% and 71.2%) excludes it. Use the Phase 5 figures as the headline. Median time to second order is 57 days in SQL (calendar days) and 60 in Phase 5. SQL Jan to Nov growth is +1.8% on valid sales against +1.7% on net sales.

## Data limitations

- Data starts December 2009 and ends 9 December 2011; December 2011 is partial.
- 13.5% of valid sales have no Customer ID and cannot be linked to customers.
- Cancellation matching is rule-based; the source has no link between a credit and its sale.
- Invoice timestamps record invoice creation, not necessarily customer behaviour.
