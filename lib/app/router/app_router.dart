import 'package:cheering/app/router/shell_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/app/router/auth_guard.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/about/about.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/payments/payments.dart';
import 'package:cheering/features/profile/profile.dart';
import 'package:cheering/features/search/search.dart';
import 'package:cheering/features/splash/splash.dart';
import 'package:cheering/features/support/support.dart';
import 'package:cheering/features/tracking/tracking.dart';
import 'package:cheering/features/chat/chat.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: getIt<AppRouterNotifier>(),
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) =>
        AppAuthGuard.redirect(context, state, getIt<AppRouterNotifier>()),
    routes: [
      ...splashRoutes,
      ...authenticationRoutes,
      shellRoute,
      ...foodRoutes,
      ...favoritesRoutes,
      ...searchRoutes,
      ...cartRoutes,
      ...paymentsRoutes,
      ...ordersRoutes,
      ...trackingRoutes,
      ...chatRoutes,
      ...profileRoutes,
      ...addressRoutes,
      ...aboutRoutes,
      ...supportRoutes,
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Page not found: ${state.error}'),
        ),
      ),
    ),
  );
}
