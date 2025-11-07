import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';
import 'package:datanet/chart_theme.dart';

ThemeData buildLightTheme({DesignTokens? tokens, bool highContrast = false}) {
  final base = ThemeData.light(useMaterial3: true);
  final primary = tokens?.color('primary/600', Brightness.light, fallback: const Color(0xFF1F6FD4)) ?? const Color(0xFF1F6FD4);
  final secondary = tokens?.color('accent/600', Brightness.light, fallback: const Color(0xFF1E9F90)) ?? const Color(0xFF1E9F90);
  final background = tokens?.color('background', Brightness.light, fallback: const Color(0xFFF9FBFE)) ?? const Color(0xFFF9FBFE);
  final surface = tokens?.color('surface', Brightness.light, fallback: Colors.white) ?? Colors.white;
  final surfaceVariant = tokens?.color('surface-variant', Brightness.light, fallback: const Color(0xFFEEF3F9)) ?? const Color(0xFFEEF3F9);
  final onBackground = tokens?.color('on-background', Brightness.light, fallback: const Color(0xFF0F141A)) ?? const Color(0xFF0F141A);
  final onSurface = tokens?.color('on-surface', Brightness.light, fallback: const Color(0xFF121821)) ?? const Color(0xFF121821);
  final error = tokens?.color('error/600', Brightness.light, fallback: const Color(0xFFC94545)) ?? const Color(0xFFC94545);
  final spacing = SpacingTokens(
    xs: tokens?.spacing('xs') ?? 4,
    sm: tokens?.spacing('sm') ?? 8,
    md: tokens?.spacing('md') ?? 16,
    lg: tokens?.spacing('lg') ?? 24,
    xl: tokens?.spacing('xl') ?? 32,
    xxl: tokens?.spacing('xxl') ?? 48,
  );
  final typography = TypographyTokens(
    h1: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, height: 1.25),
    body: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
  );
  final chart = ChartTokens(
    categorical: [
      tokens?.color('primary/600', Brightness.light) ?? const Color(0xFF1F6FD4),
      tokens?.color('accent/600', Brightness.light) ?? const Color(0xFF1E9F90),
    ],
    sequential: const [Color(0xFFE8F3FF), Color(0xFF1F6FD4)],
    diverging: const [Color(0xFFC94545), Color(0xFFEEF3F9), Color(0xFF1E9F90)],
  );
  final colorScheme = base.colorScheme.copyWith(
    primary: primary,
    secondary: secondary,
    background: background,
    surface: surface,
    onBackground: onBackground,
    onSurface: onSurface,
    error: error,
  );
  return base.copyWith(
    colorScheme: colorScheme,
    appBarTheme: const AppBarTheme(centerTitle: false),
    extensions: <ThemeExtension<dynamic>>[
      spacing,
      typography,
      chart,
      FocusRingTokens(
        color: tokens?.color('focus-ring', Brightness.light, fallback: secondary) ?? secondary,
        thickness: highContrast ? 3.0 : 2.0,
      ),
      ElevationTokens.from(tokens),
      MotionTokens.from(tokens),
      ChartTheme.from(base.copyWith(colorScheme: colorScheme)),
      InteractionStateTokens.from(tokens),
    ],
    scaffoldBackgroundColor: background,
    dividerColor: surfaceVariant,
    snackBarTheme: SnackBarThemeData(backgroundColor: surface, contentTextStyle: TextStyle(color: onSurface)),
    tooltipTheme: TooltipThemeData(textStyle: TextStyle(color: onSurface), decoration: BoxDecoration(color: surface, border: Border.all(color: surfaceVariant))),
  );
}

ThemeData buildDarkTheme({DesignTokens? tokens, bool highContrast = false}) {
  final base = ThemeData.dark(useMaterial3: true);
  final primary = tokens?.color('primary/600', Brightness.dark, fallback: const Color(0xFF68A2F0)) ?? const Color(0xFF68A2F0);
  final secondary = tokens?.color('accent/600', Brightness.dark, fallback: const Color(0xFF6BD4C7)) ?? const Color(0xFF6BD4C7);
  final background = tokens?.color('background', Brightness.dark, fallback: const Color(0xFF0C1117)) ?? const Color(0xFF0C1117);
  final surface = tokens?.color('surface', Brightness.dark, fallback: const Color(0xFF0F1621)) ?? const Color(0xFF0F1621);
  final surfaceVariant = tokens?.color('surface-variant', Brightness.dark, fallback: const Color(0xFF142033)) ?? const Color(0xFF142033);
  final onBackground = tokens?.color('on-background', Brightness.dark, fallback: const Color(0xFFE6EEF9)) ?? const Color(0xFFE6EEF9);
  final onSurface = tokens?.color('on-surface', Brightness.dark, fallback: const Color(0xFFDBE6F7)) ?? const Color(0xFFDBE6F7);
  final error = tokens?.color('error/600', Brightness.dark, fallback: const Color(0xFFE07A7A)) ?? const Color(0xFFE07A7A);
  final spacing = SpacingTokens(
    xs: tokens?.spacing('xs') ?? 4,
    sm: tokens?.spacing('sm') ?? 8,
    md: tokens?.spacing('md') ?? 16,
    lg: tokens?.spacing('lg') ?? 24,
    xl: tokens?.spacing('xl') ?? 32,
    xxl: tokens?.spacing('xxl') ?? 48,
  );
  final typography = TypographyTokens(
    h1: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, height: 1.25),
    body: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
  );
  final chart = ChartTokens(
    categorical: [
      tokens?.color('primary/600', Brightness.dark) ?? const Color(0xFF68A2F0),
      tokens?.color('accent/600', Brightness.dark) ?? const Color(0xFF6BD4C7),
    ],
    sequential: const [Color(0xFFE8F3FF), Color(0xFF1F6FD4)],
    diverging: const [Color(0xFFC94545), Color(0xFFEEF3F9), Color(0xFF1E9F90)],
  );
  final colorScheme = base.colorScheme.copyWith(
    primary: primary,
    secondary: secondary,
    background: background,
    surface: surface,
    onBackground: onBackground,
    onSurface: onSurface,
    error: error,
  );
  return base.copyWith(
    colorScheme: colorScheme,
    appBarTheme: const AppBarTheme(centerTitle: false),
    extensions: <ThemeExtension<dynamic>>[
      spacing,
      typography,
      chart,
      FocusRingTokens(
        color: tokens?.color('focus-ring', Brightness.dark, fallback: secondary) ?? secondary,
        thickness: highContrast ? 3.0 : 2.0,
      ),
      ElevationTokens.from(tokens),
      MotionTokens.from(tokens),
      ChartTheme.from(base.copyWith(colorScheme: colorScheme)),
      InteractionStateTokens.from(tokens),
    ],
    scaffoldBackgroundColor: background,
    dividerColor: surfaceVariant,
    snackBarTheme: SnackBarThemeData(backgroundColor: surface, contentTextStyle: TextStyle(color: onSurface)),
    tooltipTheme: TooltipThemeData(textStyle: TextStyle(color: onSurface), decoration: BoxDecoration(color: surface, border: Border.all(color: surfaceVariant))),
  );
}
