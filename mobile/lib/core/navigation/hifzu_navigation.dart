import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';

void popOrGo(BuildContext context, String fallbackLocation, {Object? result}) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop(result);
    return;
  }
  context.go(fallbackLocation);
}

void goHome(BuildContext context) {
  context.go(AppRoutes.dashboard);
}

class HifzuHomeButton extends StatelessWidget {
  const HifzuHomeButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Home',
      icon: const Icon(Icons.home_rounded),
      onPressed: onPressed ?? () => goHome(context),
    );
  }
}
