import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/hifzu_loading_indicator.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

enum HifzuButtonVariant { primary, secondary, outline, ghost, danger }

/// HIFZU V2 button with consistent radius, height, loading, disabled, and icon
/// handling. Use the named constructors for semantic intent.
class HifzuButton extends StatelessWidget {
  const HifzuButton({
    required this.label,
    required this.onPressed,
    this.variant = HifzuButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  });

  const HifzuButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuButtonVariant.primary;

  const HifzuButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuButtonVariant.secondary;

  const HifzuButton.outline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuButtonVariant.outline;

  const HifzuButton.ghost({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuButtonVariant.ghost;

  const HifzuButton.danger({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  }) : variant = HifzuButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final HifzuButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final String? semanticLabel;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(variant);
    final foreground = _enabled ? style.foreground : HifzuPalette.muted;
    final child = AnimatedSwitcher(
      duration: HifzuMotion.quick,
      switchInCurve: HifzuMotion.enter,
      switchOutCurve: HifzuMotion.exit,
      child: isLoading
          ? HifzuLoadingIndicator(
              key: const ValueKey('loading'),
              size: HifzuSpacing.xl,
              color: foreground,
              semanticLabel: 'Memuatkan $label',
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: foreground, size: HifzuSpacing.xl),
                    child: icon!,
                  ),
                  const SizedBox(width: HifzuSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HifzuTypography.titleSmall.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: semanticLabel ?? label,
      child: SizedBox(
        height: 52,
        child: Material(
          color: _enabled ? style.background : style.disabledBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HifzuRadii.lg),
            side: BorderSide(color: _enabled ? style.border : HifzuPalette.border),
          ),
          child: InkWell(
            onTap: _enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(HifzuRadii.lg),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: HifzuSpacing.xl),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonStyle _styleFor(HifzuButtonVariant variant) {
    return switch (variant) {
      HifzuButtonVariant.primary => const _ButtonStyle(
          background: HifzuPalette.purple,
          foreground: HifzuPalette.surface,
          border: HifzuPalette.purple,
          disabledBackground: HifzuPalette.softPurple,
        ),
      HifzuButtonVariant.secondary => const _ButtonStyle(
          background: HifzuPalette.softPurple,
          foreground: HifzuPalette.deepPurple,
          border: HifzuPalette.softPurple,
          disabledBackground: HifzuPalette.surfaceAlt,
        ),
      HifzuButtonVariant.outline => const _ButtonStyle(
          background: HifzuPalette.surface,
          foreground: HifzuPalette.deepPurple,
          border: HifzuPalette.border,
          disabledBackground: HifzuPalette.surfaceAlt,
        ),
      HifzuButtonVariant.ghost => const _ButtonStyle(
          background: Colors.transparent,
          foreground: HifzuPalette.deepPurple,
          border: Colors.transparent,
          disabledBackground: Colors.transparent,
        ),
      HifzuButtonVariant.danger => const _ButtonStyle(
          background: HifzuPalette.danger,
          foreground: HifzuPalette.surface,
          border: HifzuPalette.danger,
          disabledBackground: HifzuPalette.dangerSoft,
        ),
    };
  }
}

class _ButtonStyle {
  const _ButtonStyle({
    required this.background,
    required this.foreground,
    required this.border,
    required this.disabledBackground,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final Color disabledBackground;
}
