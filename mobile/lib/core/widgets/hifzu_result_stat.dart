import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';

/// Renders `boldText` + `mutedText` as a single [Text.rich] so the combined
/// plain text (e.g. "+5 XP") still matches `find.text(...)` in widget tests,
/// while the two halves can be styled differently. Used for the stat row on
/// Hafazan/Murajaah session result screens.
class HifzuResultStat extends StatelessWidget {
  const HifzuResultStat({
    required this.boldText,
    required this.mutedText,
    super.key,
  });

  final String boldText;
  final String mutedText;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: boldText,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: HifzuPalette.ink,
            ),
          ),
          TextSpan(
            text: mutedText,
            style: const TextStyle(
              color: HifzuPalette.muted,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
