import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/fonts.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CartBottomBarWidget extends StatelessWidget {
  const CartBottomBarWidget({
    super.key,
    required this.totalPrice,
    this.buttonText = 'Processed to checkout',
    this.onPressed,
    this.errorText,
  });

  final double totalPrice;
  final String buttonText;
  final String? errorText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return CustomContainer(
      paddingHorizontal: 16.w,
      paddingVertical: 8.w,
      color: context.colors.background,
      border: Border(top: BorderSide(color: context.colors.borderSecondary)),
      boxShadow: [
        BoxShadow(
          color: context.colors.black.withValues(alpha: 0.13),
          blurRadius: 13,
          offset: const Offset(0, -1),
        ),
      ],
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomContainer(
              paddingVertical: 12.w,
              paddingHorizontal: 16.w,
              boxShadow: [
                BoxShadow(
                  color: context.colors.black.withValues(alpha: 0.02),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
              child: hasError
                  ? Text(
                      errorText!,
                      style: context.textTheme.titleSmall
                          .withColor(context.colors.textPrimary)
                          ?.copyWith(fontSize: 16.w),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              height: 1.6,
                              fontSize: 16.w,
                              fontWeight: FontWeight.w600,
                              fontFamily: FontFamily.sFPro,
                              color: context.colors.textPrimary,
                            ),
                            children: [
                              TextSpan(text: context.l10n.total),
                              TextSpan(
                                text: context.l10n.includingFeeTaxes,
                                style: TextStyle(
                                  fontSize: 12.r,
                                  fontWeight: FontWeight.w400,
                                  color: context.colors.textTertiary,
                                ),
                              ),
                              TextSpan(
                                text: context.l10n.viewDetailsBillings,
                                style: TextStyle(
                                  fontSize: 12.r,
                                  fontWeight: FontWeight.w400,
                                  color: context.colors.textSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {},
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '৳${totalPrice.toStringAsFixed(0)}',
                          style: context.textTheme.titleMedium.withColor(
                            context.colors.primary,
                          ),
                        ),
                      ],
                    ),
            ),
            SizedBox(height: 12.w),
            CustomButton(
              isDisabled: hasError,
              text: buttonText,
              onPressed: hasError
                  ? null
                  : (onPressed ?? () => context.push(RoutePaths.checkout)),
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
