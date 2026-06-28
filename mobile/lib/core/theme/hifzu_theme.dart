import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

/// HIFZU V2 Light Theme
///
/// Semantic colour mapping:
///   primary         → HifzuPalette.purple   (CTAs, progress)
///   onPrimary       → Colors.white
///   primaryContainer → HifzuPalette.softPurple
///   secondary       → HifzuPalette.teal     (reserved accent)
///   surface         → HifzuPalette.cream    (scaffold background)
///   surfaceContainerHighest → HifzuPalette.surfaceAlt
///   error           → HifzuPalette.danger
final ThemeData hifzuLightTheme = ThemeData(
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: HifzuPalette.purple,
    onPrimary: Colors.white,
    primaryContainer: HifzuPalette.softPurple,
    onPrimaryContainer: HifzuPalette.deepPurple,
    secondary: HifzuPalette.teal,
    onSecondary: Colors.white,
    secondaryContainer: HifzuPalette.mint,
    onSecondaryContainer: HifzuPalette.ink,
    error: HifzuPalette.danger,
    onError: Colors.white,
    surface: HifzuPalette.cream,
    onSurface: HifzuPalette.ink,
    onSurfaceVariant: HifzuPalette.muted,
    outline: HifzuPalette.border,
    outlineVariant: HifzuPalette.lavender,
  ),
  useMaterial3: true,
  scaffoldBackgroundColor: HifzuPalette.cream,

  // ── Typography ────────────────────────────────────────────────────────────
  textTheme: HifzuTypography.textTheme(
    ThemeData.light().textTheme,
    color: HifzuPalette.ink,
  ),

  // ── Page transitions ──────────────────────────────────────────────────────
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: HifzuPageTransitionBuilder(),
      TargetPlatform.iOS: HifzuPageTransitionBuilder(),
      TargetPlatform.macOS: HifzuPageTransitionBuilder(),
    },
  ),

  // ── Card ──────────────────────────────────────────────────────────────────
  cardTheme: CardThemeData(
    color: HifzuPalette.surface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.xl),
      side: const BorderSide(color: HifzuPalette.border),
    ),
    margin: EdgeInsets.zero,
  ),

  // ── AppBar ────────────────────────────────────────────────────────────────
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

  // ── Navigation bar ────────────────────────────────────────────────────────
  navigationBarTheme: NavigationBarThemeData(
    height: 66,
    elevation: 0,
    backgroundColor: HifzuPalette.surface,
    indicatorColor: HifzuPalette.softPurple,
    surfaceTintColor: Colors.transparent,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? HifzuTypography.navLabelSelected
          : HifzuTypography.navLabel,
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? HifzuPalette.deepPurple
            : HifzuPalette.muted,
        size: 22,
      ),
    ),
  ),

  // ── Divider ───────────────────────────────────────────────────────────────
  dividerTheme: const DividerThemeData(
    color: HifzuPalette.border,
    thickness: 1,
    space: 1,
  ),

  // ── Input ─────────────────────────────────────────────────────────────────
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: HifzuPalette.surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: HifzuSpacing.lg + 2, // 18px
      vertical: HifzuSpacing.lg + 2,   // 18px
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      borderSide: const BorderSide(color: HifzuPalette.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      borderSide: const BorderSide(color: HifzuPalette.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      borderSide: const BorderSide(color: HifzuPalette.purple, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      borderSide: const BorderSide(color: HifzuPalette.danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      borderSide: const BorderSide(color: HifzuPalette.danger, width: 2),
    ),
    labelStyle: HifzuTypography.bodyMedium.copyWith(color: HifzuPalette.muted),
    floatingLabelStyle: HifzuTypography.labelLarge.copyWith(
      color: HifzuPalette.purple,
    ),
    errorStyle: HifzuTypography.caption.copyWith(color: HifzuPalette.danger),
    helperStyle: HifzuTypography.caption,
  ),

  // ── Buttons ───────────────────────────────────────────────────────────────
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: HifzuPalette.purple,
      foregroundColor: Colors.white,
      disabledBackgroundColor: HifzuPalette.softPurple,
      disabledForegroundColor: HifzuPalette.muted,
      minimumSize: const Size.fromHeight(52),
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.xl,
        vertical: HifzuSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
      ),
      textStyle: HifzuTypography.titleSmall.copyWith(color: Colors.white),
      elevation: 0,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: HifzuPalette.deepPurple,
      side: const BorderSide(color: HifzuPalette.border),
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.lg,
        vertical: HifzuSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
      ),
      textStyle: HifzuTypography.titleSmall.copyWith(
        color: HifzuPalette.deepPurple,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: HifzuPalette.deepPurple,
      minimumSize: const Size(48, 44),
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.xs,
      ),
      textStyle: HifzuTypography.titleSmall.copyWith(
        color: HifzuPalette.deepPurple,
      ),
    ),
  ),

  // ── Icon Button ───────────────────────────────────────────────────────────
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: HifzuPalette.ink,
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.all(HifzuSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.md),
      ),
    ),
  ),

  // ── FAB ───────────────────────────────────────────────────────────────────
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: HifzuPalette.purple,
    foregroundColor: Colors.white,
    elevation: 2,
    focusElevation: 2,
    hoverElevation: 3,
    shape: CircleBorder(),
  ),

  // ── Chip ──────────────────────────────────────────────────────────────────
  chipTheme: ChipThemeData(
    backgroundColor: HifzuPalette.surfaceAlt,
    selectedColor: HifzuPalette.softPurple,
    side: const BorderSide(color: HifzuPalette.border),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.pill),
    ),
    labelStyle: HifzuTypography.labelLarge.copyWith(color: HifzuPalette.ink),
    padding: const EdgeInsets.symmetric(
      horizontal: HifzuSpacing.md,
      vertical: HifzuSpacing.xs,
    ),
  ),

  // ── Tooltip ───────────────────────────────────────────────────────────────
  tooltipTheme: TooltipThemeData(
    decoration: BoxDecoration(
      color: HifzuPalette.ink,
      borderRadius: BorderRadius.circular(HifzuRadii.sm),
    ),
    textStyle: HifzuTypography.caption.copyWith(color: Colors.white),
    padding: const EdgeInsets.symmetric(
      horizontal: HifzuSpacing.md,
      vertical: HifzuSpacing.xs,
    ),
  ),

  // ── Dialog ────────────────────────────────────────────────────────────────
  dialogTheme: DialogThemeData(
    backgroundColor: HifzuPalette.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.xxl),
    ),
    titleTextStyle: HifzuTypography.titleLarge,
    contentTextStyle: HifzuTypography.bodyMedium,
  ),

  // ── Bottom sheet ──────────────────────────────────────────────────────────
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: HifzuPalette.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(HifzuRadii.xxl),
      ),
    ),
    showDragHandle: false,
    modalElevation: 0,
    modalBackgroundColor: HifzuPalette.surface,
  ),

  // ── Progress indicator ────────────────────────────────────────────────────
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: HifzuPalette.purple,
    linearTrackColor: HifzuPalette.softPurple,
    circularTrackColor: HifzuPalette.softPurple,
    linearMinHeight: 8,
  ),

  // ── Snack bar ─────────────────────────────────────────────────────────────
  snackBarTheme: SnackBarThemeData(
    backgroundColor: HifzuPalette.ink,
    contentTextStyle: HifzuTypography.bodyMedium.copyWith(color: Colors.white),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.md),
    ),
    behavior: SnackBarBehavior.floating,
    elevation: 4,
  ),

  // ── List tile ─────────────────────────────────────────────────────────────
  listTileTheme: ListTileThemeData(
    contentPadding: const EdgeInsets.symmetric(
      horizontal: HifzuSpacing.lg,
      vertical: HifzuSpacing.xs,
    ),
    titleTextStyle: HifzuTypography.titleMedium,
    subtitleTextStyle: HifzuTypography.bodySmall,
    minVerticalPadding: HifzuSpacing.md,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.md),
    ),
  ),
);

