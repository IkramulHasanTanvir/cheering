import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:cheering/app/app.dart';
import 'package:cheering/app/router/app_router.dart';
import 'package:cheering/app/di/dependencies.dart';
import 'package:cheering/app/session/session_manager.dart';
import 'package:cheering/core/cache/hive_cache_store.dart';
import 'package:cheering/core/config/app_config.dart';
import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/core/storage/token_storage.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/firebase_options.dart';

/// Initializes everything the first frame needs, then runs the app.
///
/// Independent work runs in parallel. Work the first frame does not need
/// (notification setup, which may show a permission prompt) runs after
/// [runApp].
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  // Bounded image memory, to avoid out-of-memory crashes on low-end phones.
  PaintingBinding.instance.imageCache
    ..maximumSize = 100
    ..maximumSizeBytes = 50 << 20;

  AppConfig.initialize();
  await Hive.initFlutter();

  final (_, tokens, preferences, cacheStore, biometricStore) = await (
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    TokenStorage.open(),
    AppPreferences.open(),
    HiveCacheStore.open(),
    BiometricStore.open(),
  ).wait;

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  configureDependencies(
    getIt,
    cacheStore: cacheStore,
    tokens: tokens,
    preferences: preferences,
    biometricStore: biometricStore,
  );
  getIt<SessionManager>().start();

  await (
    getIt<DeviceBiometrics>().loadKind(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  ).wait;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  NotificationService.openLocation = AppRouter.router.push;
  runApp(const App());

  unawaited(NotificationService.init());
}

void _installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  // Keep the app alive on unhandled async errors instead of crashing.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true;
  };
}
