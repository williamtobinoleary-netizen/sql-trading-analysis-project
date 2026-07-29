# Data Analyst Task: Client Trading Activity Review

**Team:** Markets Data & Analytics
**Assigned to:** Junior Analyst (Intern)
**Deadline:** End of week

## Background

Our brokerage platform logs every client trade across a range of instruments and sectors.
The Risk and Client Coverage teams have asked for a first-pass analysis of trading activity
over the last two quarters to support an internal review of client engagement and
concentration risk.

You've been given read access to three tables in the trading database:

- `clients` — client account records
- `instruments` — tradable securities and their sector classification
- `trades` — individual buy/sell trade records linked to clients and instruments

## Your task

Using SQL only, answer the business questions listed in `QUESTIONS.md`. Your queries
should be saved in `solutions.sql`, each one clearly labeled with the question it answers.

You do not need to build a dashboard or visualisation — the deliverable is a set of
clean, correct, well-commented SQL queries. Write queries as if a colleague with no
context needs to read and rerun them later.

## Notes on the data

- Trade amounts (`quantity * price`) represent notional value, not P&L.
- Some clients have no trades in the period — this is expected and relevant to Q6.
- `trade_type` is either `BUY` or `SELL`.
- All monetary values are in GBP.

## Evaluation criteria

- Correctness of results
- Appropriate use of JOINs, GROUP BY, and aggregate functions
- Readability (formatting, aliasing, comments)
- Handling of edge cases (nulls, clients with no activity, etc.)
