import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Section title block with optional subtitle and trailing action.
class HifzuSectionHeader extends StatelessWidget {
  const HifzuSectionHeader({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: HifzuTypography.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: HifzuSpacing.xs),
                Text(
                  subtitle!,
                  style: HifzuTypography.bodySmall.copyWith(color: HifzuPalette.muted),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: HifzuSpacing.md),
          trailing!,
        ],
      ],
    );
  }
}
