import 'package:go_router/go_router.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/cart/presentation/pages/cart_page.dart';
import 'package:cheering/features/cart/presentation/pages/checkout_page.dart';
import 'package:cheering/features/cart/presentation/pages/order_placed_page.dart';
import 'package:cheering/features/cart/presentation/pages/placing_order_page.dart';

/// What the "order placed" screen shows.
class OrderPlacedArgs {
  const OrderPlacedArgs({
    required this.restaurantName,
    required this.estimatedDeliveryMinutes,
    required this.orderId,
    this.trackingOrderId = '',
  });

  final String restaurantName;
  final int estimatedDeliveryMinutes;
  final String orderId;
  final String trackingOrderId;
}

final List<RouteBase> cartRoutes = [
  GoRoute(path: RoutePaths.cart, builder: (context, state) => const CartPage()),
  GoRoute(
    path: RoutePaths.checkout,
    builder: (context, state) => const CheckoutPage(),
  ),
  GoRoute(
    path: RoutePaths.placingOrder,
    builder: (context, state) => const PlacingOrderPage(),
  ),
  GoRoute(
    path: RoutePaths.orderPlaced,
    builder: (context, state) => OrderPlacedPage(
      args: switch (state.extra) {
        final OrderPlacedArgs args => args,
        _ => null,
      },
    ),
  ),
];
