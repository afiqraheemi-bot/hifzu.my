import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/hifzu_button.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Warm, centered empty state with optional CTA.
class HifzuEmptyState extends StatelessWidget {
  const HifzuEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.ctaLabel,
    this.onCtaPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? ctaLabel;
  final VoidCallback? onCtaPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HifzuSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: HifzuPalette.softPurple,
                borderRadius: BorderRadius.circular(HifzuRadii.md),
              ),
              child: Icon(icon, color: HifzuPalette.purple, size: 28),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            Text(title, textAlign: TextAlign.center, style: HifzuTypography.titleMedium),
            const SizedBox(height: HifzuSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: HifzuTypography.bodySmall,
            ),
            if (ctaLabel != null && onCtaPressed != null) ...[
              const SizedBox(height: HifzuSpacing.lg),
              HifzuButton.primary(label: ctaLabel!, onPressed: onCtaPressed),
            ],
          ],
        ),
      ),
    );
  }
}
