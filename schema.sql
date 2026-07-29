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


