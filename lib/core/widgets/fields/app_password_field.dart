import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/fields/field_decoration.dart';

/// A password input with a show/hide button. Validates as a password unless
/// a [validator] is given.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.style = const FieldStyle(),
    this.textInputAction,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final FieldStyle style;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      label: widget.labelText,
      field: TextFormField(
        controller: widget.controller,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: widget.textInputAction,
        obscureText: _obscured,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        cursorColor: context.colors.textPrimary,
        cursorWidth: 1.5,
        onFieldSubmitted: widget.onFieldSubmitted,
        validator: resolveValidator(
          validator: widget.validator,
          type: ValidatorType.password,
          label: widget.labelText ?? widget.hintText,
        ),
        style: fieldTextStyle(context),
        decoration: widget.style.decoration(
          context,
          hintText: widget.hintText,
          suffixIcon: IconButton(
            onPressed: () => setState(() => _obscured = !_obscured),
            icon: Icon(
              _obscured
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: context.colors.iconSecondary,
              size: 20.r,
            ),
          ),
        ),
      ),
    );
  }
}
