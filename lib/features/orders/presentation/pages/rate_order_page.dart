import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_event.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_state.dart';
import 'package:cheering/features/orders/presentation/helpers/rate_order_helper.dart';
import 'package:cheering/features/orders/presentation/widgets/rate_restaurant_card.dart';
import 'package:cheering/features/orders/presentation/widgets/rate_rider_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RateOrderPage extends StatelessWidget {
  const RateOrderPage({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final deliveryMinutes = RateOrderHelper.calculateDeliveryMinutes(
      order.placedAt,
      order.deliveredAt,
    );

    return BlocConsumer<RateOrderBloc, RateOrderState>(
      listener: (context, state) {
        if (state.status == RateOrderStatus.success) {
          ToastMessageHelper.show(context.l10n.thankYouYourReviewHas);
          Navigator.maybePop(context, true);
        } else if (state.status == RateOrderStatus.failure) {
          final message = switch (state.problem) {
            ReviewProblem.restaurantRatingMissing =>
              context.l10n.selectRestaurantRating,
            ReviewProblem.riderRatingMissing => context.l10n.selectRiderRating,
            null => state.failure?.localized(context.l10n),
          };
          if (message != null) ToastMessageHelper.show(message);
        }
      },
      builder: (context, state) {
        final isLoading = state.status == RateOrderStatus.loading;
        return SliverScaffold(
          backgroundColor: context.colors.bgSecondary,
          sideContentPadding: 16.w,
          appBar: CustomSliverAppBar(
            title: context.l10n.rateYourOrder,
            backgroundColor: context.colors.bgSecondary.withValues(alpha: 0.8),
          ),
          bottomNavigationBar: CustomButton(
            label: context.l10n.submitReview,
            isLoading: isLoading,
            onPressed: isLoading
                ? null
                : () => context.read<RateOrderBloc>().add(
                    ReviewSubmitted(
                      orderId: order.id,
                      hasRider: order.rider != null,
                    ),
                  ),
          ),
          bodyList: [
            SizedBox(height: 12.w),
            RateRestaurantCard(
              restaurantName: order.restaurantName,
              restaurantLogoUrl: order.restaurantLogoUrl,
              tags: RateOrderHelper.tags(context.l10n),
              selectedTags: state.selectedTags,
              onTagToggle: (tag) =>
                  context.read<RateOrderBloc>().add(ReviewTagToggled(tag)),
              rating: state.restaurantRating,
              onRatingChanged: (rating) => context.read<RateOrderBloc>().add(
                RestaurantRatingChanged(rating),
              ),
              onCommentChanged: (comment) => context.read<RateOrderBloc>().add(
                ReviewCommentChanged(comment),
              ),
            ),
            if (order.rider != null) ...[
              SizedBox(height: 16.w),
              RateRiderCard(
                rider: order.rider!,
                rating: state.riderRating,
                deliveryMinutes: deliveryMinutes,
                onChanged: (rating) => context.read<RateOrderBloc>().add(
                  RiderRatingChanged(rating),
                ),
              ),
            ],
            SizedBox(height: 144.w),
          ],
        );
      },
    );
  }
}
