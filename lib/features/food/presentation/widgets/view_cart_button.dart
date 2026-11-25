import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ViewCartButton extends StatelessWidget {
  const ViewCartButton({
    super.key,
    required this.itemCount,
    required this.totalPrice,
    required this.onTap,
  });
  final int itemCount;
  final double totalPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GestureDetector(
        onTap: onTap,
        child: CustomContainer(
          width: double.infinity,
          radiusAll: 99.r,
          color: context.colors.primary,
          paddingHorizontal: 20.w,
          paddingVertical: 14.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.cartItemCount(itemCount),
                style: context.textTheme.titleMedium.medium.withColor(
                  context.colors.white,
                ),
              ),
              Text(
                context.l10n.viewCartTotal(totalPrice.toInt()),
                style: context.textTheme.titleMedium.withColor(
                  context.colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
