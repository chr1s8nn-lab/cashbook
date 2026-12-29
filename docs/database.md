# Cashbook Database Design

Cashbook saves data on the phone for offline use. The current Android version uses local storage inside the application. This document describes the data model in database form, so the structure is clear for future SQLite, PocketBase or cloud versions.

The full SQL table definitions are available in [tables.sql](tables.sql).

## Schema Diagram

```mermaid
erDiagram
    CURRENCIES ||--o{ ACCOUNTS : "currency_code"
    CURRENCIES ||--o{ TRANSACTIONS : "currency_code"
    CURRENCIES ||--o{ BUDGETS : "currency_code"
    CURRENCIES ||--o{ GOALS : "currency_code"
    CURRENCIES ||--o{ BILLS : "currency_code"
    CURRENCIES ||--o{ KHATA_PARTIES : "currency_code"
    ACCOUNTS ||--o{ TRANSACTIONS : "account_id"
    ACCOUNTS ||--o{ TRANSFERS : "from_account_id"
    ACCOUNTS ||--o{ TRANSFERS : "to_account_id"
    CATEGORIES ||--o{ TRANSACTIONS : "category_id"
    CATEGORIES ||--o{ BUDGETS : "category_id"
    CATEGORIES ||--o{ CATEGORIES : "parent_id"
    KHATA_PARTIES ||--o{ KHATA_ENTRIES : "party_id"
    ACCOUNTS ||--o{ KHATA_ENTRIES : "ledger_account_id"
    TRANSACTIONS ||--o{ ATTACHMENTS : "transaction_id"
    TAGS ||--o{ TRANSACTION_TAGS : "tag_id"
    TRANSACTIONS ||--o{ TRANSACTION_TAGS : "transaction_id"

    ACCOUNTS {
        text id PK
        text name
        text type
        text bank_name
        text country
        text currency_code FK
        numeric opening_balance
        numeric current_balance
        boolean is_active
        datetime created_at
        datetime updated_at
    }
    TRANSACTIONS {
        text id PK
        text account_id FK
        text category_id FK
        text type
        numeric amount
        text currency_code FK
        date transaction_date
        text payee
        text note
        text payment_method
        boolean is_recurring
        datetime created_at
        datetime updated_at
    }
    TRANSFERS {
        text id PK
        text from_account_id FK
        text to_account_id FK
        numeric amount_out
        numeric amount_in
        date transfer_date
        text note
        datetime created_at
    }
    CATEGORIES {
        text id PK
        text name
        text type
        text parent_id FK
        text icon
        text colour
    }
    BUDGETS {
        text id PK
        text category_id FK
        text currency_code FK
        numeric limit_amount
        text period
        date start_date
        date end_date
    }
    GOALS {
        text id PK
        text name
        text currency_code FK
        numeric target_amount
        numeric saved_amount
        date target_date
    }
    BILLS {
        text id PK
        text name
        text currency_code FK
        numeric amount
        date due_date
        text repeat_rule
        boolean is_paid
    }
    KHATA_PARTIES {
        text id PK
        text name
        text phone
        text type
        text currency_code FK
        numeric opening_balance
    }
    KHATA_ENTRIES {
        text id PK
        text party_id FK
        text ledger_account_id FK
        text direction
        numeric amount
        date entry_date
        date due_date
        text note
    }
    CURRENCIES {
        text code PK
        text name
        text country
        text symbol
        integer decimal_places
    }
    ATTACHMENTS {
        text id PK
        text transaction_id FK
        text file_name
        text file_type
        datetime created_at
    }
    TAGS {
        text id PK
        text name
    }
    TRANSACTION_TAGS {
        text transaction_id FK
        text tag_id FK
    }
```

## Tables

Accounts hold cash, bank, card, investment, crypto, property, vehicle and loan accounts. Each account has one currency and an opening balance.

Transactions hold income and expense entries. Every transaction belongs to one account and one category, and stores its own currency.

Transfers move money between accounts. Amount out and amount in are separate, so different currencies are handled correctly.

Categories are used for income, expense and budgets. A category can have a parent category.

Budgets set a monthly limit for a category in one currency.

Goals track savings targets and saved amounts.

Bills track recurring payments, due dates and paid status.

Khata parties are customers and suppliers. Khata entries record you gave and you got amounts, with running balance, due date and optional link to a cash or bank ledger.

Currencies support every country currency, with correct decimal places per currency. Totals and balances are kept separate per currency, never mixed.

## Balance Rules

Account balance equals opening balance plus income minus expense plus transfers in minus transfers out.

Net worth equals total assets minus total debts, calculated separately for each currency.

Khata balance for a party equals opening balance plus you gave minus you got. Positive balance means amount to receive. Negative balance means amount to pay.

## Future Storage

The same model can move to SQLite on Android, PocketBase for a web version, or a cloud database later, without changing the meaning of the data.
