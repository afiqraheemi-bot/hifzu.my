import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

/// Unified assessment result card.
///
/// [showAyahBreakdown] — true for Murajaah (expandable per-ayah tiles);
/// false for Hafazan (flat word-level error bullets).
/// [previousScore]    — optional prior attempt score for progress trend.
class SemakBacaanResult extends StatefulWidget {
  const SemakBacaanResult({
    required this.assessment,
    this.showAyahBreakdown = false,
    this.previousScore,
    super.key,
  });

  final RecitationAssessment assessment;
  final bool showAyahBreakdown;
  final double? previousScore;

  @override
  State<SemakBacaanResult> createState() => _SemakBacaanResultState();
}

class _SemakBacaanResultState extends State<SemakBacaanResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scoreController;
  late final Animation<double> _scoreAnim;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scoreAnim = Tween<double>(begin: 0, end: widget.assessment.accuracyScore)
        .animate(
          CurvedAnimation(parent: _scoreController, curve: Curves.easeOutCubic),
        );
    _scoreController.forward();
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assessment = widget.assessment;
    final score = assessment.accuracyScore;

    final targetWords = assessment.words
        .where((w) => w.target != null)
        .toList();
    final correctCount = targetWords.where((w) => w.isCorrect).length;
    final totalCount = targetWords.length;
    final totalErrors =
        assessment.errors.length +
        assessment.ayahs.fold<int>(0, (sum, a) => sum + a.errors.length);

    final hasLowConfidence = assessment.ayahs.any(
      (a) => a.status == 'low_confidence',
    );

    final flatErrors = widget.showAyahBreakdown
        ? <RecitationErrorLocation>[]
        : assessment.ayahs.isNotEmpty
        ? assessment.ayahs.first.errors
        : assessment.errors;

    // Short-ayah uncertainty: few words detected on a short ayah with no
    // explicit critical errors — the score is more likely a STT noise issue
    // than a real hafazan failure.
    final hasCriticalErrors = flatErrors.any(_ErrorBullet.isCritical);
    final isShortAyahUncertain =
        totalCount > 0 &&
        totalCount <= 4 &&
        score < 50 &&
        !hasCriticalErrors;
    final isUncertain = isShortAyahUncertain || hasLowConfidence;

    final (tierLabel, tierColor) = _tier(score, isUncertain: isUncertain);

    final summary = isUncertain
        ? 'AI hanya mengesan sebahagian bacaan. Keputusan mungkin tidak tepat.'
        : totalCount > 0
        ? '$correctCount daripada $totalCount perkataan dibaca dengan baik.'
        : totalErrors == 0
        ? 'Bacaan anda sangat baik. Teruskan!'
        : '$totalErrors tempat perlu diperbaiki.';

    final hasDetails =
        (widget.showAyahBreakdown && assessment.ayahs.isNotEmpty) ||
        (!widget.showAyahBreakdown && flatErrors.isNotEmpty) ||
        assessment.tajwidNotes.isNotEmpty ||
        hasLowConfidence;

    final hasErrorWords =
        !widget.showAyahBreakdown && targetWords.any((w) => !w.isCorrect);

    return HifzuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1 — Score (animated count-up)
          Semantics(
            label: 'Skor ketepatan hafazan',
            value: '${score.round()} peratus',
            child: Center(
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _scoreAnim,
                    builder: (_, _) => HifzuProgressRing(
                      percentage: _scoreAnim.value,
                      size: 108,
                      strokeWidth: 9,
                      color: tierColor,
                      semanticLabel: 'Skor ketepatan hafazan',
                    ),
                  ),
                  const SizedBox(height: HifzuSpacing.sm),
                  HifzuBadge(
                    label: 'Ketepatan hafazan · $tierLabel',
                    tone: _tierTone(score, isUncertain: isUncertain),
                    semanticLabel: 'Tahap keputusan $tierLabel',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: HifzuSpacing.md),
          HifzuSectionHeader(
            title: 'Ringkasan semakan',
            subtitle: summary,
            trailing: HifzuBadge(
              label: '$correctCount/$totalCount',
              tone: totalErrors == 0
                  ? HifzuBadgeTone.success
                  : HifzuBadgeTone.info,
              semanticLabel:
                  '$correctCount daripada $totalCount perkataan sepadan',
            ),
          ),
          // 2 — Coach message
          const SizedBox(height: HifzuSpacing.md),
          _CoachMessage(score: score, isUncertain: isUncertain),
          const SizedBox(height: HifzuSpacing.sm),
          // 3 — Scope note
          const _ResultInfoCard(
            text:
                'Semakan ini menilai hafazan, susunan ayat dan lafaz utama. Semakan tajwid terperinci akan ditambah baik pada fasa seterusnya.',
            tone: HifzuBadgeTone.info,
          ),
          // 4a — Uncertainty banner (short ayah / low confidence)
          if (isUncertain) ...[
            const SizedBox(height: HifzuSpacing.sm),
            _ResultInfoCard(
              text: hasLowConfidence
                  ? 'Bacaan kurang jelas dikesan. Cuba rakam semula dengan suara lebih dekat ke mikrofon.'
                  : 'AI hanya mengesan sebahagian bacaan. Cuba rakam semula untuk semakan yang lebih tepat.',
              tone: HifzuBadgeTone.warning,
            ),
          ],
          // 4b — Browser STT fallback disclosure
          if (assessment.usedBrowserSttFallback) ...[
            const SizedBox(height: HifzuSpacing.sm),
            const _ResultInfoCard(
              text:
                  'Semakan dibuat menggunakan pengecaman peranti. Keputusan mungkin kurang tepat.',
              tone: HifzuBadgeTone.warning,
            ),
          ],
          // 4c — Low confidence pinned warning (test-locked string)
          if (hasLowConfidence) ...[
            const SizedBox(height: HifzuSpacing.md),
            const _ResultInfoCard(
              text: 'Keyakinan rendah, sila cuba semula.',
              tone: HifzuBadgeTone.warning,
            ),
          ],
          // 5 — Word-level highlights (flat view only)
          if (hasErrorWords) _HighlightedWordsSection(words: targetWords),
          // 6 — Detail: ayah breakdown (Murajaah) or grouped flat findings.
          if (widget.showAyahBreakdown && assessment.ayahs.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const HifzuSectionHeader(
              title: 'Butiran ayah',
              subtitle: 'Tekan ayah untuk melihat butiran semakan.',
            ),
            const SizedBox(height: HifzuSpacing.sm),
            ...assessment.ayahs.map((a) => _AyahTile(ayah: a)),
          ] else if (!widget.showAyahBreakdown && flatErrors.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            _GroupedFindings(errors: flatErrors),
          ],
          // 7 — Tajwid notes
          const SizedBox(height: HifzuSpacing.lg),
          HifzuSectionHeader(
            title: 'Catatan Tajwid',
            subtitle: assessment.tajwidNotes.isEmpty
                ? 'Tiada catatan tajwid untuk bacaan ini.'
                : 'Catatan ini bersifat nasihat dan tidak menggantikan semakan guru.',
          ),
          const SizedBox(height: HifzuSpacing.sm),
          if (!widget.showAyahBreakdown &&
              assessment.tajwidNotes.isNotEmpty) ...[
            const _ResultInfoCard(
              text:
                  'Semakan tajwid terperinci sedang dibangunkan. Catatan di bawah adalah panduan awal sahaja.',
              tone: HifzuBadgeTone.info,
            ),
            const SizedBox(height: HifzuSpacing.sm),
            ...assessment.tajwidNotes.map((n) => _TajwidNoteRow(note: n)),
          ] else if (!widget.showAyahBreakdown) ...[
            const _ResultInfoCard(
              text: 'Tiada catatan tajwid untuk bacaan ini.',
              tone: HifzuBadgeTone.success,
            ),
          ],
          // 8 — Suggestions / empty state
          const SizedBox(height: HifzuSpacing.lg),
          HifzuSectionHeader(
            title: 'Cadangan',
            subtitle: totalErrors == 0 && assessment.tajwidNotes.isEmpty
                ? 'MasyaAllah, tiada kesalahan utama dikesan.'
                : 'Ulang bahagian bertanda dahulu, kemudian rakam semula dengan tenang.',
          ),
          if (!hasDetails) ...[
            const SizedBox(height: HifzuSpacing.sm),
            _ResultInfoCard(
              text: score >= 75
                  ? 'MasyaAllah, tiada kesalahan utama dikesan.'
                  : 'Tiada kesalahan dikesan. Cuba rakam semula untuk hasil yang lebih tepat.',
              tone: score >= 75 ? HifzuBadgeTone.success : HifzuBadgeTone.info,
            ),
          ],
        ],
      ),
    );
  }

  static (String, Color) _tier(double score, {bool isUncertain = false}) {
    if (isUncertain) return ('Kurang jelas', HifzuPalette.warning);
    if (score >= 90) return ('Mantap', HifzuPalette.success);
    if (score >= 75) return ('Hampir tepat', HifzuPalette.purple);
    if (score >= 50) return ('Perlu latihan', HifzuPalette.warning);
    return ('Cuba semula', HifzuPalette.muted);
  }

  static HifzuBadgeTone _tierTone(double score, {bool isUncertain = false}) {
    if (isUncertain) return HifzuBadgeTone.warning;
    if (score >= 90) return HifzuBadgeTone.success;
    if (score >= 75) return HifzuBadgeTone.info;
    if (score >= 50) return HifzuBadgeTone.warning;
    return HifzuBadgeTone.danger;
  }
}

