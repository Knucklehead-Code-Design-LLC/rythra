import 'package:flutter/material.dart';

import 'rythra_tokens.g.dart';

abstract final class RythraTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: RythraTokens.accent,
      brightness: Brightness.light,
      surface: RythraTokens.backgroundSurface,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: '.SF Pro Text',
      colorScheme: colorScheme,
    );
    return base.copyWith(
      scaffoldBackgroundColor: RythraTokens.backgroundCanvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: RythraTokens.transparent,
      textTheme: base.textTheme.copyWith(
        headlineSmall: const TextStyle(
          color: RythraTokens.textPrimary,
          fontFamily: '.SF Pro Display',
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 32 / 24,
          letterSpacing: -0.2,
        ),
        bodyMedium: const TextStyle(
          color: RythraTokens.textSecondary,
          fontSize: 14,
          height: 20 / 14,
        ),
        bodySmall: const TextStyle(
          color: RythraTokens.textSecondary,
          fontSize: 13,
          height: 18 / 13,
        ),
        labelMedium: const TextStyle(
          color: RythraTokens.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 16 / 12,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  static ThemeData dark() {
    final lightTheme = light();
    final scheme = ColorScheme.fromSeed(
      seedColor: RythraTokens.accentDark,
      brightness: Brightness.dark,
      surface: RythraTokens.backgroundSurfaceDark,
    );
    return lightTheme.copyWith(
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: RythraTokens.backgroundCanvasDark,
      textTheme: lightTheme.textTheme.apply(
        bodyColor: RythraTokens.textSecondaryDark,
        displayColor: RythraTokens.textPrimaryDark,
      ),
    );
  }
}
