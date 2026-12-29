-- Cashbook database schema
-- Local first personal finance, khata, budgets, goals and bills

CREATE TABLE currencies (
    code TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    country TEXT,
    symbol TEXT,
    decimal_places INTEGER NOT NULL DEFAULT 2
);

CREATE TABLE accounts (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    bank_name TEXT,
    country TEXT,
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    opening_balance NUMERIC NOT NULL DEFAULT 0,
    current_balance NUMERIC NOT NULL DEFAULT 0,
    is_active INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE categories (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    parent_id TEXT REFERENCES categories(id),
    icon TEXT,
    colour TEXT
);

CREATE TABLE transactions (
    id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL REFERENCES accounts(id),
    category_id TEXT REFERENCES categories(id),
    type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    amount NUMERIC NOT NULL CHECK (amount >= 0),
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    transaction_date TEXT NOT NULL,
    payee TEXT,
    note TEXT,
    payment_method TEXT,
    is_recurring INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE transfers (
    id TEXT PRIMARY KEY,
    from_account_id TEXT NOT NULL REFERENCES accounts(id),
    to_account_id TEXT NOT NULL REFERENCES accounts(id),
    amount_out NUMERIC NOT NULL CHECK (amount_out >= 0),
    amount_in NUMERIC NOT NULL CHECK (amount_in >= 0),
    transfer_date TEXT NOT NULL,
    note TEXT,
    created_at TEXT NOT NULL
);

CREATE TABLE budgets (
    id TEXT PRIMARY KEY,
    category_id TEXT NOT NULL REFERENCES categories(id),
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    limit_amount NUMERIC NOT NULL CHECK (limit_amount >= 0),
    period TEXT NOT NULL DEFAULT 'monthly',
    start_date TEXT,
    end_date TEXT
);

CREATE TABLE goals (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    target_amount NUMERIC NOT NULL CHECK (target_amount >= 0),
    saved_amount NUMERIC NOT NULL DEFAULT 0,
    target_date TEXT
);

CREATE TABLE bills (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    amount NUMERIC NOT NULL CHECK (amount >= 0),
    due_date TEXT NOT NULL,
    repeat_rule TEXT,
    is_paid INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE khata_parties (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT,
    type TEXT NOT NULL CHECK (type IN ('customer', 'supplier')),
    currency_code TEXT NOT NULL REFERENCES currencies(code),
    opening_balance NUMERIC NOT NULL DEFAULT 0
);

CREATE TABLE khata_entries (
    id TEXT PRIMARY KEY,
    party_id TEXT NOT NULL REFERENCES khata_parties(id),
    ledger_account_id TEXT REFERENCES accounts(id),
    direction TEXT NOT NULL CHECK (direction IN ('gave', 'got')),
    amount NUMERIC NOT NULL CHECK (amount >= 0),
    entry_date TEXT NOT NULL,
    due_date TEXT,
    note TEXT
);

CREATE TABLE attachments (
    id TEXT PRIMARY KEY,
    transaction_id TEXT NOT NULL REFERENCES transactions(id),
    file_name TEXT NOT NULL,
    file_type TEXT,
    created_at TEXT NOT NULL
);

CREATE TABLE tags (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE transaction_tags (
    transaction_id TEXT NOT NULL REFERENCES transactions(id),
    tag_id TEXT NOT NULL REFERENCES tags(id),
    PRIMARY KEY (transaction_id, tag_id)
);

CREATE INDEX idx_transactions_account_date ON transactions(account_id, transaction_date);
CREATE INDEX idx_transactions_category ON transactions(category_id);
CREATE INDEX idx_transactions_currency ON transactions(currency_code);
CREATE INDEX idx_khata_entries_party ON khata_entries(party_id, entry_date);
CREATE INDEX idx_bills_due_date ON bills(due_date);
