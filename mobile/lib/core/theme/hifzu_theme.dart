import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// The active HIFZU light theme. Visually equivalent to the previous
/// inline `ThemeData` in `HifzuApp`, plus a `CardTheme` so [HifzuCard] and
/// Material `Card`s share consistent rounding/elevation.
final ThemeData hifzuLightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: HifzuPalette.purple,
    primary: HifzuPalette.purple,
    surface: HifzuPalette.cream,
  ),
  useMaterial3: true,
  scaffoldBackgroundColor: HifzuPalette.cream,
  textTheme: HifzuTypography.textTheme(
    ThemeData.light().textTheme,
    color: HifzuPalette.ink,
  ),
  cardTheme: CardThemeData(
    color: HifzuPalette.surface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      side: const BorderSide(color: HifzuPalette.border),
    ),
    margin: EdgeInsets.zero,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: HifzuPalette.cream,
    foregroundColor: HifzuPalette.ink,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: HifzuPalette.ink,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 72,
    elevation: 0,
    backgroundColor: HifzuPalette.surface,
    indicatorColor: HifzuPalette.softPurple,
    surfaceTintColor: Colors.transparent,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.selected)
            ? HifzuPalette.deepPurple
            : HifzuPalette.muted,
        fontSize: 12,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w600,
      ),
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? HifzuPalette.deepPurple
            : HifzuPalette.muted,
        size: 23,
      ),
    ),
  ),
  dividerTheme: const DividerThemeData(color: HifzuPalette.border),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: HifzuPalette.surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      borderSide: const BorderSide(color: HifzuPalette.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      borderSide: const BorderSide(color: HifzuPalette.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      borderSide: const BorderSide(color: HifzuPalette.purple, width: 2),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: HifzuPalette.purple,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      ),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: HifzuPalette.deepPurple,
      side: const BorderSide(color: HifzuPalette.border),
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      ),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: HifzuPalette.deepPurple,
      minimumSize: const Size(48, 48),
      textStyle: const TextStyle(fontWeight: FontWeight.w800),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: HifzuPalette.purple,
    foregroundColor: Colors.white,
    elevation: 2,
    focusElevation: 2,
    hoverElevation: 3,
  ),
);

/// HIFZU dark theme — "dark mode ready" per the design system, mirroring
/// [hifzuLightTheme]'s shapes/spacing with the dark palette tokens.
/// Not activated by default (see `HifzuApp.themeMode`); provided so dark
/// mode can be turned on without a follow-up design pass.
final ThemeData hifzuDarkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: HifzuPalette.darkPrimary,
    brightness: Brightness.dark,
    primary: HifzuPalette.darkPrimary,
    surface: HifzuPalette.darkSurface,
  ),
  useMaterial3: true,
  scaffoldBackgroundColor: HifzuPalette.darkBackground,
  textTheme: HifzuTypography.textTheme(
    ThemeData.dark().textTheme,
    color: HifzuPalette.darkInk,
  ),
  cardTheme: CardThemeData(
    color: HifzuPalette.darkSurfaceAlt,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      side: const BorderSide(color: HifzuPalette.darkBorder),
    ),
    margin: EdgeInsets.zero,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: HifzuPalette.darkPrimary,
      foregroundColor: HifzuPalette.darkBackground,
      minimumSize: const Size.fromHeight(56),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      ),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: HifzuPalette.darkInk,
      side: const BorderSide(color: HifzuPalette.darkBorder),
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.md + 2),
      ),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: HifzuPalette.darkPrimary,
    foregroundColor: HifzuPalette.darkBackground,
  ),
);
