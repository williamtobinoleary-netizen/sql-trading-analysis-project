-- =========================================================
-- Client Trading Activity Review — Solutions
-- Database: trading.db
-- Tables: clients, instruments, trades
-- =========================================================

-- ---------------------------------------------------------
-- Q1: Client overview
-- List all clients along with the number of trades they've made.
-- Include clients with zero trades.
-- LEFT JOIN keeps every client even if they have no matching trades;
-- COUNT(t.trade_id) correctly returns 0 for those (not COUNT(*), which
-- would count 1 due to the joined NULL row).
-- ---------------------------------------------------------
SELECT
    c.client_id,
    c.client_name,
    COUNT(t.trade_id) AS num_trades
FROM clients c
LEFT JOIN trades t ON c.client_id = t.client_id
GROUP BY c.client_id, c.client_name
ORDER BY num_trades DESC;


-- ---------------------------------------------------------
-- Q2: Sector exposure
-- Total notional value traded (quantity * price) per sector.
-- ---------------------------------------------------------
SELECT
    i.sector,
    ROUND(SUM(t.quantity * t.price), 2) AS total_notional
FROM trades t
JOIN instruments i ON t.instrument_id = i.instrument_id
GROUP BY i.sector
ORDER BY total_notional DESC;


-- ---------------------------------------------------------
-- Q3: Top 5 clients by activity
-- Ranked by total notional traded value.
-- ---------------------------------------------------------
SELECT
    c.client_name,
    ROUND(SUM(t.quantity * t.price), 2) AS total_notional
FROM trades t
JOIN clients c ON t.client_id = c.client_id
GROUP BY c.client_id, c.client_name
ORDER BY total_notional DESC
LIMIT 5;


-- ---------------------------------------------------------
-- Q4: Buy vs sell balance per instrument
-- Net demand signal: total BUY value minus total SELL value.
-- CASE WHEN inside SUM lets us split the aggregation by trade_type
-- without needing two separate queries or a self-join.
-- ---------------------------------------------------------
SELECT
    i.ticker,
    i.company_name,
    ROUND(SUM(CASE WHEN t.trade_type = 'BUY' THEN t.quantity * t.price ELSE 0 END), 2) AS total_buy,
    ROUND(SUM(CASE WHEN t.trade_type = 'SELL' THEN t.quantity * t.price ELSE 0 END), 2) AS total_sell,
    ROUND(SUM(CASE WHEN t.trade_type = 'BUY' THEN t.quantity * t.price
                    ELSE -1 * t.quantity * t.price END), 2) AS net_demand
FROM trades t
JOIN instruments i ON t.instrument_id = i.instrument_id
GROUP BY i.instrument_id, i.ticker, i.company_name
ORDER BY net_demand DESC;


-- ---------------------------------------------------------
-- Q5: Monthly trend
-- Total notional traded value per calendar month.
-- substr(trade_date, 1, 7) works because trade_date is stored as
-- ISO format YYYY-MM-DD, so the first 7 characters are 'YYYY-MM'.
-- ---------------------------------------------------------
SELECT
    substr(t.trade_date, 1, 7) AS trade_month,
    ROUND(SUM(t.quantity * t.price), 2) AS total_notional,
    COUNT(*) AS num_trades
FROM trades t
GROUP BY trade_month
ORDER BY trade_month;


-- ---------------------------------------------------------
-- Q6: Inactive clients
-- Clients with an account but zero trades in the period.
-- LEFT JOIN + WHERE t.trade_id IS NULL isolates only the unmatched
-- (i.e. trade-less) rows.
-- ---------------------------------------------------------
SELECT
    c.client_id,
    c.client_name,
    c.account_type,
    c.onboarded_date
FROM clients c
LEFT JOIN trades t ON c.client_id = t.client_id
WHERE t.trade_id IS NULL;


-- ---------------------------------------------------------
-- Q7: Client concentration
-- What % of total trading value comes from the top 3 clients?
-- Uses two CTEs: one for each client's total, one for the grand total,
-- then combines them to calculate a percentage.
-- ---------------------------------------------------------
WITH client_totals AS (
    SELECT
        c.client_id,
        c.client_name,
        SUM(t.quantity * t.price) AS client_total
    FROM trades t
    JOIN clients c ON t.client_id = c.client_id
    GROUP BY c.client_id, c.client_name
),
ranked AS (
    SELECT *,
        RANK() OVER (ORDER BY client_total DESC) AS rank_pos
    FROM client_totals
),
grand_total AS (
    SELECT SUM(client_total) AS total_all_clients FROM client_totals
)
SELECT
    ROUND(SUM(r.client_total), 2) AS top3_total,
    (SELECT total_all_clients FROM grand_total) AS overall_total,
    ROUND(100.0 * SUM(r.client_total) / (SELECT total_all_clients FROM grand_total), 2) AS pct_of_total
FROM ranked r
WHERE r.rank_pos <= 3;


-- ---------------------------------------------------------
-- Q8: Average trade size by sector
-- Which sector has the largest average ticket size?
-- ---------------------------------------------------------
SELECT
    i.sector,
    ROUND(AVG(t.quantity * t.price), 2) AS avg_trade_size,
    COUNT(*) AS num_trades
FROM trades t
JOIN instruments i ON t.instrument_id = i.instrument_id
GROUP BY i.sector
ORDER BY avg_trade_size DESC;
