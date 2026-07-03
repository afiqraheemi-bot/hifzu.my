/// HIFZU feature flags.
///
/// Compile-time flags controlled via --dart-define.
/// All flags default to OFF (false) for production safety.
///
/// Usage: flutter run --dart-define=FEATURE_LIVE_RECITATION=true
abstract final class FeatureFlags {
  /// Realtime streaming recitation (Deepgram WebSocket pipeline).
  /// OFF by default — enable during QA only.
  static const bool liveRecitation = bool.fromEnvironment(
    'FEATURE_LIVE_RECITATION',
    defaultValue: false,
  );
}
