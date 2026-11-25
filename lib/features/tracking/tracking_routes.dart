import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/services/directions_api_client.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_bloc.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_event.dart';
import 'package:cheering/features/tracking/presentation/pages/order_tracking_map_page.dart';
import 'package:cheering/features/tracking/presentation/pages/order_tracking_page.dart';

final List<RouteBase> trackingRoutes = [
  GoRoute(
    path: RoutePaths.orderTracking,
    builder: (context, state) => BlocProvider(
      create: (_) =>
          getIt<OrderTrackingBloc>()
            ..add(OrderTrackingRequested(state.pathParameters['id'] ?? '')),
      child: const OrderTrackingPage(),
    ),
  ),
  GoRoute(
    path: RoutePaths.orderTrackingMap,
    // The map shows the tracking opened on the previous screen.
    redirect: (context, state) =>
        state.extra is OrderTracking ? null : RoutePaths.ordersTab,
    builder: (context, state) => OrderTrackingMapPage(
      tracking: state.extra! as OrderTracking,
      directions: getIt<DirectionsApiClient>(),
    ),
  ),
];
