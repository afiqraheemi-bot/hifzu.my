import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

/// Soft, rounded surface used for stat tiles, due-queue rows, and
/// ayah/result cards across the Dashboard, Hafazan, and Murajaah screens.
class HifzuCard extends StatelessWidget {
  const HifzuCard({
    required this.child,
    this.padding = const EdgeInsets.all(HifzuSpacing.lg),
    this.color,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? HifzuPalette.surface,
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
        border: Border.all(color: HifzuPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A49359A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      child: card,
    );
  }
}

/// A bold, full-bleed gradient variant of [HifzuCard] used for hero/header
/// content (e.g. a "today's progress" summary).
class HifzuHeroCard extends StatelessWidget {
  const HifzuHeroCard({
    required this.child,
    this.padding = const EdgeInsets.all(HifzuSpacing.xl),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
        ),
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F7257D8),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: child,
      ),
    );
  }
}
