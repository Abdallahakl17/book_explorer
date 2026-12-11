import 'package:flutter/material.dart';

/// One seed colour drives both themes, so light and dark stay consistent.
class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF2E6F6A);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
    );
  }
}
