import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/fields/field_decoration.dart';

/// The app's text input: an optional label above a [TextFormField].
///
/// Required by default. Pass `validatorType: null` for an optional field, or
/// another [ValidatorType] (email, phone, ...).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.labelSpacing,
    this.hintText,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.style = const FieldStyle(),
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.validatorType = ValidatorType.required,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines,
    this.minLines,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? labelText;
  final double? labelSpacing;
  final String? hintText;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Widget? suffixIcon;
  final FieldStyle style;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValidatorType? validatorType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool enabled;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      label: labelText,
      spacing: labelSpacing,
      field: TextFormField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        enabled: enabled,
        readOnly: readOnly,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        minLines: minLines,
        maxLines: maxLines,
        cursorColor: context.colors.textPrimary,
        cursorWidth: 1.5,
        onTap: onTap,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        validator: resolveValidator(
          validator: validator,
          type: validatorType,
          label: labelText ?? hintText,
        ),
        style: fieldTextStyle(context),
        decoration: style.decoration(
          context,
          hintText: hintText,
          prefixIcon: prefixIcon,
          prefixIconConstraints: prefixIconConstraints,
          suffixIcon: suffixIcon == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: suffixIcon,
                ),
          suffixIconConstraints: BoxConstraints(
            minWidth: 40.w,
            minHeight: 24.w,
          ),
        ),
      ),
    );
  }
}
