import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class LiveRecitationHaptics {
  Future<void> notifyMismatch();
}

class SystemLiveRecitationHaptics implements LiveRecitationHaptics {
  const SystemLiveRecitationHaptics();

  @override
  Future<void> notifyMismatch() => HapticFeedback.mediumImpact();
}

final liveRecitationHapticsProvider = Provider<LiveRecitationHaptics>(
  (_) => const SystemLiveRecitationHaptics(),
);
