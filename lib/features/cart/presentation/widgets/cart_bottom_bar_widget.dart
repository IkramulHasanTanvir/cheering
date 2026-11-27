import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CartBottomBarWidget extends StatelessWidget {
  const CartBottomBarWidget({
    super.key,
    required this.totalPrice,
    this.buttonText,
    this.onPressed,
    this.errorText,
  });

  final double totalPrice;
  final String? buttonText;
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
                      style: context.textTheme.titleMedium.withColor(
                        context.colors.textPrimary,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: context.textTheme.titleMedium
                                .withColor(context.colors.textPrimary)
                                ?.copyWith(height: 1.6),
                            children: [
                              TextSpan(text: context.l10n.total),
                              TextSpan(
                                text: context.l10n.includingFeeTaxes,
                                style: context.textTheme.bodySmall.withColor(
                                  context.colors.textTertiary,
                                ),
                              ),
                              TextSpan(
                                text: context.l10n.viewDetailsBillings,
                                style: context.textTheme.bodySmall
                                    .withColor(context.colors.textSecondary)
                                    ?.copyWith(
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
              text: buttonText ?? context.l10n.proceedToCheckout,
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