/// HIFZU V2 Dark Theme
///
/// Currently defined but not activated. Switch by passing [hifzuDarkTheme]
/// to [MaterialApp.darkTheme] and enabling [ThemeMode.system].
final ThemeData hifzuDarkTheme = ThemeData(
  colorScheme: const ColorScheme(
    brightness: Brightness.dark,
    primary: HifzuPalette.darkPrimary,
    onPrimary: HifzuPalette.darkBackground,
    primaryContainer: Color(0xFF3B2F7A),
    onPrimaryContainer: HifzuPalette.darkInk,
    secondary: HifzuPalette.teal,
    onSecondary: HifzuPalette.darkBackground,
    secondaryContainer: Color(0xFF1B4A44),
    onSecondaryContainer: HifzuPalette.darkInk,
    error: HifzuPalette.danger,
    onError: Colors.white,
    surface: HifzuPalette.darkBackground,
    onSurface: HifzuPalette.darkInk,
    onSurfaceVariant: HifzuPalette.darkMuted,
    outline: HifzuPalette.darkBorder,
    outlineVariant: Color(0xFF2E2750),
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
      borderRadius: BorderRadius.circular(HifzuRadii.xl),
      side: const BorderSide(color: HifzuPalette.darkBorder),
    ),
    margin: EdgeInsets.zero,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: HifzuPalette.darkBackground,
    foregroundColor: HifzuPalette.darkInk,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: HifzuPalette.darkInk,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: HifzuPalette.darkPrimary,
      foregroundColor: HifzuPalette.darkBackground,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
      ),
      textStyle: HifzuTypography.titleSmall,
      elevation: 0,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: HifzuPalette.darkInk,
      side: const BorderSide(color: HifzuPalette.darkBorder),
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
      ),
      textStyle: HifzuTypography.titleSmall,
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: HifzuPalette.darkPrimary,
    foregroundColor: HifzuPalette.darkBackground,
    shape: CircleBorder(),
  ),
  dividerTheme: const DividerThemeData(
    color: HifzuPalette.darkBorder,
    thickness: 1,
    space: 1,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: HifzuPalette.darkPrimary,
    linearMinHeight: 8,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: HifzuPalette.darkSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(HifzuRadii.xxl)),
    ),
    modalBackgroundColor: HifzuPalette.darkSurface,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: HifzuPalette.darkSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HifzuRadii.xxl),
    ),
    titleTextStyle:
        HifzuTypography.titleLarge.copyWith(color: HifzuPalette.darkInk),
    contentTextStyle:
        HifzuTypography.bodyMedium.copyWith(color: HifzuPalette.darkMuted),
  ),
);
