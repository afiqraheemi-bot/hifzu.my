import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

/// Unified assessment result card.
///
/// [showAyahBreakdown] — true for Murajaah (expandable per-ayah tiles);
/// false for Hafazan (flat word-level error bullets).
class SemakBacaanResult extends StatelessWidget {
  const SemakBacaanResult({
    required this.assessment,
    this.showAyahBreakdown = false,
    super.key,
  });

  final RecitationAssessment assessment;
  final bool showAyahBreakdown;

  @override
  Widget build(BuildContext context) {
    final score = assessment.accuracyScore;
    final (tierLabel, tierColor) = _tier(score);

    final targetWords = assessment.words
        .where((w) => w.target != null)
        .toList();
    final correctCount = targetWords.where((w) => w.isCorrect).length;
    final totalCount = targetWords.length;
    final totalErrors =
        assessment.errors.length +
        assessment.ayahs.fold<int>(0, (sum, a) => sum + a.errors.length);

    final summary = totalCount > 0
        ? '$correctCount daripada $totalCount perkataan dibaca dengan baik.'
        : totalErrors == 0
        ? 'Bacaan anda sangat baik. Teruskan!'
        : '$totalErrors tempat perlu diperbaiki.';

    final hasLowConfidence = assessment.ayahs.any(
      (a) => a.status == 'low_confidence',
    );

    final flatErrors = showAyahBreakdown
        ? <RecitationErrorLocation>[]
        : assessment.ayahs.isNotEmpty
        ? assessment.ayahs.first.errors
        : assessment.errors;
    final hasDetails =
        (showAyahBreakdown && assessment.ayahs.isNotEmpty) ||
        (!showAyahBreakdown && flatErrors.isNotEmpty) ||
        assessment.tajwidNotes.isNotEmpty ||
        hasLowConfidence;

    return HifzuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1 — Score
          Center(
            child: Column(
              children: [
                Text(
                  '${score.round()}%',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: tierColor,
                    height: 1,
                  ),
                ),
                const SizedBox(height: HifzuSpacing.xs),
                Text(
                  'Ketepatan hafazan · $tierLabel',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tierColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          // 2 — Summary
          Text(
            summary,
            textAlign: TextAlign.center,
            style: const TextStyle(color: HifzuPalette.muted, fontSize: 13),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          const Text(
            'Semakan ini menilai hafazan, susunan ayat dan lafaz utama. Semakan tajwid terperinci akan ditambah baik pada fasa seterusnya.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HifzuPalette.muted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          // 3 — Low confidence warning
          if (hasLowConfidence) ...[
            const SizedBox(height: HifzuSpacing.md),
            HifzuCard(
              color: HifzuPalette.warningSoft,
              child: const Text(
                'Keyakinan rendah, sila cuba semula.',
                style: TextStyle(
                  color: HifzuPalette.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          // 4 — Detail: ayah breakdown (Murajaah) or flat error list (Hafazan)
          if (showAyahBreakdown && assessment.ayahs.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const _SectionDivider(label: 'Butiran ayah'),
            const SizedBox(height: HifzuSpacing.sm),
            ...assessment.ayahs.map((a) => _AyahTile(ayah: a)),
          ] else if (!showAyahBreakdown && flatErrors.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const _SectionDivider(label: 'Perlu diperbaiki'),
            const SizedBox(height: HifzuSpacing.sm),
            ...flatErrors.map((e) => _ErrorBullet(error: e)),
          ],
          if (!showAyahBreakdown && assessment.tajwidNotes.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const _SectionDivider(label: 'Catatan Tajwid'),
            const SizedBox(height: HifzuSpacing.sm),
            const _ResultInfoCard(
              text: 'Semakan tajwid terperinci sedang dibangunkan. Catatan di bawah adalah panduan awal sahaja.',
            ),
            const SizedBox(height: HifzuSpacing.sm),
            ...assessment.tajwidNotes.map((n) => _TajwidNoteRow(note: n)),
          ],
          if (!hasDetails) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const _ResultInfoCard(
              text:
                  'Tiada kesalahan khusus dikesan. Semak bacaan semula jika audio kurang jelas.',
            ),
          ],
        ],
      ),
    );
  }

  static (String, Color) _tier(double score) {
    if (score >= 90) return ('Mantap', HifzuPalette.success);
    if (score >= 75) return ('Hampir tepat', HifzuPalette.purple);
    if (score >= 50) return ('Perlu latihan', HifzuPalette.warning);
    return ('Cuba semula', HifzuPalette.muted);
  }
}

// ── Section divider label ──────────────────────────────────────────────────

class _SectionDivider extends StatelessWidget {
  const _SectionDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HifzuSpacing.sm),
          child: Text(
            label,
            style: const TextStyle(
              color: HifzuPalette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

// ── Flat error bullet (Hafazan / single-ayah) ──────────────────────────────

class _ErrorBullet extends StatelessWidget {
  const _ErrorBullet({required this.error});

  final RecitationErrorLocation error;

  static bool _isMinorError(String? type) =>
      type == 'pronunciation_uncertainty' ||
      type == 'low_confidence_detection' ||
      type == 'incorrect_harakat' ||
      type == 'waqaf_inconsistency';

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
    'low_confidence_detection' =>
      'Keyakinan transkripsi rendah. Sila rakam semula.',
    'incorrect_harakat' => 'Semakan baris/tajwid masih dalam penambahbaikan.',
    'waqaf_inconsistency' => 'Perbezaan waqaf dianggap nasihat sahaja.',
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
    final isMinor = _isMinorError(error.errorType);
    final bg = isMinor ? HifzuPalette.warningSoft : HifzuPalette.dangerSoft;
    final fg = isMinor ? HifzuPalette.warning : HifzuPalette.danger;

    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.md,
          vertical: HifzuSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(HifzuRadii.sm),
          border: Border(left: BorderSide(color: fg, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _label(error.errorType),
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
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

  static HifzuPillTone _toneFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return HifzuPillTone.success;
    if (a.isMinor) return HifzuPillTone.warning;
    return HifzuPillTone.danger;
  }

  static Color _colorFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return HifzuPalette.success;
    if (a.isMinor) return HifzuPalette.warning;
    return HifzuPalette.danger;
  }

  static Color _backgroundFor(RecitationAyahAssessment a) {
    if (a.isCorrect) return HifzuPalette.successSoft;
    if (a.isMinor) return HifzuPalette.warningSoft;
    return HifzuPalette.dangerSoft;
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
    final tone = _toneFor(ayah);
    final color = _colorFor(ayah);
    final icon = _iconFor(ayah);

    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          color: _backgroundFor(ayah),
          borderRadius: BorderRadius.circular(HifzuRadii.md),
          border: Border.all(color: color.withValues(alpha: 0.24)),
        ),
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
          trailing: HifzuStatusPill(label: _statusLabelFor(ayah), tone: tone),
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
    'incorrect_harakat' => 'Semakan baris/tajwid masih dalam penambahbaikan.',
    'pronunciation_uncertainty' => 'Keyakinan pengesanan sebutan rendah.',
    'low_confidence_detection' =>
      'Keyakinan transkripsi rendah. Sila rakam semula.',
    'waqaf_inconsistency' => 'Perbezaan waqaf dianggap nasihat sahaja.',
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

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      padding: const EdgeInsets.all(HifzuSpacing.md),
      decoration: BoxDecoration(
        color: HifzuPalette.surface,
        borderRadius: BorderRadius.circular(HifzuRadii.sm),
        border: Border.all(color: HifzuPalette.border),
      ),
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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: HifzuSpacing.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: HifzuPalette.warningSoft,
        borderRadius: BorderRadius.circular(HifzuRadii.sm),
        border: Border.all(color: HifzuPalette.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _noteLabel(note.noteType),
            style: const TextStyle(
              color: HifzuPalette.warning,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: HifzuSpacing.xs),
          const _DetailLabel('Dijangka'),
          QuranText(
            note.target?.trim().isNotEmpty == true ? note.target! : '-',
            size: QuranTextSize.preview,
            color: HifzuPalette.warning,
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
            'Nota: Semakan baris/tajwid masih dalam penambahbaikan.',
            style: TextStyle(
              color: HifzuPalette.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
  const _ResultInfoCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(HifzuSpacing.md),
      decoration: BoxDecoration(
        color: HifzuPalette.softPurple,
        borderRadius: BorderRadius.circular(HifzuRadii.sm),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: HifzuPalette.deepPurple,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
