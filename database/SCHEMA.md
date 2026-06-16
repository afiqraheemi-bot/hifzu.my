# Hifzu Final Database Schema

All Hifzu domain tables use UUID primary keys, timezone-aware timestamps, soft deletes, audit-user references, foreign keys, and query-oriented indexes.

## Domain Tables

### `users`

Parent, teacher, and administrator accounts. Stores credentials, verification state, role, and account status.

### `children`

Child learning profiles owned by a user. Stores learning level, XP totals, and streak summaries.

### `missions`

Learning goals assigned to a child. Stores mission type, lifecycle status, targets, reward, and schedule.

### `mission_surahs`

Ordered Surah and ayah ranges belonging to a mission.

### `surahs`

Canonical Surah reference data including Quran order, names, revelation type, and ayah count.

### `ayahs`

Canonical ayah reference data including Uthmani text, translation, juz, page, and audio URL.

### `hafazan_sessions`

Session-level Hafazan records. Stores the selected range, duration, repetition totals, accuracy, mistakes, XP, and lifecycle timestamps.

### `hafazan_attempts`

Per-ayah attempt ledger for a Hafazan session. Stores attempt order, type, recall result, accuracy, mistakes, repetitions, duration, and optional metadata.

### `memorization_bank`

One current memory record per child and ayah. Stores memorization status, retention, recall counts, spaced-repetition values, and the latest Hafazan session.

### `mastery_scores`

One aggregate mastery record per child and Surah. Stores Hafazan, retention, Murajaah, and overall scores with mastery level and ayah totals.

### `murajaah_sessions`

Revision sessions generated from due or weak Bank Hafazan items. Stores range, type, schedule, result, duration, mistakes, and XP.

### `subscriptions`

Current and historical user subscription records. Provider identifiers are retained here; there is no separate payment ledger in the final schema.

### `xp_logs`

Immutable-style XP transaction history with polymorphic source references and the resulting balance.

### `badges`

Badges earned by a child, including badge code, presentation data, category, threshold, and earned timestamp.

## Relationships

```mermaid
erDiagram
    USERS ||--o{ CHILDREN : owns
    USERS ||--o{ SUBSCRIPTIONS : subscribes

    CHILDREN ||--o{ MISSIONS : receives
    MISSIONS ||--|{ MISSION_SURAHS : contains
    SURAHS ||--o{ MISSION_SURAHS : targets

    SURAHS ||--|{ AYAHS : contains

    CHILDREN ||--o{ HAFAZAN_SESSIONS : performs
    MISSIONS o|--o{ HAFAZAN_SESSIONS : guides
    SURAHS ||--o{ HAFAZAN_SESSIONS : covers
    HAFAZAN_SESSIONS ||--o{ HAFAZAN_ATTEMPTS : records
    AYAHS ||--o{ HAFAZAN_ATTEMPTS : attempted

    CHILDREN ||--o{ MEMORIZATION_BANK : owns
    AYAHS ||--o{ MEMORIZATION_BANK : tracked
    HAFAZAN_SESSIONS o|--o{ MEMORIZATION_BANK : latest_source

    CHILDREN ||--o{ MURAJAAH_SESSIONS : performs
    SURAHS ||--o{ MURAJAAH_SESSIONS : covers

    CHILDREN ||--o{ MASTERY_SCORES : achieves
    SURAHS ||--o{ MASTERY_SCORES : measured_for

    CHILDREN ||--o{ XP_LOGS : earns
    MISSIONS o|--o{ XP_LOGS : rewards
    CHILDREN ||--o{ BADGES : earns
```

## Shared Audit Columns

Every domain table contains:

```text
created_by UUID NULL -> users.id
updated_by UUID NULL -> users.id
deleted_by UUID NULL -> users.id
created_at TIMESTAMPTZ NULL
updated_at TIMESTAMPTZ NULL
deleted_at TIMESTAMPTZ NULL
```

## Laravel Infrastructure Tables

The application also uses framework-owned tables that are not part of the Hifzu domain model:

- `personal_access_tokens` for Laravel Sanctum
- `cache` and `cache_locks`
- `jobs`, `job_batches`, and `failed_jobs`
- `migrations`
