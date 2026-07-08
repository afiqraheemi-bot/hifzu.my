# HIFZU.my

HIFZU.my is a Laravel-based Quran memorization and murajaah platform with student accounts, hafazan workflows, recitation assessment, missions, and mobile app support.

ZIKRU.my is a separate project and repository. Do not place ZIKRU source code in this repo.

## Tech Stack

- Laravel 12
- PHP 8.2+
- SQLite by default for local development and CI
- Vite 7
- PHPUnit 11
- Flutter mobile app in `mobile/`

## Repository Layout

```text
app/          Laravel application code and modules
config/       Product and framework configuration
database/     Migrations, seeders, factories, SQLite local database
docs/         Architecture, QA, dataset, and product decision records
mobile/       Flutter mobile client
public/       Laravel public web root
resources/    Vite-managed frontend assets and Blade views
routes/       HTTP and console routes
tests/        Feature and unit test suites
```

## Local Development

```bash
composer install
npm install
cp .env.example .env
php artisan key:generate
php artisan migrate
composer run dev
```

## Quality Gates

Run backend tests:

```bash
composer test
```

Build frontend assets:

```bash
npm run build
```

Format PHP code:

```bash
./vendor/bin/pint
```

## Documentation

Key documents live in `docs/`, including architecture notes, Quran dataset reviews, recitation tracking, student account architecture, and beta QA evidence.