// ── Coach message ──────────────────────────────────────────────────────────

class _CoachMessage extends StatelessWidget {
  const _CoachMessage({required this.score, this.isUncertain = false});

  final double score;
  final bool isUncertain;

  static (String, String) _message(double s, bool uncertain) {
    if (uncertain && s < 50) {
      return (
        'Bacaan kurang jelas dikesan.',
        'Cuba rakam semula dengan suara lebih dekat ke mikrofon.',
      );
    }
    if (s >= 95) return ('MasyaAllah!', 'Teruskan bacaan seperti ini.');
    if (s >= 75) {
      return ('Bagus!', 'Tinggal sedikit lagi untuk bacaan yang lebih mantap.');
    }
    if (s >= 50) {
      return (
        'Anda hampir berjaya.',
        'Ulang sekali lagi dengan lebih perlahan.',
      );
    }
    return (
      'Tidak mengapa.',
      'Cuba rakam semula dengan bacaan yang jelas dan dekat dengan mikrofon.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _message(score, isUncertain);
    return HifzuCard.soft(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: HifzuPalette.deepPurple,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          Text(
            body,
            style: const TextStyle(
              color: HifzuPalette.deepPurple,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Word-level error highlights ────────────────────────────────────────────

class _HighlightedWordsSection extends StatelessWidget {
  const _HighlightedWordsSection({required this.words});

  final List<RecitationWordAssessment> words;

  @override
  Widget build(BuildContext context) {
    final hasError = words.any((w) => !w.isCorrect);
    if (!hasError) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: HifzuSpacing.lg),
        const HifzuSectionHeader(
          title: 'Perkataan yang perlu diperbaiki',
          subtitle: 'Warna menunjukkan bahagian yang perlu diberi perhatian.',
        ),
        const SizedBox(height: HifzuSpacing.sm),
        HifzuCard.soft(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: HifzuSpacing.sm,
              runSpacing: HifzuSpacing.sm,
              children: words.map((w) => _WordChip(word: w)).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word});

  final RecitationWordAssessment word;

  static bool _isCritical(String? type) =>
      type == 'missing_word' ||
      type == 'incorrect_word' ||
      type == 'missing_letter' ||
      type == 'incorrect_letter' ||
      type == 'skipped_ayah';

  @override
  Widget build(BuildContext context) {
    if (word.target == null) return const SizedBox.shrink();
    final isError = !word.isCorrect;
    final isCritical = isError && _isCritical(word.errorType);
    final isWarning = isError && !isCritical;

    final bg = isCritical
        ? HifzuPalette.dangerSoft
        : isWarning
        ? HifzuPalette.warningSoft
        : Colors.transparent;
    final borderColor = isCritical
        ? HifzuPalette.danger
        : isWarning
        ? HifzuPalette.warning
        : Colors.transparent;
    final textColor = isCritical
        ? HifzuPalette.danger
        : isWarning
        ? HifzuPalette.warning
        : HifzuPalette.ink;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(HifzuRadii.sm),
        border: isError
            ? Border.all(color: borderColor.withValues(alpha: 0.5))
            : null,
      ),
      child: QuranText(
        word.target!,
        size: QuranTextSize.preview,
        color: textColor,
        textAlign: TextAlign.right,
      ),
    );
  }
}

// ── Flat error bullet (Hafazan / single-ayah) ──────────────────────────────

class _GroupedFindings extends StatelessWidget {
  const _GroupedFindings({required this.errors});

  final List<RecitationErrorLocation> errors;

  @override
  Widget build(BuildContext context) {
    final critical = errors.where(_ErrorBullet.isCritical).toList();
    final warning = errors.where(_ErrorBullet.isWarning).toList();
    final info = errors.where(_ErrorBullet.isInfoError).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (critical.isNotEmpty)
          _FindingGroup(
            title: 'Kesalahan Lafaz',
            subtitle: 'Kesalahan utama yang perlu diperbaiki dahulu.',
            tone: HifzuBadgeTone.danger,
            errors: critical,
          ),
        if (warning.isNotEmpty) ...[
          const SizedBox(height: HifzuSpacing.md),
          _FindingGroup(
            title: 'Perlu Perhatian',
            subtitle: 'Bahagian ini perlu disemak semula dengan tenang.',
            tone: HifzuBadgeTone.warning,
            errors: warning,
          ),
        ],
        if (info.isNotEmpty) ...[
          const SizedBox(height: HifzuSpacing.md),
          _FindingGroup(
            title: 'Catatan Tajwid',
            subtitle: 'Nasihat awal, bukan kesalahan hafazan utama.',
            tone: HifzuBadgeTone.info,
            errors: info,
          ),
        ],
      ],
    );
  }
}

class _FindingGroup extends StatelessWidget {
  const _FindingGroup({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.errors,
  });

