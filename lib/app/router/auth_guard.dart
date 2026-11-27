import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/router/route_paths.dart';

abstract final class AppAuthGuard {
  // ── Protected routes (login required) ────────────────────────────────────
  static const _protectedRoutes = {
    RoutePaths.accountSettings,
    RoutePaths.cart,
    RoutePaths.ordersTab,
    RoutePaths.favorites,
    // RoutePaths.savedAddresses,
  };

  // ── Guest-only routes ─────────────────────────
  static const _guestOnlyRoutes = {
    RoutePaths.login,
    RoutePaths.password,
    RoutePaths.forgotPassword,
    RoutePaths.setPassword,
    RoutePaths.about,
    RoutePaths.onboarding,
  };

  static bool _isProtectedRoute(String location) =>
      _protectedRoutes.contains(location);

  static bool _isGuestOnlyRoute(String location) =>
      _guestOnlyRoutes.contains(location) || location.startsWith('/otp');

  static String? redirect(
    BuildContext context,
    GoRouterState state,
    AppRouterNotifier notifier,
  ) {
    final isAuth = notifier.isAuthenticated;
    final isInit = notifier.isInitialized;
    final location = state.uri.path;

    if (!isInit) {
      return location == RoutePaths.splash ? null : RoutePaths.splash;
    }

    // EPS's deep link (crshop://payment?payment_id=…) reached the router
    // instead of the payment WebView: show the orders, where a paid order
    // appears. Nothing in the link is trusted.
    if (state.uri.queryParameters.containsKey('payment_id')) {
      return isAuth ? RoutePaths.ordersTab : RoutePaths.foodTab;
    }

    if (location == RoutePaths.splash) {
      return notifier.isOnboardingSeen
          ? RoutePaths.foodTab
          : RoutePaths.onboarding;
    }
    if (location == RoutePaths.onboarding && notifier.isOnboardingSeen) {
      return RoutePaths.foodTab;
    }

    if (!isAuth && _isProtectedRoute(location)) {
      notifier.setPendingRedirect(state.uri.toString());
      return RoutePaths.login;
    }
    if (isAuth && _isGuestOnlyRoute(location)) {
      if (notifier.pendingBiometricOffer) {
        return RoutePaths.enableBiometrics;
      }

      final redirect = notifier.pendingRedirect;
      if (redirect != null && redirect.isNotEmpty) {
        notifier.setPendingRedirect(null); // Consume it
        return redirect;
      }
      return RoutePaths.foodTab;
    }
    return null;
  }
}
