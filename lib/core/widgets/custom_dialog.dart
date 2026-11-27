import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/widgets/widgets.dart';

class CustomDialog extends StatelessWidget {
  const CustomDialog({
    super.key,
    required this.title,
    this.buttonLabel,
    required this.onTapButton,
    this.buttonBgColor,
    this.buttonLabelColor = Colors.white,
    this.description,
    this.content,
    this.titleColor,
    this.isLoading = false,
    this.icon,
  });
  final String title;
  final String? description;
  final String? buttonLabel;
  final Color? buttonBgColor;
  final Color? buttonLabelColor;
  final Color? titleColor;
  final Widget? content;
  final Widget? icon;
  final VoidCallback onTapButton;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final resolvedTitleColor = titleColor ?? context.colors.textPrimary;
    final resolvedBgColor = buttonBgColor ?? context.colors.primary;

    return Dialog(
      backgroundColor: context.colors.background,
      insetPadding: EdgeInsets.symmetric(horizontal: 44.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 24.w, 24.w, 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, SizedBox(height: 24.w)],
                Text(
                  title,
                  style: context.textTheme.titleLarge.semiBold.withColor(
                    resolvedTitleColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                //SizedBox(height: 8.w),
                if (description != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8.w),
                    child: Text(
                      description!,
                      style: context.textTheme.bodyMedium.withColor(
                        context.colors.textTertiary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (content != null) ...[SizedBox(height: 24.w), content!],
                SizedBox(height: 24.w),
                CustomButton(
                  height: 48.w,
                  fontSize: 16.r,
                  backgroundColor: resolvedBgColor,
                  foregroundColor: buttonLabelColor,
                  onPressed: isLoading ? null : onTapButton.call,
                  label: buttonLabel ?? context.l10n.confirm,
                ),
              ],
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(40.r),
                ),
                child: Center(
                  child: CircularProgressIndicator(
                    color: context.colors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