  final String title;
  final String subtitle;
  final HifzuBadgeTone tone;
  final List<RecitationErrorLocation> errors;

  @override
  Widget build(BuildContext context) {
    final visible = errors.take(3).toList();
    final hidden = errors.skip(3).toList();

    return Semantics(
      label: '$title, ${errors.length} dapatan',
      child: HifzuCard.soft(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HifzuSectionHeader(
              title: title,
              subtitle: subtitle,
              trailing: HifzuBadge(label: '${errors.length}', tone: tone),
            ),
            const SizedBox(height: HifzuSpacing.sm),
            ...visible.map((e) => _ErrorBullet(error: e)),
            if (hidden.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(
                  'Lihat ${hidden.length} dapatan lagi',
                  style: const TextStyle(
                    color: HifzuPalette.deepPurple,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                children: hidden.map((e) => _ErrorBullet(error: e)).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBullet extends StatelessWidget {
  const _ErrorBullet({required this.error});

  final RecitationErrorLocation error;

  static bool _isInfo(String? type, String? severity) =>
      severity == 'ignore' ||
      type == 'incorrect_harakat' ||
      type == 'waqaf_inconsistency';

  static bool _isMinorError(String? type, String? severity) =>
      !_isInfo(type, severity) &&
      (type == 'pronunciation_uncertainty' ||
          type == 'low_confidence_detection');

  static bool isInfoError(RecitationErrorLocation error) =>
      _isInfo(error.errorType, error.severity);

  static bool isWarning(RecitationErrorLocation error) =>
      !isInfoError(error) && _isMinorError(error.errorType, error.severity);

  static bool isCritical(RecitationErrorLocation error) =>
      !isInfoError(error) && !isWarning(error);

  static String _label(String? type) => switch (type) {
    'missing_word' => 'Perkataan tertinggal',
    'extra_word' => 'Perkataan tambahan',
    'incorrect_word' => 'Lafaz tidak sepadan',
    'missing_letter' => 'Huruf tertinggal',
    'incorrect_letter' => 'Lafaz tidak sepadan',
    'missing_mandatory_mad' => 'Mad perlu dipanjangkan',
    'skipped_ayah' => 'Ayah tidak dibaca',
    'pronunciation_uncertainty' => 'Sebutan kurang pasti',
    'low_confidence_detection' => 'Keyakinan rendah, sila cuba semula',
    'incorrect_harakat' => 'Tajwid/harakat: nasihat sahaja',
    'waqaf_inconsistency' => 'Tajwid/harakat: nasihat sahaja',
    _ => 'Lafaz tidak sepadan',
  };

  static String _reason(String? type) => switch (type) {
    'missing_word' => 'Perkataan sasaran tidak dikesan dalam bacaan.',
    'extra_word' => 'Ada perkataan tambahan yang tidak sepadan dengan ayat.',
    'incorrect_word' =>
      'Perkataan yang dikesan tidak sama dengan lafaz sasaran.',
    'missing_letter' => 'Sebahagian huruf utama tidak dikesan.',
    'incorrect_letter' => 'Huruf utama tidak sepadan dengan lafaz sasaran.',
    'missing_mandatory_mad' =>
      'Mad wajib kelihatan terlalu pendek atau tidak dipanjangkan.',
    'skipped_ayah' => 'Ayat sasaran tidak dikesan.',
    'pronunciation_uncertainty' => 'Keyakinan pengesanan sebutan rendah.',
    'low_confidence_detection' => 'Audio tidak jelas. Cuba rakam semula.',
    'incorrect_harakat' =>
      'Semakan tajwid masih dipertingkat. Ini cadangan sahaja.',
    'waqaf_inconsistency' =>
      'Waqaf ini adalah cadangan, bukan kesilapan kritikal.',
    _ => 'Lafaz tidak sepadan dengan sasaran.',
  };

  static String _severityLabel(String? severity, bool isMinor) =>
      switch (severity) {
        'critical' => 'Kritikal',
        'warning' => 'Perlu diperbaiki',
        'ignore' => 'Nasihat sahaja',
        _ => isMinor ? 'Perlu diperbaiki' : 'Kritikal',
      };

  @override
  Widget build(BuildContext context) {
    final isInfo = isInfoError(error);
    final isMinor = isWarning(error);
    final tone = isInfo
        ? HifzuBadgeTone.info
        : isMinor
        ? HifzuBadgeTone.warning
        : HifzuBadgeTone.danger;
    final fg = isInfo
        ? HifzuPalette.info
        : isMinor
        ? HifzuPalette.warning
        : HifzuPalette.danger;

    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: HifzuCard(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.md,
          vertical: HifzuSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HifzuBadge(
                  label: _severityLabel(error.severity, isMinor),
                  tone: tone,
                  semanticLabel:
                      'Tahap ${_severityLabel(error.severity, isMinor)}',
                ),
                const SizedBox(width: HifzuSpacing.sm),
                Expanded(
                  child: Text(
                    _label(error.errorType),
                    style: TextStyle(
                      color: fg,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: HifzuSpacing.sm),
            const _DetailLabel('Dijangka'),
            QuranText(
              error.target ?? '-',
              size: QuranTextSize.preview,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: HifzuSpacing.xs),
            const _DetailLabel('Dikesan'),
            QuranText(
              error.spoken?.trim().isNotEmpty == true
                  ? error.spoken!
                  : 'Tidak dikesan',
              size: QuranTextSize.preview,
              color: HifzuPalette.muted,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: HifzuSpacing.sm),
            Text(
              'Sebab: ${_reason(error.errorType)}',
              style: const TextStyle(
                color: HifzuPalette.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: HifzuSpacing.xs),
            Text(
              'Tahap: ${_severityLabel(error.severity, isMinor)}',
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Per-ayah expandable tile (Murajaah / multi-ayah) ─────────────────────

class _AyahTile extends StatelessWidget {
  const _AyahTile({required this.ayah});

  final RecitationAyahAssessment ayah;

  static HifzuBadgeTone _toneFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return HifzuBadgeTone.success;
    if (a.isMinor) return HifzuBadgeTone.warning;
    return HifzuBadgeTone.danger;
  }

  static Color _colorFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return HifzuPalette.success;
    if (a.isMinor) return HifzuPalette.warning;
    return HifzuPalette.danger;
  }

  static IconData _iconFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return Icons.check_circle_rounded;
    if (a.isMinor) return Icons.error_rounded;
    return Icons.cancel_rounded;
  }

  static String _statusLabelFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return 'Betul';
    if (a.isMinor) return 'Semak';
    return 'Perlu baiki';
  }

  static String _summaryFor(RecitationAyahAssessment a) {
    final firstError = a.errors.isEmpty ? null : a.errors.first.errorType;
    if (firstError == null && a.tajwidNotes.isNotEmpty) {
      return 'Ada catatan tajwid';
    }
    return switch (firstError) {
      'skipped_ayah' => 'Ayah tidak dibaca',
      'ayah_out_of_order' => 'Ayah dibaca tidak mengikut turutan',
      'pronunciation_uncertainty' => 'Sebutan kurang pasti',
      'missing_word' => 'Ada perkataan tertinggal',
      'extra_word' => 'Ada perkataan tambahan',
      'incorrect_word' => 'Lafaz tidak sepadan',
      'missing_letter' => 'Ada huruf tertinggal',
      'incorrect_letter' => 'Lafaz tidak sepadan',
      'missing_mandatory_mad' => 'Mad perlu dipanjangkan',
      'low_confidence_detection' => 'Keyakinan rendah, sila cuba semula',
      _ => a.isCorrect ? 'Bacaan sepadan' : 'Lafaz tidak sepadan',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(ayah);
    final tone = _toneFor(ayah);
    final icon = _iconFor(ayah);

    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: HifzuCard.soft(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(HifzuRadii.md)),
          ),
          collapsedShape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(HifzuRadii.md)),
          ),
          leading: Icon(icon, color: color),
          title: Text(
            'Ayah ${ayah.ayah}',
            style: const TextStyle(
              color: HifzuPalette.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            _summaryFor(ayah),
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
          trailing: HifzuBadge(label: _statusLabelFor(ayah), tone: tone),
          childrenPadding: const EdgeInsets.fromLTRB(
            HifzuSpacing.lg,
            0,
            HifzuSpacing.lg,
            HifzuSpacing.lg,
          ),
          children: [
            QuranText(ayah.targetText, size: QuranTextSize.preview),
            if (ayah.spokenText.trim().isNotEmpty) ...[
              const SizedBox(height: HifzuSpacing.md),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Dikesan',
                  style: TextStyle(
                    color: HifzuPalette.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              QuranText(
                ayah.spokenText,
                size: QuranTextSize.preview,
                color: HifzuPalette.muted,
              ),
            ],
            if (ayah.errors.isNotEmpty) ...[
              const SizedBox(height: HifzuSpacing.md),
              ...ayah.errors.map((e) => _AyahErrorRow(error: e)),
            ],
            if (ayah.tajwidNotes.isNotEmpty) ...[
              const SizedBox(height: HifzuSpacing.md),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Catatan tajwid / harakat (nasihat sahaja)',
                  style: TextStyle(
                    color: HifzuPalette.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: HifzuSpacing.xs),
              ...ayah.tajwidNotes.map((n) => _TajwidNoteRow(note: n)),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Error row inside ayah tile ─────────────────────────────────────────────

class _AyahErrorRow extends StatelessWidget {
  const _AyahErrorRow({required this.error});

  final RecitationErrorLocation error;

  static String _errorTypeLabel(String? type) => switch (type) {
    'skipped_ayah' => 'Ayah tidak dibaca',
    'ayah_out_of_order' => 'Ayah dibaca tidak mengikut turutan',
    'missing_word' => 'Perkataan tertinggal',
    'extra_word' => 'Perkataan tambahan',
    'incorrect_word' => 'Lafaz tidak sepadan',
    'missing_letter' => 'Huruf tertinggal',
    'incorrect_letter' => 'Lafaz tidak sepadan',
    'missing_mandatory_mad' => 'Mad perlu dipanjangkan',
    'incorrect_harakat' => 'Tajwid/harakat: nasihat sahaja',
    'pronunciation_uncertainty' => 'Sebutan kurang pasti',
    'low_confidence_detection' => 'Keyakinan rendah, sila cuba semula',
    'waqaf_inconsistency' => 'Tajwid/harakat: nasihat sahaja',
    _ => 'Lafaz tidak sepadan',
  };

  static String _reason(String? type) => switch (type) {
    'skipped_ayah' => 'Ayat sasaran tidak dikesan.',
    'ayah_out_of_order' => 'Ayat dikesan di luar turutan sasaran.',
    'missing_word' => 'Perkataan sasaran tidak dikesan dalam bacaan.',
    'extra_word' => 'Ada perkataan tambahan dalam bacaan.',
    'incorrect_word' =>
      'Perkataan yang dikesan tidak sama dengan lafaz sasaran.',
    'missing_letter' => 'Sebahagian huruf utama tidak dikesan.',
    'incorrect_letter' => 'Huruf utama tidak sepadan dengan lafaz sasaran.',
    'missing_mandatory_mad' =>
      'Mad wajib kelihatan terlalu pendek atau tidak dipanjangkan.',
    'incorrect_harakat' =>
      'Semakan tajwid masih dipertingkat. Ini cadangan sahaja.',
    'pronunciation_uncertainty' => 'Keyakinan pengesanan sebutan rendah.',
    'low_confidence_detection' => 'Audio tidak jelas. Cuba rakam semula.',
    'waqaf_inconsistency' =>
      'Waqaf ini adalah cadangan, bukan kesilapan kritikal.',
    _ => 'Lafaz tidak sepadan dengan sasaran.',
  };

  static String _severityLabel(String? severity) => switch (severity) {
    'critical' => 'Kritikal',
    'warning' => 'Perlu diperbaiki',
    'ignore' => 'Nasihat sahaja',
    _ => 'Kritikal',
  };

  @override
  Widget build(BuildContext context) {
    final typeLabel = _errorTypeLabel(error.errorType);
    final wordLabel = error.errorType == 'skipped_ayah'
        ? null
        : 'Perkataan ke-${error.index + 1}';

    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: HifzuCard(
          padding: const EdgeInsets.all(HifzuSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wordLabel != null) ...[
                Text(
                  wordLabel,
                  style: const TextStyle(
                    color: HifzuPalette.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: HifzuSpacing.sm),
              ],
              const _DetailLabel('Dijangka'),
              QuranText(error.target ?? '-', size: QuranTextSize.preview),
              const SizedBox(height: HifzuSpacing.sm),
              const _DetailLabel('Dikesan'),
              QuranText(
                error.spoken?.trim().isNotEmpty == true
                    ? error.spoken!
                    : 'Tidak dikesan',
                size: QuranTextSize.preview,
                color: HifzuPalette.muted,
              ),
              const SizedBox(height: HifzuSpacing.sm),
              Text(
                'Sebab: ${_reason(error.errorType)}',
                style: const TextStyle(
                  color: HifzuPalette.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: HifzuSpacing.xs),
              Text(
                'Tahap: ${_severityLabel(error.severity)} · $typeLabel',
                style: const TextStyle(
                  color: HifzuPalette.danger,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tajwid note row ────────────────────────────────────────────────────────

class _TajwidNoteRow extends StatelessWidget {
  const _TajwidNoteRow({required this.note});

  final RecitationTajwidNote note;

  static String _noteLabel(String type) => switch (type) {
    'harakat' => 'Tajwid/harakat: nasihat sahaja',
    'incorrect_harakat' => 'Tajwid/harakat: nasihat sahaja',
    'missing_mandatory_mad' => 'Mad perlu dipanjangkan',
    'overextended_short_vowel' => 'Panjang bacaan perlu diperhalusi',
    'low_confidence_detection' => 'Keyakinan rendah, sila cuba semula',
    _ => 'Tajwid/harakat: nasihat sahaja',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.xs),
      child: HifzuCard.soft(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.md,
          vertical: HifzuSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_rounded,
                  color: HifzuPalette.info,
                  size: 14,
                ),
                const SizedBox(width: HifzuSpacing.xs),
                Text(
                  _noteLabel(note.noteType),
                  style: const TextStyle(
                    color: HifzuPalette.info,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: HifzuSpacing.xs),
            const _DetailLabel('Dijangka'),
            QuranText(
              note.target?.trim().isNotEmpty == true ? note.target! : '-',
              size: QuranTextSize.preview,
              color: HifzuPalette.info,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: HifzuSpacing.xs),
            const _DetailLabel('Dikesan'),
            QuranText(
              note.spoken?.trim().isNotEmpty == true ? note.spoken! : '-',
              size: QuranTextSize.preview,
              color: HifzuPalette.muted,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: HifzuSpacing.xs),
            const Text(
              'Semakan tajwid masih dalam pembangunan. Jadikan panduan sahaja.',
              style: TextStyle(
                color: HifzuPalette.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailLabel extends StatelessWidget {
  const _DetailLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: HifzuPalette.muted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ResultInfoCard extends StatelessWidget {
  const _ResultInfoCard({required this.text, this.tone = HifzuBadgeTone.info});

  final String text;
  final HifzuBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final foreground = switch (tone) {
      HifzuBadgeTone.success => HifzuPalette.success,
      HifzuBadgeTone.warning => HifzuPalette.warning,
      HifzuBadgeTone.danger => HifzuPalette.danger,
      HifzuBadgeTone.info => HifzuPalette.info,
      HifzuBadgeTone.gold => HifzuPalette.gold,
    };

    return HifzuCard.soft(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}
