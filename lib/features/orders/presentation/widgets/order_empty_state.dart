import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderEmptyState extends StatelessWidget {
  const OrderEmptyState({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, -0.25),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Assets.icons.emptyOrder.svg(),
            SizedBox(height: 20.w),
            Text(
              message ?? 'No orders',
              style: context.textTheme.titleSmall?.copyWith(fontSize: 16),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4.w),
            Text(
              context.l10n.yourOrdersWillAppearHere,
              style: context.textTheme.bodySmall.withColor(
                context.colors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
