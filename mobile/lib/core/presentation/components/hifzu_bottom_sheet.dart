import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// Standard HIFZU V2 bottom-sheet container.
class HifzuBottomSheet extends StatelessWidget {
  const HifzuBottomSheet({
    required this.title,
    required this.body,
    this.actions = const [],
    this.showCloseButton = true,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: HifzuPalette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(HifzuRadii.xxl)),
        boxShadow: HifzuPalette.shadowSheet,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            HifzuSpacing.lg,
            HifzuSpacing.lg,
            HifzuSpacing.lg,
            bottomInset + HifzuSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: HifzuTypography.titleLarge)),
                    if (showCloseButton)
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
                const SizedBox(height: HifzuSpacing.lg),
                body,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: HifzuSpacing.xxl),
                  ...actions,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
