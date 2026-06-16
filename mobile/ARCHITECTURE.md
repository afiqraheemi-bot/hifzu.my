# Hifzu Mobile Architecture

## Structure

```text
lib/
├── app/
│   ├── app.dart
│   └── router/
│       ├── app_router.dart
│       ├── app_routes.dart
│       └── app_shell.dart
├── core/
│   ├── config/
│   ├── network/
│   │   └── interceptors/
│   ├── storage/
│   └── widgets/
└── features/
    ├── auth/
    ├── child/
    ├── mission/
    ├── hafazan/
    ├── bank_hafazan/
    ├── murajaah/
    ├── dashboard/
    └── premium/
```

Every feature follows this dependency direction:

```text
presentation -> application -> domain <- data
                            core
```

## Layer Responsibilities

### Domain

- Immutable business entities.
- Repository interfaces.
- Pure business rules and use cases.
- No Flutter, Dio, JSON, or storage dependencies in repository interfaces.

### Data

- Dio remote data sources.
- JSON-to-domain mapping.
- Repository implementations.
- Cache implementations can be added beside remote data sources.

### Application

- Riverpod providers and Notifier/AsyncNotifier controllers.
- Coordinates repositories and exposes UI-ready state.
- Owns invalidation, optimistic updates, and command state.

### Presentation

- Pages and feature-owned widgets.
- Reads application providers only.
- Contains view behavior, not business or transport logic.

### Core

- Cross-feature technical infrastructure only.
- API client, interceptors, secure storage, environment, common widgets.
- Domain concepts must remain inside their owning feature.

## Dependency Injection

Riverpod is the composition root. Each concrete dependency is exposed behind its interface:

```dart
final missionRepositoryProvider = Provider<MissionRepository>((ref) {
  return MissionRepositoryImpl(
    MissionRemoteDataSource(ref.watch(dioProvider)),
  );
});
```

Tests override repository or storage providers without changing production code.

## Networking

- One Dio instance is configured in `core/network/dio_provider.dart`.
- `AuthInterceptor` reads the Laravel Sanctum token from secure storage.
- `ErrorInterceptor` normalizes Laravel and RFC 7807 errors.
- Feature data sources own endpoint paths and response mapping.
- Do not call Dio from a page or application controller.

The API URL is provided at build time:

```shell
flutter run --dart-define=API_BASE_URL=https://api.hifzu.my/api/v1
```

## Routing

GoRouter owns authentication redirects and deep links. A stateful indexed shell preserves each tab's navigation stack:

```text
Home/Dashboard | Hafazan | Bank Hafazan | Murajaah
```

Children, Missions, Premium, and focused session routes sit above the shell. Session routes should use the root navigator so the bottom bar is hidden.

Route paths are centralized in `app_routes.dart`; pages must not duplicate path strings.

## State Conventions

- `Provider`: immutable dependencies.
- `FutureProvider`: read-only remote queries.
- `NotifierProvider`: synchronous app state such as selected child.
- `AsyncNotifierProvider`: commands and mutable asynchronous state.
- `.family`: resource state keyed by UUID.
- Invalidate query providers after successful mutations.

Do not use global mutable singletons. Do not place `BuildContext` in providers.

## Feature Growth

As a feature grows, add these folders without changing its public boundary:

```text
feature/
├── application/
│   ├── controllers/
│   └── providers/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── mappers/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   ├── services/
│   └── use_cases/
└── presentation/
    ├── pages/
    └── widgets/
```

Use cases become worthwhile when an operation combines repositories, contains reusable business rules, or requires transaction-like orchestration. Simple reads may call a repository directly from an application provider.

## Testing Strategy

```text
test/
├── unit/
│   ├── domain/
│   ├── data/
│   └── application/
├── widget/
└── integration/
```

- Domain tests cover mastery and scheduling rules without Flutter bindings.
- Data tests use a fake Dio adapter and fixture responses.
- Provider tests use `ProviderContainer` overrides.
- Widget tests verify loading, empty, error, and success states.
- Integration tests cover login, child selection, Hafazan completion, Murajaah, and checkout.

## Production Additions

Before release, add:

- Refresh-token or 401 session-expiry coordination if supported by the API.
- Request correlation IDs and privacy-safe telemetry.
- Offline Quran/audio storage and queued session synchronization.
- Localization using Flutter `gen-l10n`.
- DTO code generation if response models become large.
- CI checks for `flutter analyze`, tests, formatting, and dependency audits.
