import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

enum HifzuPillTone { neutral, success, warning, danger }

/// Small rounded label used for review-status badges
/// ("Due today", "Overdue", "Scheduled", ...).
class HifzuStatusPill extends StatelessWidget {
  const HifzuStatusPill({
    required this.label,
    this.tone = HifzuPillTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final HifzuPillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      HifzuPillTone.neutral => (
        HifzuPalette.softPurple,
        HifzuPalette.deepPurple,
      ),
      HifzuPillTone.success => (HifzuPalette.successSoft, HifzuPalette.success),
      HifzuPillTone.warning => (HifzuPalette.warningSoft, HifzuPalette.warning),
      HifzuPillTone.danger => (HifzuPalette.dangerSoft, HifzuPalette.danger),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.sm + 2,
        vertical: HifzuSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(HifzuRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
