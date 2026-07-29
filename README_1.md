# Client Trading Activity Review — SQL Project

A self-contained SQL project analysing simulated brokerage trading data across
15 clients, 15 instruments, and 400 trades. Framed as a data analyst task from
a Markets Data & Analytics team, covering client engagement, sector exposure,
and concentration risk.

## Contents

| File | Description |
|---|---|
| `PROJECT_BRIEF.md` | The task brief and evaluation criteria |
| `QUESTIONS.md` | The 8 business questions being answered |
| `schema.sql` | Table definitions (`clients`, `instruments`, `trades`) |
| `trading.db` | SQLite database containing the sample dataset |
| `solutions.sql` | All queries, commented, answering each business question |

## Skills demonstrated

- `JOIN` (inner and left) across a 3-table relational schema
- `GROUP BY` with aggregate functions (`SUM`, `AVG`, `COUNT`)
- `CASE WHEN` inside aggregates to split data by category in one pass
- Common Table Expressions (`WITH`) and window functions (`RANK() OVER`)
- Handling edge cases: clients with zero trades, percentage-of-total
  calculations, date-string grouping

## How to run it

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/) (or use the
   `sqlite3` CLI)
2. Open `trading.db`
3. Go to the **Execute SQL** tab and paste in queries from `solutions.sql`,
   or run the whole file:
   ```
   sqlite3 trading.db < solutions.sql
   ```

## Sample question and answer

**Q7: What percentage of total trading value comes from the top 3 clients?**

```sql
WITH client_totals AS (
    SELECT c.client_id, c.client_name, SUM(t.quantity * t.price) AS client_total
    FROM trades t
    JOIN clients c ON t.client_id = c.client_id
    GROUP BY c.client_id, c.client_name
),
ranked AS (
    SELECT *, RANK() OVER (ORDER BY client_total DESC) AS rank_pos
    FROM client_totals
),
grand_total AS (
    SELECT SUM(client_total) AS total_all_clients FROM client_totals
)
SELECT
    ROUND(SUM(r.client_total), 2) AS top3_total,
    ROUND(100.0 * SUM(r.client_total) / (SELECT total_all_clients FROM grand_total), 2) AS pct_of_total
FROM ranked r
WHERE r.rank_pos <= 3;
```

**Result:** the top 3 clients account for ~32% of all trading value —
a useful, simple concentration-risk indicator.

---

*Note: all data in this project is synthetically generated for practice
purposes and does not represent any real clients, accounts, or trades.*
