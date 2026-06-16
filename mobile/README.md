# Hifzu Mobile

Flutter client for Hifzu.my using feature-first architecture, Riverpod, Dio, and GoRouter.

## Sprint 1 Scope

The active mobile flow is:

```text
Splash -> Login/Register -> Create/Select Child -> Pick Mission -> Hafazan
```

Bank Hafazan, Murajaah, Dashboard, Premium, AI, payments, badges, and realtime features are not routed or activated in Sprint 1.

## Bootstrap Platform Files

This repository did not contain a Flutter project or SDK when the architecture was generated. From `mobile/`, create platform runners without replacing `lib/`:

```shell
flutter create --platforms=android,ios .
flutter pub get
```

Run against the Laravel API:

```shell
# iOS simulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Use an HTTPS API URL for physical devices and production builds. Quran audio URLs are supplied by the backend seed data.

Architecture rules and extension guidance are documented in `ARCHITECTURE.md`.
