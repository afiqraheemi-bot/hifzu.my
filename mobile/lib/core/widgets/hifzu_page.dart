import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

class HifzuPage extends StatelessWidget {
  const HifzuPage({required this.child, this.maxWidth = 760, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

abstract final class HifzuPageInsets {
  static const list = EdgeInsets.fromLTRB(
    HifzuSpacing.lg,
    HifzuSpacing.md,
    HifzuSpacing.lg,
    HifzuSpacing.xxxl,
  );
}
