# Spendwise

Expense tracker built with Flutter and SQLite for INFS4104 (Group 15).

## Features

- Add, edit, search, filter and delete transactions
- Mark spending as needed or not needed
- Monthly budget and per-category budgets
- Weekly and monthly insights with charts
- Custom categories
- Recurring payments that are added automatically when due
- Tablet layout with the list and details side by side

## Run

```bash
flutter pub get
flutter run
```

Runs on Android and iOS. The database is created on first launch with sample data.

## Structure

- `lib/models` – data classes
- `lib/database` – SQLite setup and sample data
- `lib/repositories` – reading and writing each table
- `lib/screens` – app screens, sheets and dialogs
- `lib/widgets` – reusable widgets
