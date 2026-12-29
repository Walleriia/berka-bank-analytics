"""Build the README charts from berka.duckdb.

Run from the project root after all staging and mart files were executed:
    pip install duckdb matplotlib
    python scripts/make_charts.py
Charts are written to images/.
"""
import os
import datetime as dt
import duckdb
import matplotlib.pyplot as plt
import matplotlib.ticker as mtick

DB = "berka.duckdb"
OUT = "images"
os.makedirs(OUT, exist_ok=True)

BLUE = "#257de0"      # main series
GRAY = "#b5b5b5"      # context marks
TEXT = "#191919"
TEXT2 = "#666666"
GRID = "#e6e6e6"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 10,
    "axes.edgecolor": GRID,
    "axes.labelcolor": TEXT2,
    "xtick.color": TEXT2,
    "ytick.color": TEXT2,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "axes.grid.axis": "y",
    "grid.color": GRID,
    "grid.linewidth": 0.8,
    "axes.axisbelow": True,
    "figure.dpi": 150,
})


def title(ax, main, sub):
    ax.set_title(main, loc="left", fontsize=13, fontweight="bold", color=TEXT, pad=22)
    ax.text(0, 1.02, sub, transform=ax.transAxes, fontsize=9.5, color=TEXT2)


con = duckdb.connect(DB, read_only=True)

# 1. New accounts per month (Q1)
rows = con.sql("""
    SELECT CAST(date_trunc('month', opened_at) AS DATE) AS month, COUNT(*) AS n
    FROM dim_account GROUP BY 1 ORDER BY 1
""").fetchall()
months, n = zip(*rows)
fig, ax = plt.subplots(figsize=(9, 4))
ax.axvspan(dt.date(1996, 1, 1), dt.date(1997, 1, 1), color="#eef4fc", zorder=0)
ax.plot(months, n, color=BLUE, linewidth=2)
ax.text(dt.date(1996, 7, 1), max(n) * 1.07, "1996: openings doubled", ha="center",
        color=TEXT, fontsize=9)
ax.set_ylim(0, max(n) * 1.15)
ax.set_ylabel("New accounts")
title(ax, "Account openings per month, 1993-1997",
      "Growth was uneven - the 1996 peak starts and ends exactly at the year boundaries")
fig.tight_layout()
fig.savefig(f"{OUT}/01_new_accounts.png")
plt.close(fig)

# 2. Activity ramp-up by month of account life (Q4)
rows = con.sql("""
    WITH spenders AS (
        SELECT account_id, trans_month AS m
        FROM fct_transactions
        WHERE transaction_type = 'debit' AND NOT is_bank_generated
        GROUP BY 1, 2
    )
    SELECT am.months_since_open,
           AVG((s.account_id IS NOT NULL)::INT) AS share
    FROM fct_account_month am
    LEFT JOIN spenders s ON am.account_id = s.account_id AND am.month = s.m
    WHERE am.months_since_open BETWEEN 0 AND 24
    GROUP BY 1 ORDER BY 1
""").fetchall()
k, share = zip(*rows)
fig, ax = plt.subplots(figsize=(9, 4))
ax.plot(k, share, color=BLUE, linewidth=2, marker="o", markersize=4)
for x in (1, 3, 6):
    ax.annotate(f"{share[x]:.0%}", (x, share[x]), textcoords="offset points",
                xytext=(8, -12), color=TEXT, fontsize=9)
ax.set_ylim(0, 1.05)
ax.yaxis.set_major_formatter(mtick.PercentFormatter(1.0))
ax.set_xlabel("Months since account opening")
ax.set_ylabel("Accounts with client spending")
title(ax, "New clients ramp up over ~6 months, then almost nobody drops off",
      "Share of accounts with at least one client-initiated debit in the month")
fig.tight_layout()
fig.savefig(f"{OUT}/02_activity_rampup.png")
plt.close(fig)

# 3. Seasonality of spend per active client (Q5)
rows = con.sql("""
    WITH m AS (
        SELECT trans_month,
               SUM(transaction_amount) / COUNT(DISTINCT account_id) AS per_client
        FROM fct_transactions
        WHERE transaction_type = 'debit' AND NOT is_bank_generated
          AND YEAR(trans_month) BETWEEN 1996 AND 1998
        GROUP BY 1
    )
    SELECT MONTH(trans_month) AS mo, AVG(per_client) FROM m GROUP BY 1 ORDER BY 1
""").fetchall()
mo, val = zip(*rows)
labels = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
colors = [BLUE if m in (1, 6) else GRAY for m in mo]
fig, ax = plt.subplots(figsize=(9, 4))
bars = ax.bar(labels, val, color=colors, width=0.7)
for b, m in zip(bars, mo):
    if m in (1, 6):
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() * 1.01,
                f"{b.get_height()/1000:.0f}k", ha="center", va="bottom",
                color=TEXT, fontsize=9)
ax.yaxis.set_major_formatter(mtick.FuncFormatter(lambda v, _: f"{v/1000:.0f}k"))
ax.set_ylabel("CZK per active client")
title(ax, "Spending spikes every January and June",
      "Average monthly client spend per active client, 1996-1998 (driven by cash withdrawals)")
fig.tight_layout()
fig.savefig(f"{OUT}/03_seasonality.png")
plt.close(fig)

# 4. Loan default rate by card type (Q8)
rows = con.sql("""
    SELECT COALESCE(card_type, 'no card') AS card, COUNT(*) AS n,
           AVG(loan_is_default::INT) AS rate
    FROM dim_account WHERE has_loan
    GROUP BY 1
    ORDER BY CASE card WHEN 'no card' THEN 0 WHEN 'junior' THEN 1
                       WHEN 'classic' THEN 2 ELSE 3 END
""").fetchall()
card, cnt, rate = zip(*rows)
fig, ax = plt.subplots(figsize=(9, 4))
bars = ax.bar([f"{c}\n(n={x})" for c, x in zip(card, cnt)], rate,
              color=[BLUE] + [GRAY] * (len(card) - 1), width=0.6)
for b in bars:
    ax.text(b.get_x() + b.get_width() / 2, b.get_height() * 1.02,
            f"{round(b.get_height() * 100 + 1e-9, 1)}%", ha="center", va="bottom", color=TEXT, fontsize=9)
ax.yaxis.set_major_formatter(mtick.PercentFormatter(1.0, decimals=0))
ax.set_ylim(0, max(rate) * 1.25)
ax.set_ylabel("Loans in default")
title(ax, "Borrowers without a card default far more often",
      "Default rate by card type, 682 loans - likely client selection, not a card effect")
fig.tight_layout()
fig.savefig(f"{OUT}/04_default_by_card.png")
plt.close(fig)

print("Charts saved to", OUT)
