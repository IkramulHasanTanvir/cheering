import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/tracking/presentation/widgets/tracking_loading_widget.dart';
import 'package:cheering/features/tracking/presentation/widgets/tracking_status_header.dart';
import 'package:cheering/features/tracking/presentation/widgets/tracking_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_bloc.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_state.dart';

class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderTrackingBloc, OrderTrackingState>(
      builder: (context, state) {
        return SliverScaffold(
          sideContentPadding: 16.w,
          appBar: CustomSliverAppBar(
            backgroundColor: context.colors.background.withValues(alpha: 0),
          ),
          bodyList: switch (state.status) {
            OrderTrackingStatus.initial ||
            OrderTrackingStatus.loading => [const TrackingLoadingWidget()],
            OrderTrackingStatus.failure => [
              EmptyState(
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            OrderTrackingStatus.success when state.tracking == null => [
              EmptyState(
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            OrderTrackingStatus.success => [
              TrackingStatusHeader(tracking: state.tracking!),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.myOrder,
                    style: context.textTheme.titleMedium,
                  ),
                  Text(
                    context.l10n.details,
                    style: context.textTheme.labelMedium.withColor(
                      context.colors.textTertiary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.w),
              TrackingTimeline(tracking: state.tracking!),
              SizedBox(height: 40.w),
            ],
          },
        );
      },
    );
  }
}
