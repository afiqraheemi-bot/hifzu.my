# Hifzu Laravel Modules

## Module Layout

```text
app/Modules/{Module}/
├── Application/
│   ├── Actions/
│   └── DTOs/
├── Domain/
│   ├── Entities/
│   ├── Enums/
│   ├── Events/
│   ├── Exceptions/
│   ├── Repositories/
│   └── Services/
├── Infrastructure/
│   ├── Models/
│   ├── Repositories/
│   └── Services/
├── Presentation/
│   └── Http/
│       ├── Controllers/
│       ├── Requests/
│       └── Resources/
├── Providers/
├── routes/
└── Tests/
    ├── Feature/
    └── Unit/
```

## Dependency Direction

```text
Presentation -> Application -> Domain
Infrastructure -------------> Domain
```

- Domain contains business rules and interfaces. It must not depend on Laravel, Eloquent, HTTP, or external SDKs.
- Application coordinates actions, transactions, authorization, and domain services.
- Infrastructure implements repository and external-service interfaces.
- Presentation owns controllers, Form Requests, API Resources, and routes.
- Modules communicate through explicit application contracts or domain events, not another module's Eloquent model.

## Modules

| Module | Ownership |
|---|---|
| Auth | Login, registration, Sanctum sessions, password and email verification |
| Child | Child profiles, ownership, active profile selection |
| Mission | Mission lifecycle, Surah targets, progress and rewards |
| Hafazan | Quran references and memorization sessions |
| Murajaah | Revision queue, revision sessions and spaced repetition |
| BankHafazan | Per-ayah retention state and review scheduling |
| Dashboard | Read-optimized progress, activity and mastery projections |
| Subscription | Plans, subscription lifecycle, entitlements and billing-provider references |
| AI | Recitation assessment and learning recommendations |

## Registration

Register `App\Providers\ModulesServiceProvider::class` in Laravel 12's `bootstrap/providers.php` after the Laravel application scaffold is present.

## Cross-Module Rules

- Auth may expose an authenticated user identifier but does not own child learning rules.
- Hafazan writes completed results through Bank Hafazan application contracts.
- Bank Hafazan emits retention changes consumed by Murajaah and Dashboard.
- Murajaah updates Bank Hafazan after a completed review.
- Mission consumes Hafazan and Murajaah completion events to update progress.
- Dashboard performs read-only composition and never mutates learning state.
- Subscription exposes entitlement checks; feature modules do not call payment providers directly.
- AI suggestions remain advisory. Hafazan and Murajaah own final score and schedule changes.

## AI Boundary

The AI module must isolate provider-specific SDKs in `Infrastructure/Services`. Domain contracts should use Hifzu concepts such as `RecitationAssessment` and `LearningRecommendation`, not vendor response objects. Audio and child data must not be logged or retained beyond the configured privacy policy.
