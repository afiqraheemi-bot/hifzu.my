import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';

/// A circular progress indicator with a percentage label in the center —
/// used for retention scores and daily-progress summaries.
class HifzuProgressRing extends StatelessWidget {
  const HifzuProgressRing({
    required this.value,
    this.size = 64,
    this.strokeWidth = 6,
    this.color = HifzuPalette.purple,
    this.trackColor = HifzuPalette.softPurple,
    this.label,
    this.labelStyle,
    super.key,
  });

  /// 0–100.
  final double value;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;
  final String? label;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0, 100).toDouble();
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: size,
            child: CircularProgressIndicator(
              value: clamped / 100,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Text(
            label ?? '${clamped.round()}%',
            style:
                labelStyle ??
                const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: HifzuPalette.ink,
                ),
          ),
        ],
      ),
    );
  }
}
