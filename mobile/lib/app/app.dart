import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/app/router/app_router.dart';
import 'package:hifzu_mobile/core/theme/hifzu_theme.dart';

class HifzuApp extends ConsumerWidget {
  const HifzuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Hifzu.my',
      debugShowCheckedModeBanner: false,
      theme: hifzuLightTheme,
      // Dark theme is defined and ready (see HIFZU_DESIGN_SYSTEM.md) but kept
      // inactive for now so existing visual behavior is unchanged.
      darkTheme: hifzuDarkTheme,
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
