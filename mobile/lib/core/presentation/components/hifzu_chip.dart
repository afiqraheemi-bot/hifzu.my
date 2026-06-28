import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Selectable HIFZU chip for filters and compact choices.
class HifzuChip extends StatelessWidget {
  const HifzuChip({
    required this.label,
    this.selected = false,
    this.disabled = false,
    this.onSelected,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final bool disabled;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground = disabled
        ? HifzuPalette.muted
        : selected
            ? HifzuPalette.deepPurple
            : HifzuPalette.ink;

    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      label: label,
      child: AnimatedContainer(
        duration: HifzuMotion.micro,
        curve: HifzuMotion.enter,
        decoration: BoxDecoration(
          color: selected ? HifzuPalette.softPurple : HifzuPalette.surfaceAlt,
          borderRadius: BorderRadius.circular(HifzuRadii.pill),
          border: Border.all(
            color: selected ? HifzuPalette.lavender : HifzuPalette.border,
          ),
        ),
        child: InkWell(
          onTap: disabled ? null : () => onSelected?.call(!selected),
          borderRadius: BorderRadius.circular(HifzuRadii.pill),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HifzuSpacing.md,
              vertical: HifzuSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: HifzuSpacing.lg, color: foreground),
                  const SizedBox(width: HifzuSpacing.xs),
                ],
                Text(label, style: HifzuTypography.labelLarge.copyWith(color: foreground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
