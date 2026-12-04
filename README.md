# Spendwise

Expense tracker built with Flutter and SQLite for INFS4104 (Group 15).

## Features

- Add, edit, search, filter and delete transactions
- Mark spending as needed or not needed
- Monthly budget and per-category budgets
- Weekly and monthly insights
- Custom categories
- Recurring payments that are added automatically when due

## Run

```bash
flutter pub get
flutter run
```

Runs on Android and iOS. The database is created on first launch with sample data. Use Settings > Clear all data to start empty.

## Structure

- `lib/models` – data classes
- `lib/database` – `DatabaseHelper` (SQLite tables and queries) and sample data
- `lib/screens` – app screens and forms
- `lib/widgets` – reusable widgets
- `lib/utils` – date formatting and spending totals
