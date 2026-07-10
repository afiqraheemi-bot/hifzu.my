import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

class LearningSessionHeader extends StatelessWidget {
  const LearningSessionHeader({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.progress,
    this.icon = Icons.auto_stories_rounded,
    super.key,
  });

  final String mode;
  final String title;
  final String subtitle;
  final double progress;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(HifzuRadii.pill),
          child: LinearProgressIndicator(
            value: safeProgress,
            minHeight: 8,
            backgroundColor: HifzuPalette.softPurple,
            valueColor: const AlwaysStoppedAnimation<Color>(
              HifzuPalette.purple,
            ),
          ),
        ),
        const SizedBox(height: HifzuSpacing.md),
        HifzuCard.soft(
          padding: const EdgeInsets.symmetric(
            horizontal: HifzuSpacing.lg,
            vertical: HifzuSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: HifzuPalette.surface,
                  borderRadius: BorderRadius.circular(HifzuRadii.md),
                  border: Border.all(color: HifzuPalette.border),
                ),
                child: Icon(icon, color: HifzuPalette.deepPurple, size: 20),
              ),
              const SizedBox(width: HifzuSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode,
                      style: HifzuTypography.labelMedium.copyWith(
                        color: HifzuPalette.deepPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HifzuTypography.titleSmall.copyWith(
                        color: HifzuPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HifzuTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
