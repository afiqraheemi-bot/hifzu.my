import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

/// Branded loading indicator for inline and centered loading states.
class HifzuLoadingIndicator extends StatelessWidget {
  const HifzuLoadingIndicator({
    this.size = HifzuSpacing.xxl,
    this.color = HifzuPalette.purple,
    this.strokeWidth = 2.4,
    this.semanticLabel = 'Memuatkan',
    super.key,
  });

  final double size;
  final Color color;
  final double strokeWidth;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          strokeCap: StrokeCap.round,
          color: color,
          backgroundColor: HifzuPalette.softPurple,
        ),
      ),
    );
  }
}
