import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _FloatingBottomNav(
        currentIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

// Floating pill-shaped bottom nav on the cream scaffold background.
// Shadow lives on the outer Container so ClipRRect doesn't cut it off.
class _FloatingBottomNav extends StatelessWidget {
  const _FloatingBottomNav({
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HifzuRadii.xxl),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14241F4B),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
              BoxShadow(
                color: Color(0x08FFFFFF),
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(HifzuRadii.xxl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: NavigationBarTheme(
                data: NavigationBarTheme.of(context).copyWith(
                  height: 56,
                  backgroundColor: HifzuPalette.surface.withValues(alpha: 0.88),
                  indicatorColor: HifzuPalette.softPurple,
                  indicatorShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(HifzuRadii.pill),
                  ),
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (states) => TextStyle(
                      color: states.contains(WidgetState.selected)
                          ? HifzuPalette.deepPurple
                          : HifzuPalette.muted,
                      fontSize: 12,
                      fontWeight: states.contains(WidgetState.selected)
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                  iconTheme: WidgetStateProperty.resolveWith(
                    (states) => IconThemeData(
                      color: states.contains(WidgetState.selected)
                          ? HifzuPalette.deepPurple
                          : HifzuPalette.muted,
                      size: states.contains(WidgetState.selected) ? 24 : 23,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: onDestinationSelected,
                  destinations: const [
                    NavigationDestination(
                      tooltip: '',
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      tooltip: '',
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories_rounded),
                      label: 'Hafazan',
                    ),
                    NavigationDestination(
                      tooltip: '',
                      icon: Icon(Icons.replay_outlined),
                      selectedIcon: Icon(Icons.replay_rounded),
                      label: 'Murajaah',
                    ),
                    NavigationDestination(
                      tooltip: '',
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
