import 'package:flutter/foundation.dart';
import 'package:upgrader/upgrader.dart';

class AppUpdateConfig {
  AppUpdateConfig._();

  static final Upgrader upgrader = Upgrader(
    debugLogging: kDebugMode,
    durationUntilAlertAgain: const Duration(days: 1),
  );
}
