import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_event.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_state.dart';
import 'package:cheering/features/orders/presentation/widgets/order_card.dart';
import 'package:cheering/features/orders/presentation/widgets/order_loading_widget.dart';
import 'package:cheering/features/orders/presentation/widgets/order_status_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderListBloc, OrderListState>(
      builder: (context, state) {
        return SliverScaffold(
          onRefresh: () async {
            final bloc = context.read<OrderListBloc>();
            bloc.add(OrdersRequested(bloc.state.query));
          },
          appBar: CustomSliverAppBar(
            showLeading: false,
            toolbarHeight: 18.w,
            flexibleChild: Text(
              context.l10n.order,
              style: context.textTheme.titleSmall?.copyWith(fontSize: 18.r),
            ),
            expandedHeight: 108.w,
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(44.w),
              child: const OrderStatusTabs(),
            ),
          ),
          bodyList: switch (state.status) {
            OrderListStatus.initial ||
            OrderListStatus.loading => [const OrderLoadingWidget()],
            OrderListStatus.failure => [
              EmptyState(
                icon: Assets.images.orderEmpty.image(width: 76.w, height: 76.w),
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            OrderListStatus.success when state.orders.isEmpty => [
              EmptyState(
                icon: Assets.images.orderEmpty.image(width: 76.w, height: 76.w),
                message: context.l10n.noOrderYet,
                subMessage: context.l10n.looksLikeYouHavenT2,
                buttonText: context.l10n.favoritesExploreButton,
                onPressed: () {
                  context.go(RoutePaths.foodTab);
                },
              ),
            ],
            OrderListStatus.success => [
              SizedBox(height: 16.w),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverList.separated(
                  itemCount: state.orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.w),
                  itemBuilder: (context, index) {
                    return CustomItemAnimator(
                      index: index,
                      child: OrderCard(order: state.orders[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 120.w),
            ],
          },
        );
      },
    );
  }
}
