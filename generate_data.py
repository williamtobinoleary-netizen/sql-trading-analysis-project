"""
Generates the synthetic dataset used in trading.db.
Included for transparency — shows how the sample data was built.
Not required to run the project; trading.db is already included.
"""
import sqlite3
import random
from datetime import date, timedelta

conn = sqlite3.connect('trading.db')
cur = conn.cursor()

cur.executescript('''
DROP TABLE IF EXISTS trades;
DROP TABLE IF EXISTS instruments;
DROP TABLE IF EXISTS clients;

CREATE TABLE clients (
    client_id INTEGER PRIMARY KEY,
    client_name TEXT NOT NULL,
    account_type TEXT NOT NULL,
    onboarded_date TEXT NOT NULL
);

CREATE TABLE instruments (
    instrument_id INTEGER PRIMARY KEY,
    ticker TEXT NOT NULL,
    company_name TEXT NOT NULL,
    sector TEXT NOT NULL
);

CREATE TABLE trades (
    trade_id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    instrument_id INTEGER NOT NULL,
    trade_date TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    price REAL NOT NULL,
    trade_type TEXT NOT NULL CHECK (trade_type IN ('BUY','SELL')),
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (instrument_id) REFERENCES instruments(instrument_id)
);
''')

client_names = [
    "Ashcombe Capital", "Brindle Wealth Partners", "Cavendish Family Office",
    "Delridge Asset Management", "Ellison & Co Investments", "Fenwick Pension Trust",
    "Greymoor Capital", "Hartswood Advisory", "Ironbridge Investments",
    "Juniper Wealth Group", "Kestrel Capital Partners", "Larkspur Asset Trust",
    "Marchbanks Family Office", "Northgate Investment Group", "Oakfield Capital"
]
account_types = ["Retail", "Institutional", "Wealth Management"]

clients = []
start = date(2023,1,1)
for i, name in enumerate(client_names, start=1):
    onboarded = start + timedelta(days=random.randint(0, 700))
    clients.append((i, name, random.choice(account_types), onboarded.isoformat()))
cur.executemany("INSERT INTO clients VALUES (?,?,?,?)", clients)

instruments = [
    (1,'AAPL','Apple Inc','Technology'),
    (2,'MSFT','Microsoft Corp','Technology'),
    (3,'GOOGL','Alphabet Inc','Technology'),
    (4,'JPM','JPMorgan Chase','Financials'),
    (5,'GS','Goldman Sachs','Financials'),
    (6,'LSEG','London Stock Exchange Group','Financials'),
    (7,'XOM','ExxonMobil','Energy'),
    (8,'SHEL','Shell PLC','Energy'),
    (9,'BP','BP PLC','Energy'),
    (10,'JNJ','Johnson & Johnson','Healthcare'),
    (11,'PFE','Pfizer Inc','Healthcare'),
    (12,'AZN','AstraZeneca','Healthcare'),
    (13,'KO','Coca-Cola Co','Consumer Goods'),
    (14,'PG','Procter & Gamble','Consumer Goods'),
    (15,'ULVR','Unilever PLC','Consumer Goods'),
]
cur.executemany("INSERT INTO instruments VALUES (?,?,?,?)", instruments)

random.seed(7)
trades = []
period_start = date(2026,1,1)
period_end = date(2026,7,29)
days_range = (period_end - period_start).days

active_clients = [c[0] for c in clients if c[0] not in (13, 15)]

for _ in range(400):
    client_id = random.choice(active_clients)
    instrument_id = random.choice(instruments)[0]
    trade_date = period_start + timedelta(days=random.randint(0, days_range))
    quantity = random.choice([10,25,50,100,250,500,1000])
    price = round(random.uniform(20, 480), 2)
    trade_type = random.choices(['BUY','SELL'], weights=[0.55,0.45])[0]
    trades.append((client_id, instrument_id, trade_date.isoformat(), quantity, price, trade_type))

cur.executemany(
    "INSERT INTO trades (client_id, instrument_id, trade_date, quantity, price, trade_type) VALUES (?,?,?,?,?,?)",
    trades
)

conn.commit()
conn.close()
print(f"Created: {len(clients)} clients, {len(instruments)} instruments, {len(trades)} trades")
