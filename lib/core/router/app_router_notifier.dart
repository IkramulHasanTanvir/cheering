import 'package:flutter/foundation.dart';

import 'package:cheering/core/storage/app_preferences.dart';

/// Session and navigation flags the router redirects on.
final class AppRouterNotifier extends ChangeNotifier {
  AppRouterNotifier(this._preferences)
    : _isOnboardingSeen = _preferences.onboardingCompleted;

  final AppPreferences _preferences;

  bool _isInitialized = false;
  bool _isAuthenticated = false;
  bool _isOnboardingSeen;
  bool _pendingBiometricOffer = false;
  String? _pendingRedirect;

  /// False until the splash screen has restored the session.
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _isAuthenticated;
  bool get isOnboardingSeen => _isOnboardingSeen;
  bool get pendingBiometricOffer => _pendingBiometricOffer;
  String? get pendingRedirect => _pendingRedirect;

  void setPendingRedirect(String? url) => _pendingRedirect = url;

  void setPendingBiometricOffer(bool value) {
    if (_pendingBiometricOffer == value) return;
    _pendingBiometricOffer = value;
    notifyListeners();
  }

  void clearPendingBiometricOffer() => setPendingBiometricOffer(false);

  void consumePendingBiometricOffer() {
    _pendingBiometricOffer = false;
    notifyListeners();
  }

  /// Called once by the splash screen after restoring the stored session, and
  /// after every successful sign-in.
  void updateAuth({required bool isAuthenticated}) {
    _isInitialized = true;
    _isAuthenticated = isAuthenticated;
    if (!isAuthenticated) _pendingBiometricOffer = false;
    notifyListeners();
  }

  /// Ends the session. Unlike [updateAuth] this does not mark start-up as
  /// finished, so a 401 that arrives while the splash is still showing cannot
  /// skip the splash.
  void signOut() {
    if (!_isAuthenticated) return;
    _isAuthenticated = false;
    _pendingBiometricOffer = false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _isOnboardingSeen = true;
    notifyListeners();
    await _preferences.setOnboardingCompleted();
  }
}
