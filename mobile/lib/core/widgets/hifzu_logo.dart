import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';

/// Lightweight text fallback for the HIFZU brand mark.
///
/// This intentionally avoids image assets so it remains safe to render while
/// the production logo artwork is unavailable.
class HifzuLogo extends StatelessWidget {
  const HifzuLogo.full({super.key, this.height = 56}) : _showTagline = true;

  const HifzuLogo.compact({super.key, this.height = 26}) : _showTagline = false;

  final double height;
  final bool _showTagline;

  @override
  Widget build(BuildContext context) {
    final wordmarkSize = _showTagline ? height * 0.56 : height * 0.72;

    return SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'HIFZU'),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: HifzuPalette.teal),
                  ),
                ],
              ),
              maxLines: 1,
              semanticsLabel: 'HIFZU',
              style: TextStyle(
                color: HifzuPalette.deepPurple,
                fontSize: wordmarkSize,
                fontWeight: FontWeight.w900,
                height: 1,
                letterSpacing: wordmarkSize * 0.04,
              ),
            ),
            if (_showTagline) ...[
              SizedBox(height: height * 0.08),
              Text(
                'Memorize Better.',
                maxLines: 1,
                style: TextStyle(
                  color: HifzuPalette.muted,
                  fontSize: height * 0.18,
                  fontWeight: FontWeight.w600,
                  height: 1,
                  letterSpacing: height * 0.008,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
