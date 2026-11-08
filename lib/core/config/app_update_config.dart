import 'package:flutter/foundation.dart';
import 'package:upgrader/upgrader.dart';

class AppUpdateConfig {
  AppUpdateConfig._();

  static final Upgrader upgrader = Upgrader(
    debugLogging: kDebugMode,
    // Set debugDisplayAlways to true temporarily if you need to test the dialog in development
    debugDisplayAlways: false,
    durationUntilAlertAgain: const Duration(days: 1),
  );
}
