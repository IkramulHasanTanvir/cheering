import 'package:flutter/material.dart';

import 'package:cheering/core/utils/assets/fonts.gen.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';

/// Builds the app's [ThemeData].
///
/// Colors live in [AppThemeColors] (a [ThemeExtension]) and typography in
/// [AppTextTheme]. Widgets read them with `context.colors` and
/// `context.textTheme`.
abstract final class AppTheme {
  static ThemeData light() =>
      _build(AppThemeColors.lightTheme, Brightness.light);

  static ThemeData dark() => _build(AppThemeColors.darkTheme, Brightness.dark);

  static ThemeData _build(AppThemeColors colors, Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? ColorScheme.light(
            primary: colors.primary,
            surface: colors.background,
            onSurface: colors.textPrimary,
            error: colors.error,
            outline: colors.outline,
          )
        : ColorScheme.dark(
            primary: colors.primary,
            surface: colors.background,
            onSurface: colors.textPrimary,
            error: colors.error,
            outline: colors.outline,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: FontFamily.sFPro,
      scaffoldBackgroundColor: colors.background,
      colorScheme: scheme,
      textTheme: AppTextTheme.build(colors),
      extensions: [colors],
    );
  }
}
