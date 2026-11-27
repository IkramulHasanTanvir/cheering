import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_state.dart';
import 'package:cheering/features/orders/presentation/widgets/order_details_bill_card.dart';
import 'package:cheering/features/orders/presentation/widgets/order_details_delivery_card.dart';
import 'package:cheering/features/orders/presentation/widgets/order_details_items_card.dart';
import 'package:cheering/features/orders/presentation/widgets/order_details_loading_widget.dart';
import 'package:cheering/core/utils/app_date_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderDetailsBloc, OrderDetailsState>(
      builder: (context, state) {
        final order = state.order;
        final isScheduled =
            order != null &&
            order.scheduledFor != null &&
            order.scheduledFor!.isAfter(DateTime.now());
        return SliverScaffold(
          backgroundColor: context.colors.bgSecondary,
          sideContentPadding: 16.w,
          appBar: CustomSliverAppBar(
            title: context.l10n.orderDetails,
            backgroundColor: context.colors.bgSecondary.withValues(alpha: 0.8),
          ),

          bodyList: switch (state.status) {
            OrderDetailsStatus.initial ||
            OrderDetailsStatus.loading => [const OrderDetailsLoadingWidget()],
            OrderDetailsStatus.failure => [
              EmptyState(
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            OrderDetailsStatus.success when order == null => [
              EmptyState(message: context.l10n.unableToLoadOrder),
            ],
            OrderDetailsStatus.success => [
              SizedBox(height: 16.w),
              OrderDetailsItemsCard(order: order!),
              SizedBox(height: 20.w),
              OrderDetailsDeliveryCard(
                address: order.deliveryAddressText,
                paymentMethod: order.paymentMethod,
                paymentStatus: order.paymentStatus,
              ),
              SizedBox(height: 20.w),
              OrderDetailsBillCard(order: order),
              SizedBox(height: 144.w),
            ],
          },

          bottomNavigationBar: order == null || order.status == 'CANCELLED'
              ? null
              : isScheduled
              ? CustomButton(
                  label: context.l10n.orderIn(
                    AppDateFormatter.formatRemainingTime(order.scheduledFor),
                  ),
                  prefixIcon: Icon(
                    Icons.access_time,
                    color: context.colors.white,
                    size: 20.r,
                  ),
                  onPressed: () => context.push(RoutePaths.tracking(order.id)),
                )
              : order.status == 'DELIVERED'
              ? Row(
                  children: [
                    if (order.canReview) ...[
                      Expanded(
                        child: CustomButton(
                          label: context.l10n.rateOrder,
                          backgroundColor: Colors.transparent,
                          bordersColor: context.colors.borderSecondary,
                          textColor: context.colors.textPrimary,
                          onPressed: () =>
                              context.push(RoutePaths.rateOrder, extra: order),
                        ),
                      ),
                      SizedBox(width: 12.w),
                    ],

                    Expanded(
                      child: CustomButton(
                        label: context.l10n.orderAgain,
                        onPressed: order.restaurantId.isEmpty
                            ? null
                            : () => context.push(
                                RoutePaths.storeDetails(order.restaurantId),
                              ),
                      ),
                    ),
                  ],
                )
              : CustomButton(
                  label: context.l10n.trackOrder2,
                  onPressed: () => context.push(RoutePaths.tracking(order.id)),
                ),
        );
      },
    );
  }
}
