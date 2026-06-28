import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

enum HifzuBadgeTone { success, warning, danger, info, gold }

/// Compact semantic badge. Pair color with text/icon for accessibility.
class HifzuBadge extends StatelessWidget {
  const HifzuBadge({
    required this.label,
    required this.tone,
    this.icon,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final HifzuBadgeTone tone;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(tone);
    return Semantics(
      label: semanticLabel ?? label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.md,
          vertical: HifzuSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(HifzuRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: colors.foreground),
              const SizedBox(width: HifzuSpacing.xs),
            ],
            Text(
              label,
              style: HifzuTypography.labelLarge.copyWith(color: colors.foreground),
            ),
          ],
        ),
      ),
    );
  }

  _ToneColors _colors(HifzuBadgeTone tone) => switch (tone) {
        HifzuBadgeTone.success => const _ToneColors(HifzuPalette.successSoft, HifzuPalette.success),
        HifzuBadgeTone.warning => const _ToneColors(HifzuPalette.warningSoft, HifzuPalette.warning),
        HifzuBadgeTone.danger => const _ToneColors(HifzuPalette.dangerSoft, HifzuPalette.danger),
        HifzuBadgeTone.info => const _ToneColors(HifzuPalette.infoSoft, HifzuPalette.info),
        HifzuBadgeTone.gold => const _ToneColors(HifzuPalette.goldSoft, HifzuPalette.gold),
      };
}

class _ToneColors {
  const _ToneColors(this.background, this.foreground);
  final Color background;
  final Color foreground;
}
