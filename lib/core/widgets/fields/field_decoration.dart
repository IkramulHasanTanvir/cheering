import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/core/utils/validators.dart';

/// The look shared by [AppTextField] and [AppPasswordField].
///
/// Sizes are taken as given: pass `12.w`, not `12`.
@immutable
final class FieldStyle {
  const FieldStyle({
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.verticalPadding,
  });

  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;
  final double? verticalPadding;

  InputDecoration decoration(
    BuildContext context, {
    String? hintText,
    Widget? prefixIcon,
    BoxConstraints? prefixIconConstraints,
    Widget? suffixIcon,
    BoxConstraints? suffixIconConstraints,
  }) {
    final colors = context.colors;
    final radius = BorderRadius.circular(borderRadius ?? 10.r);
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
    final border = outline(borderColor ?? colors.bgTertiary, 1);
    final error = outline(colors.error, 1);

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: fillColor ?? colors.bgTertiary,
      counterText: '',
      hintText: hintText,
      hintStyle: context.textTheme.bodyMedium
          .withColor(colors.textPlaceholder)
          ?.copyWith(overflow: TextOverflow.ellipsis),
      errorStyle: context.textTheme.bodySmall.withColor(colors.error),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: verticalPadding ?? 14.h,
      ),
      prefixIcon: prefixIcon == null
          ? null
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: prefixIcon,
            ),
      prefixIconConstraints:
          prefixIconConstraints ??
          BoxConstraints(minWidth: 40.w, minHeight: 24.w),
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIconConstraints,
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: outline(borderColor ?? colors.bgTertiary, 1.5),
      errorBorder: error,
      focusedErrorBorder: error,
    );
  }
}

/// Puts [label] above [field] when there is one.
class FieldLabel extends StatelessWidget {
  const FieldLabel({
    super.key,
    required this.label,
    required this.field,
    this.spacing,
  });

  final String? label;
  final Widget field;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    if (label == null) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: spacing ?? 6.h),
          child: Text(
            label,
            style: context.textTheme.labelLarge.withColor(
              context.colors.textPrimary,
            ),
          ),
        ),
        field,
      ],
    );
  }
}

/// [validator] wins; otherwise one is built from [type], naming the field
/// after [label] in the error. A null [type] makes the field optional.
FormFieldValidator<String>? resolveValidator({
  FormFieldValidator<String>? validator,
  ValidatorType? type,
  String? label,
}) {
  if (validator != null) return validator;
  if (type == null) return null;
  return FieldValidator.of(type, label: label);
}

/// The text style typed into a field.
TextStyle? fieldTextStyle(BuildContext context) => context.textTheme.bodyMedium
    .withColor(context.colors.textPrimary)
    ?.copyWith(overflow: TextOverflow.ellipsis);
