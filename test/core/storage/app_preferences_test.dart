import 'dart:convert';
import 'dart:io';

import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('prefs_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  group('AppPreferences', () {
    test('defaults on a fresh install', () async {
      final prefs = await AppPreferences.open();
      expect(prefs.themeMode, ThemeMode.system);
      expect(prefs.locale, const Locale('en'));
      expect(prefs.onboardingCompleted, isFalse);
      expect(prefs.recentSearches, isEmpty);
    });

    test('migrates values from the legacy boxes and deletes them', () async {
      await (await Hive.openBox<String>(
        'theme_settings',
      )).put('theme_mode', 'dark');
      await (await Hive.openBox<String>(
        'locale_settings',
      )).put('locale_code', 'bn');
      await (await Hive.openBox<bool>(
        'onboarding_settings',
      )).put('is_onboarding_completed', true);
      await (await Hive.openBox<String>(
        'recent_searches',
      )).put('queries', jsonEncode(['pizza', 'burger']));
      await Hive.close();

      final prefs = await AppPreferences.open();

      expect(prefs.themeMode, ThemeMode.dark);
      expect(prefs.locale, const Locale('bn'));
      expect(prefs.onboardingCompleted, isTrue);
      expect(prefs.recentSearches, ['pizza', 'burger']);
      for (final legacy in [
        'theme_settings',
        'locale_settings',
        'onboarding_settings',
        'recent_searches',
      ]) {
        expect(await Hive.boxExists(legacy), isFalse, reason: legacy);
      }
    });

    test('values survive reopening', () async {
      final prefs = await AppPreferences.open();
      await prefs.setThemeMode(ThemeMode.light);
      await prefs.setOnboardingCompleted();
      await Hive.close();

      final reopened = await AppPreferences.open();
      expect(reopened.themeMode, ThemeMode.light);
      expect(reopened.onboardingCompleted, isTrue);
    });

    test('recent searches: newest first, no duplicates, capped', () async {
      final prefs = await AppPreferences.open();
      for (var i = 0; i < 10; i++) {
        await prefs.addRecentSearch('q$i');
      }
      await prefs.addRecentSearch('Q5');

      expect(prefs.recentSearches.first, 'Q5');
      expect(prefs.recentSearches, hasLength(AppPreferences.maxRecentSearches));
      expect(
        prefs.recentSearches.where((q) => q.toLowerCase() == 'q5'),
        hasLength(1),
      );
    });
  });

  group('AppRouterNotifier', () {
    test('signOut during start-up does not finish start-up', () async {
      final notifier = AppRouterNotifier(await AppPreferences.open());

      notifier.signOut();
      expect(notifier.isInitialized, isFalse);

      notifier.updateAuth(isAuthenticated: true);
      notifier.signOut();
      expect(notifier.isInitialized, isTrue);
      expect(notifier.isAuthenticated, isFalse);
    });

    test('completeOnboarding is persisted', () async {
      final notifier = AppRouterNotifier(await AppPreferences.open());
      await notifier.completeOnboarding();
      await Hive.close();

      expect((await AppPreferences.open()).onboardingCompleted, isTrue);
    });
  });
}
