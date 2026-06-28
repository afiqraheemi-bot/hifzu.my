import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

enum HifzuCardVariant { standard, elevated, hero, soft }

/// HIFZU V2 content surface. Use [HifzuCard.hero] only for non-Quran hero
/// content; Quran text must remain on plain surface/cream cards.
class HifzuCard extends StatelessWidget {
  const HifzuCard({
    required this.child,
    this.variant = HifzuCardVariant.standard,
    this.padding = const EdgeInsets.all(HifzuSpacing.lg),
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  const HifzuCard.elevated({
    required this.child,
    this.padding = const EdgeInsets.all(HifzuSpacing.lg),
    this.onTap,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuCardVariant.elevated;

  const HifzuCard.hero({
    required this.child,
    this.padding = const EdgeInsets.all(HifzuSpacing.xl),
    this.onTap,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuCardVariant.hero;

  const HifzuCard.soft({
    required this.child,
    this.padding = const EdgeInsets.all(HifzuSpacing.lg),
    this.onTap,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuCardVariant.soft;

  final Widget child;
  final HifzuCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isHero = variant == HifzuCardVariant.hero;
    final radius = BorderRadius.circular(HifzuRadii.xl);
    final surface = AnimatedContainer(
      duration: HifzuMotion.quick,
      curve: HifzuMotion.enter,
      padding: padding,
      decoration: BoxDecoration(
        color: isHero ? HifzuPalette.purple : _background,
        gradient: isHero
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
              )
            : null,
        borderRadius: radius,
        border: Border.all(color: isHero ? HifzuPalette.purple : HifzuPalette.border),
        boxShadow: _shadows,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: isHero ? HifzuPalette.surface : HifzuPalette.ink),
        child: child,
      ),
    );

    if (onTap == null) return surface;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(onTap: onTap, borderRadius: radius, child: surface),
      ),
    );
  }

  Color get _background => switch (variant) {
        HifzuCardVariant.standard => HifzuPalette.surface,
        HifzuCardVariant.elevated => HifzuPalette.surface,
        HifzuCardVariant.hero => HifzuPalette.purple,
        HifzuCardVariant.soft => HifzuPalette.surfaceAlt,
      };

  List<BoxShadow> get _shadows => switch (variant) {
        HifzuCardVariant.standard => HifzuPalette.shadowCard,
        HifzuCardVariant.elevated => HifzuPalette.shadowCard,
        HifzuCardVariant.hero => HifzuPalette.shadowHero,
        HifzuCardVariant.soft => const [],
      };
}
