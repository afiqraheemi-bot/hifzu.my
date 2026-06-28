import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// XP progress bar for achievement contexts.
class HifzuXPBar extends StatelessWidget {
  const HifzuXPBar({
    required this.currentXp,
    required this.nextLevelXp,
    this.label = 'XP',
    super.key,
  });

  final int currentXp;
  final int nextLevelXp;
  final String label;

  @override
  Widget build(BuildContext context) {
    final denominator = nextLevelXp <= 0 ? 1 : nextLevelXp;
    final progress = (currentXp / denominator).clamp(0.0, 1.0);
    return Semantics(
      label: '$label $currentXp daripada $nextLevelXp',
      value: '${(progress * 100).round()}%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: HifzuTypography.labelLarge)),
              Text(
                '$currentXp / $nextLevelXp',
                style: HifzuTypography.labelMedium.copyWith(color: HifzuPalette.gold),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(HifzuRadii.pill),
            child: TweenAnimationBuilder<double>(
              duration: HifzuMotion.gentle,
              curve: HifzuMotion.enter,
              tween: Tween(begin: 0, end: progress),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: HifzuSpacing.sm,
                  backgroundColor: HifzuPalette.goldSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(HifzuPalette.gold),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
