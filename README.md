# Berka Bank Analytics: customer behaviour and credit risk in SQL

End-to-end analysis of a real (anonymised) Czech bank dataset: **4,500 accounts, 5,369 clients, 1.06M transactions, 682 loans (1993-1998)**. Raw CSV files are cleaned, tested, modelled and analysed in layered SQL (DuckDB), with charts built in Python.

## TL;DR

- **New clients take ~6 months to become fully active, then almost nobody leaves.** Only 22% spend in their first full month, 70% by month 3, ~97% from month 6 on. The weak spot is onboarding, not retention.
- **Spending is seasonal:** spend per active client jumps ~55% every January and June (cash withdrawals), followed by a February dip. Month-over-month comparisons are misleading here.
- **20% of clients generate 38% of spending** (RFM "Champions"). A similar-sized "At risk" group brings under 7%.
- **11.1% of loans default.** Card holders default far less (2-6% vs 13.9%), but cards are issued ~2 years after opening, so this reflects client selection, not a card effect.
- **A naive fraud rule mostly catches seasonality:** 56% of "anomalous" withdrawals fall in June.

## Business questions

| # | Question | File |
|---|---|---|
| Q1 | How did the bank grow? New accounts per month, MoM growth | `q01_growth.sql` |
| Q2 | How much did each client spend in the last year, excluding new clients? *(interview-style task)* | `q02_spend_last_year.sql` |
| Q3 | What share of new accounts activate within 30 days? | `q03_activation.sql` |
| Q4 | Retention by yearly cohort and month of account life | `q04_retention.sql` |
| Q5 | Monthly spending trend, 3-month moving average, seasonality | `q05_monthly_spend_trend.sql` |
| Q6 | Which clients go dormant (> 90 days without spending)? | `q06_dormant_clients.sql` |
| Q7 | RFM segmentation of clients | `q07_rfm_segments.sql` |
| Q8 | Which segments have higher loan default rates? | `q08_loan_risk.sql` |
| Q9 | Do card holders spend more? | `q09_spend_by_card.sql` |
| Q10 | Rule-based detection of unusually large withdrawals | `q10_suspicious_transactions.sql` |

Every analysis file starts with the question and the written finding.

## Key findings

### 1. Growth was uneven, with a one-year step change in 1996

![New accounts per month](images/01_new_accounts.png)

Openings fell 61% in 1994, recovered, and doubled in 1996 (1,363 accounts) before dropping 34% in 1997. The jump starts in January 1996 and ends in January 1997, which points to something tied to that calendar year (campaign, pricing). The data does not contain the reason, so this is a hypothesis to check.

### 2. Clients ramp up slowly but then stay

![Activity ramp-up](images/02_activity_rampup.png)

"Active" means the client made at least one debit themselves in the month. Incoming salary or pension and bank fees do not count, otherwise 99.5% of account-months would look active. All yearly cohorts follow the same curve, so the 1996 peak brought *more* clients, not *different* ones. Only 21% of accounts make a client debit within 30 days of opening.

**Implication:** invest in the first 3 months (first payment, card offer, reminders). About 30% of new clients are still not spending by month 3.

### 3. Spending spikes every January and June

![Seasonality](images/03_seasonality.png)

The peaks are driven by cash withdrawals (likely holidays and annual payments). Plan cash availability for these months and compare spending year over year, not month over month.

### 4. Loan risk: card holders default less, but that is not a card effect

![Default by card type](images/04_default_by_card.png)

No card is issued within 30 days of account opening (median: 658 days later), so cards go to clients who have already proven themselves. Regional unemployment has a moderate effect (9.7% default in districts with < 3% unemployment vs ~12.3% above). Accounts that once went > 90 days without spending defaulted on 7 of 10 loans (70%), a possible early-warning signal, but n = 10.

### 5. Other results

- **Q2:** 4,490 clients spent 933M CZK in 1998. Median 163k, mean 208k (skewed by heavy spenders).
- **Q7:** "Champions" + "Loyal" (35% of accounts) = 61% of spending.
- **Q10:** a z-score rule (amount > mean + 4 SD and >= 10k CZK) flags 0.53% of client debits. A first version (3x the account median) flagged 7% and was rejected. Any real rule must account for seasonality.

## Data quality checks

Before analysis, the data was tested (`sql/04_quality_checks/`):

- **Row counts and duplicate keys:** all 8 tables complete, no duplicate IDs.
- **Referential integrity:** all 8 foreign-key relations checked, no orphan records.
- **Balance reconciliation:** for every account, the sum of all movements was compared with the closing balance. 98.3% of accounts match within 1 CZK (interest rounding), the rest within 2.7 CZK. Transaction-level reconciliation failed for ~50% of rows, which revealed that **same-day transactions have no recorded order** (`trans_id` is not chronological).
- **Issues found and handled:**
  - `'?'` instead of values for district 69 (Jesenik), read as NULL;
  - single-space strings in `k_symbol` (53k rows) mapped to NULL;
  - the code `VYBER` used both as a transaction type and as an operation;
  - `birth_number` encodes gender (month + 50 for women) and is auto-detected as an integer, so it is read as text;
  - loan `amount` = duration x monthly payment for every loan, so it is the total repayment, not the principal.
- **NULL logic pitfall:** a flag built with `IN (...)` on a column with NULLs returned NULL, and `NOT flag` silently dropped half of the client transactions (spend understated 5x). Fixed at the source with `COALESCE`.

## Project structure

```
sql/
  01_staging/         one cleaned view per raw table (Czech codes translated, types fixed)
  02_marts/           dim_client, dim_account, fct_transactions, fct_account_month
  03_analysis/        q01 ... q10: one business question per file
  04_quality_checks/  row counts, duplicates, orphans, date ranges, NULLs, balance reconciliation
scripts/
  make_charts.py      builds the charts in images/
images/               charts used in this README
data/raw/             source CSVs (not committed, see below)
```

`fct_account_month` is an account x month grid (`generate_series`) that keeps months without activity, which is required for correct retention and dormancy metrics.

## How to run

1. Download the [Berka dataset](https://www.kaggle.com/search?q=berka+dataset) (8 CSV files, `;`-separated) into `data/raw/`.
2. Install [DuckDB](https://duckdb.org/) and run from the project root:
   ```
   duckdb berka.duckdb
   .read sql/01_staging/stg_account.sql
   ...                      -- all staging files, then the marts in this order:
   .read sql/02_marts/dim_client.sql
   .read sql/02_marts/dim_account.sql
   .read sql/02_marts/fct_transactions.sql
   .read sql/02_marts/fct_account_month.sql
   .read sql/03_analysis/q01_growth.sql
   ```
3. Charts: `pip install duckdb matplotlib`, then `python scripts/make_charts.py`.

## Limitations

- Data ends on 1998-12-31, which is used as "today" in all calculations.
- No information on closed accounts, so the lack of churn may partly be survivorship bias.
- No marketing, pricing or income data, so causes of observed patterns are hypotheses.
- Several segments are small (< 150 loans), so differences of 1-2 percentage points are within noise.

## Tools and techniques

DuckDB SQL: CTEs, window functions (`LAG`, `NTILE`, moving averages with `ROWS BETWEEN`, `LAST_VALUE ... IGNORE NULLS`), conditional aggregation and pivoting, anti-joins for integrity checks, `generate_series`. Python (matplotlib) for charts. Git / GitHub.
