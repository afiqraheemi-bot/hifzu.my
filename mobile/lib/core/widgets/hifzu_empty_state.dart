import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

/// Friendly empty-state layout — an icon badge, title, and optional
/// supporting message. Used when a due queue, mission list, etc. has no
/// items, so the screen doesn't read as "broken" or "loading forever".
class HifzuEmptyState extends StatelessWidget {
  const HifzuEmptyState({
    required this.title,
    this.message,
    this.icon = Icons.task_alt_rounded,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;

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
              child: Icon(icon, color: HifzuPalette.purple, size: 26),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: HifzuPalette.ink,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: HifzuSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: HifzuPalette.muted, height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
