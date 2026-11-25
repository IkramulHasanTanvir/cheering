import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/utils/assets/fonts.gen.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';

/// The app's typography scale, mapped onto Material 3 [TextTheme] roles.
///
/// Sizes come from the Figma file. Prefer these roles over hand-written
/// `fontSize`s:
///
/// ```dart
/// Text('Restaurants', style: context.textTheme.titleLarge)
/// Text('Free delivery', style: context.textTheme.labelMedium?.semiBold)
/// ```
///
/// | Role           | Size | Weight |
/// |----------------|------|--------|
/// | headlineSmall  | 24   | 700    |
/// | titleLarge     | 20   | 700    |
/// | titleMedium    | 16   | 600    |
/// | titleSmall     | 14   | 600    |
/// | bodyLarge      | 16   | 400    |
/// | bodyMedium     | 14   | 400    |
/// | bodySmall      | 12   | 400    |
/// | labelLarge     | 14   | 500    |
/// | labelMedium    | 12   | 500    |
/// | labelSmall     | 11   | 500    |
abstract final class AppTextTheme {
  /// Must be called below `ScreenUtilInit`, because sizes scale with `.r`.
  static TextTheme build(AppThemeColors colors) {
    TextStyle style(double size, FontWeight weight) => TextStyle(
      fontFamily: FontFamily.sFPro,
      fontSize: size.r,
      fontWeight: weight,
      color: colors.textPrimary,
    );

    return TextTheme(
      headlineSmall: style(24, FontWeight.w700),
      titleLarge: style(20, FontWeight.w700),
      titleMedium: style(16, FontWeight.w600),
      titleSmall: style(14, FontWeight.w600),
      bodyLarge: style(16, FontWeight.w400),
      bodyMedium: style(14, FontWeight.w400),
      bodySmall: style(12, FontWeight.w400),
      labelLarge: style(14, FontWeight.w500),
      labelMedium: style(12, FontWeight.w500),
      labelSmall: style(11, FontWeight.w500),
    );
  }
}

extension AppTextThemeContext on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
}

/// Small modifiers so call sites stay one readable line. They work on the
/// nullable roles of [TextTheme] directly:
///
/// ```dart
/// context.textTheme.labelMedium.semiBold.withColor(context.colors.primary)
/// ```
extension TextStyleModifiers on TextStyle? {
  TextStyle? get regular => this?.copyWith(fontWeight: FontWeight.w400);
  TextStyle? get medium => this?.copyWith(fontWeight: FontWeight.w500);
  TextStyle? get semiBold => this?.copyWith(fontWeight: FontWeight.w600);
  TextStyle? get bold => this?.copyWith(fontWeight: FontWeight.w700);

  /// Same style in [color]; `null` keeps the theme color.
  TextStyle? withColor(Color? color) =>
      color == null ? this : this?.copyWith(color: color);
}
