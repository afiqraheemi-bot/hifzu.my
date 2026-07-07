/// HIFZU feature flags.
///
/// Compile-time flags controlled via --dart-define.
/// Override via: flutter run --dart-define=FEATURE_LIVE_RECITATION=false
abstract final class FeatureFlags {
  /// Realtime streaming recitation (Deepgram WebSocket pipeline).
  /// ON by default — Live Recitation is the primary recitation engine.
  static const bool liveRecitation = bool.fromEnvironment(
    'FEATURE_LIVE_RECITATION',
    defaultValue: true,
  );
}
