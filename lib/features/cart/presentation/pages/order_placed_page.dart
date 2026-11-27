import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/cart/cart_routes.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, this.args});

  final OrderPlacedArgs? args;

  @override
  Widget build(BuildContext context) {
    final restaurantName = args?.restaurantName ?? context.l10n.restaurant;
    final minutes = args?.estimatedDeliveryMinutes ?? 0;
    final orderId = args?.orderId ?? '—';
    final eta = minutes > 0 ? '$minutes-${minutes + 5}' : '25-35';

    return SliverScaffold(
      sideContentPadding: 16.w,
      appBar: const CustomSliverAppBar(
        toolbarHeight: 0,
        expandedHeight: kToolbarHeight,
        flexibleChild: SizedBox.shrink(),
      ),
      bodyList: [
        SizedBox(height: 18.w),
        Assets.icons.orderPlaced.svg(width: 300.w, height: 242.w),
        SizedBox(height: 32.w),
        Text(
          context.l10n.orderPlaced,
          style: context.textTheme.headlineSmall.semiBold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 12.w),
        Text(
          context.l10n.preparingOrderEta(restaurantName, eta),
          style: context.textTheme.bodyMedium.withColor(
            context.colors.textTertiary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 32.w),
        CustomContainer(
          radiusAll: 12.r,
          color: context.colors.bgSecondary,
          paddingHorizontal: 12.w,
          paddingVertical: 16.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.orderId,
                style: context.textTheme.bodyMedium.withColor(
                  context.colors.textSecondary,
                ),
              ),
              Text(
                orderId,
                style: context.textTheme.titleMedium.bold.withColor(
                  context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 32.w),
        CustomButton(
          label: context.l10n.trackOrder,
          onPressed: () {
            final trackingOrderId = args?.trackingOrderId ?? '';
            if (trackingOrderId.isEmpty) return;
            context.push(RoutePaths.tracking(trackingOrderId));
          },
        ),
        SizedBox(height: 12.w),
        CustomButton(
          text: context.l10n.backToHome,
          backgroundColor: Colors.transparent,
          textColor: context.colors.textPrimary,
          bordersColor: context.colors.borderPrimary,
          onPressed: () => context.go(RoutePaths.foodTab),
        ),
        SizedBox(height: 100.h),
      ],
    );
  }
}
