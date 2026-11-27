import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/common_widgets/custom_filter_chip.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/features/orders/presentation/bloc/order_list_state.dart';

class _OrderTab {
  const _OrderTab(this.label, this.filter);
  final String Function(AppLocalizations l10n) label;
  final String? filter;
}

final _tabs = [
  _OrderTab((l) => l.tabAll, null),
  _OrderTab((l) => l.tabOngoing, 'ACTIVE'),
  _OrderTab((l) => l.delivered, 'DELIVERED'),
  _OrderTab((l) => l.statusCancelled, 'CANCELLED'),
];

class OrderStatusTabs extends StatelessWidget {
  const OrderStatusTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderListBloc, OrderListState>(
      buildWhen: (previous, current) =>
          previous.query.statusFilter != current.query.statusFilter,
      builder: (context, state) {
        final selected = state.query.statusFilter;

        return SizedBox(
          height: 44.w,
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: _tabs.length,
            separatorBuilder: (_, _) => SizedBox(width: 6.w),
            itemBuilder: (context, index) {
              final tab = _tabs[index];

              return CustomFilterChip(
                label: tab.label(context.l10n),
                isSelected: tab.filter == selected,
                onTap: () {
                  context.read<OrderListBloc>().add(
                    OrdersRequested(OrdersQuery(statusFilter: tab.filter)),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
