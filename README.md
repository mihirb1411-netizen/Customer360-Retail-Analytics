# Customer360: Customer Segmentation and Retention Analytics

Who are the customers of a UK online gift-ware wholesaler, which ones carry the revenue, and which are drifting away? This project cleans two years of transactions, segments customers, measures retention and inactivity, and turns the results into tested-next-step recommendations. Everything is computed from the real dataset; nothing is simulated, and no campaign uplift or saving is assumed.

## Headline results (all measured)
- £19.1M valid product sales, 39,258 orders, 5,839 identified customers. January to November 2011 sales were +1.8% on 2010: flat, with a strong autumn peak.
- **Champions are 26% of customers and 72% of customer revenue. The top 1% (58 customers) hold 31%.**
- About 21% of a customer cohort buys again one month after the first purchase and 18% twelve months after. Median time to a second order is 60 days.
- 41% of customers have not bought in 180 days, but about one in three of them bought again in backtests, so the project reports *observed inactivity* (Active, Inactive 181 to 365 days, Dormant over 365 days), never "churn".
- Four lapsed key accounts hold £189k of past revenue and are the first candidates for personal outreach.

See `reports/final_report.md` and `reports/recommendations.md`.

## Repository layout
```
notebooks/   01 acquisition | 02 data quality and cleaning | 03 EDA | 04 RFM | 05 cohorts and inactivity | 06 advanced analytics | 07 SQL
sql/         01_schema_views | 02_kpis_revenue | 03_customer_analytics | 04_cohort_retention | 05_products_geography
dashboard/   customer360_dashboard.html (interactive, three pages, opens in any browser)
docs/        index.html (same dashboard, for GitHub Pages) | data_dictionary.md
powerbi/     data model, DAX measures and build steps (template, see note inside)
reports/     final_report.md | recommendations.md | analytical_findings.md | figures/
data/        raw, processed, exports (not committed; see below)
```

## Live dashboard
With GitHub Pages enabled (Settings → Pages → Deploy from branch → `main` → `/docs`), the dashboard is served at `https://<your-username>.github.io/Customer360-Retail-Analytics/`.

## Data and attribution
Dataset: **Online Retail II**, UCI Machine Learning Repository, https://doi.org/10.24432/C5CG6D. Licence **CC BY 4.0** (see `NOTICE.md`). Creator: Daqing Chen (2019). Code is MIT-licensed (`LICENSE`). The raw file is large and is **not** in this repository: download it from the link above (notebook 01 does this in Colab and writes it to `data/raw/`). Processed Parquet files and the SQLite database are also excluded by `.gitignore`.

## How to run
1. Open the notebooks in Google Colab, in order `01` to `07`. Each mounts Google Drive and uses `MyDrive/Customer360-Retail-Analytics/`.
2. Runtime → Run all in each notebook. Every notebook ends with validation checks and saves a summary in `reports/`.
3. Notebook 06 writes `dashboard_data.json` and CSV exports to `data/exports/`; notebook 07 writes the SQL files to `sql/` and prints `SQL VALIDATION: 26 of 26 checks passed`.

## Method in brief
| Step | What was done |
|---|---|
| Cleaning | Every row accounted for (1,067,371 = 22,523 overlap + 6,045 excluded + 1,038,803 clean). Cancellations, reversed sales, postage and test codes classified, not blindly deleted. Outliers flagged, not removed. |
| Revenue definitions | Valid sales = product sales minus sales later fully reversed. Customer revenue also deducts partial cancellations. Customers without an ID (13.5% of sales) are excluded from customer analysis. |
| RFM | Snapshot 10 Dec 2011; percentile-rank scores 1 to 5 (ties share a score); ten ordered segment rules. |
| Cohorts | Cohort = month of first valid purchase; December 2009 cohort shown separately (includes existing customers); partial December 2011 excluded. |
| Inactivity | Thresholds chosen by backtest at two earlier dates, not by assumption. |
| Model (optional) | Repeat-purchase ranking trained on one period, tested on a later one; kept only because it beat a days-since-last-purchase rule. |
| SQL | Star schema in SQLite; window functions for RFM, cohorts, month-over-month change. 26 of 26 checks match pandas. |

## Limitations
Two years of data; December 2011 is partial; cancellations matched by rules; early-2010 "new" customers include earlier buyers; segments are relative to this dataset; no cost or buyer-type data. Details in `reports/final_report.md`.

## Figures
Charts are saved by the notebooks in Drive at `reports/figures/`. Copy that folder into `reports/figures/` here to show them in the repository.
