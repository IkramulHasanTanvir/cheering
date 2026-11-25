import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_event.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_event.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_bloc.dart';
import 'package:cheering/features/orders/presentation/pages/order_details_page.dart';
import 'package:cheering/features/orders/presentation/pages/orders_page.dart';
import 'package:cheering/features/orders/presentation/pages/rate_order_page.dart';

/// The orders tab, placed in the bottom-navigation shell.
final GoRoute ordersTabRoute = GoRoute(
  path: RoutePaths.ordersTab,
  builder: (context, state) => BlocProvider(
    create: (_) => getIt<OrderListBloc>()..add(const OrdersRequested()),
    child: const OrdersPage(),
  ),
);

final List<RouteBase> ordersRoutes = [
  GoRoute(
    path: RoutePaths.orderDetails,
    builder: (context, state) => BlocProvider(
      create: (_) =>
          getIt<OrderDetailsBloc>()
            ..add(OrderDetailsRequested(state.pathParameters['id'] ?? '')),
      child: const OrderDetailsPage(),
    ),
  ),
  GoRoute(
    path: RoutePaths.rateOrder,
    // Rating needs the order it belongs to.
    redirect: (context, state) =>
        state.extra is Order ? null : RoutePaths.ordersTab,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<RateOrderBloc>(),
      child: RateOrderPage(order: state.extra! as Order),
    ),
  ),
];
