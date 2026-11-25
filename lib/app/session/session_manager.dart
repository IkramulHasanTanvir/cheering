import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/profile/profile.dart';

/// The one place that reacts to the user signing in or out.
///
/// Features never reset each other. They sign in or out through
/// [AppRouterNotifier], and this class loads or clears every piece of
/// per-user state. Covers manual logout, forced logout (refresh token
/// rejected) and restoring a session at start-up.
final class SessionManager {
  SessionManager({
    required this._auth,
    required this._cache,
    required this._profile,
    required this._cart,
    required this._address,
    required this._favorites,
    required this._pushTokens,
  });

  final AppRouterNotifier _auth;
  final CacheService _cache;
  final ProfileBloc _profile;
  final CartBloc _cart;
  final AddressBloc _address;
  final FavoritesBloc _favorites;
  final PushTokens _pushTokens;

  bool _wasSignedIn = false;

  /// Starts listening. Call once at start-up, before the first frame.
  void start() {
    _wasSignedIn = _auth.isAuthenticated;
    _auth.addListener(_onAuthChanged);
  }

  @visibleForTesting
  void dispose() => _auth.removeListener(_onAuthChanged);

  void _onAuthChanged() {
    final isSignedIn = _auth.isAuthenticated;
    if (isSignedIn == _wasSignedIn) return;
    _wasSignedIn = isSignedIn;
    isSignedIn ? _onSignedIn() : _onSignedOut();
  }

  void _onSignedIn() {
    // Covers both a fresh sign-in and a session restored at start-up.
    unawaited(_pushTokens.register());
    if (!_profile.state.hasUser && !_profile.state.isLoadProfileLoading) {
      _profile.add(const ProfileRequested());
    }
    _cart.add(const CartRequested());
    _address.add(const AddressesRequested());
  }

  Future<void> _onSignedOut() async {
    _profile.add(const ProfileCleared());
    _cart.add(const CartCleared());
    _address.add(const AddressesCleared());
    _favorites.add(const FavoritesCleared());
    CurrentLocationService.clearCache();
    await _cache.clear();
  }
}
