import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';

class LiveRecitationArgs {
  const LiveRecitationArgs({
    required this.targetText,
    this.surahNumber,
    this.surahName,
    this.ayahNumber,
    this.mode = LiveRecitationMode.hafazan,
    this.hasNextAyah = false,
  });

  factory LiveRecitationArgs.fromExtra(Object? extra) {
    if (extra is LiveRecitationArgs) return extra;
    if (extra is Map<String, dynamic>) {
      return LiveRecitationArgs(
        targetText: extra['targetText'] as String? ?? '',
        surahNumber: extra['surahNumber'] as int?,
        surahName: extra['surahName'] as String?,
        ayahNumber: extra['ayahNumber'] as int?,
        hasNextAyah: extra['hasNextAyah'] as bool? ?? false,
        mode: extra['mode'] is LiveRecitationMode
            ? extra['mode'] as LiveRecitationMode
            : liveRecitationModeFromName(extra['mode'] as String?),
      );
    }
    return const LiveRecitationArgs(targetText: '');
  }

  final String targetText;
  final int? surahNumber;
  final String? surahName;
  final int? ayahNumber;
  final LiveRecitationMode mode;
  final bool hasNextAyah;
}
