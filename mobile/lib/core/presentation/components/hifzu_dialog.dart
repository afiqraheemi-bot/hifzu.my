import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/hifzu_button.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

enum HifzuDialogTone { confirmation, warning, success }

/// Token-aligned dialog body. Prefer [showHifzuDialog] for presentation.
class HifzuDialog extends StatelessWidget {
  const HifzuDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.tone = HifzuDialogTone.confirmation,
    super.key,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final HifzuDialogTone tone;

  @override
  Widget build(BuildContext context) {
    final icon = switch (tone) {
      HifzuDialogTone.confirmation => Icons.help_outline_rounded,
      HifzuDialogTone.warning => Icons.warning_amber_rounded,
      HifzuDialogTone.success => Icons.check_circle_outline_rounded,
    };
    final color = switch (tone) {
      HifzuDialogTone.confirmation => HifzuPalette.purple,
      HifzuDialogTone.warning => HifzuPalette.warning,
      HifzuDialogTone.success => HifzuPalette.success,
    };

    return Dialog(
      backgroundColor: HifzuPalette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HifzuRadii.xxl)),
      child: Container(
        padding: const EdgeInsets.all(HifzuSpacing.xxl),
        decoration: BoxDecoration(
          color: HifzuPalette.surface,
          borderRadius: BorderRadius.circular(HifzuRadii.xxl),
          boxShadow: HifzuPalette.shadowDialog,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: HifzuSpacing.xxxl),
            const SizedBox(height: HifzuSpacing.lg),
            Text(title, textAlign: TextAlign.center, style: HifzuTypography.titleLarge),
            const SizedBox(height: HifzuSpacing.sm),
            Text(body, textAlign: TextAlign.center, style: HifzuTypography.bodyMedium),
            const SizedBox(height: HifzuSpacing.xxl),
            Row(
              children: [
                if (cancelLabel != null) ...[
                  Expanded(
                    child: HifzuButton.ghost(
                      label: cancelLabel!,
                      onPressed: onCancel ?? () => Navigator.of(context).maybePop(false),
                    ),
                  ),
                  const SizedBox(width: HifzuSpacing.sm),
                ],
                Expanded(
                  child: HifzuButton(
                    label: confirmLabel,
                    variant: tone == HifzuDialogTone.warning
                        ? HifzuButtonVariant.danger
                        : HifzuButtonVariant.primary,
                    onPressed: onConfirm ?? () => Navigator.of(context).maybePop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showHifzuDialog<T>({
  required BuildContext context,
  required HifzuDialog dialog,
}) {
  return showDialog<T>(context: context, builder: (_) => dialog);
}
