import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Animated circular percentage ring with center label and semantics.
class HifzuProgressRing extends StatelessWidget {
  const HifzuProgressRing({
    required this.percentage,
    this.size = 64,
    this.strokeWidth = 6,
    this.color = HifzuPalette.purple,
    this.trackColor = HifzuPalette.softPurple,
    this.semanticLabel,
    super.key,
  });

  final double percentage;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100).toDouble();
    return Semantics(
      label: semanticLabel ?? 'Kemajuan ${clamped.round()} peratus',
      value: '${clamped.round()}%',
      child: TweenAnimationBuilder<double>(
        duration: HifzuMotion.gentle,
        curve: HifzuMotion.enter,
        tween: Tween(begin: 0, end: clamped / 100),
        builder: (context, value, _) {
          return SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: value,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: HifzuTypography.labelLarge.copyWith(color: HifzuPalette.ink),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
