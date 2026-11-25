import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Small, non-sensitive user settings persisted on the device.
///
/// One Hive box replaces the four boxes older versions used; their values are
/// copied over once by [open]. Secrets belong in [TokenStorage], not here.
final class AppPreferences {
  AppPreferences._(this._box);

  static const String _boxName = 'preferences';

  static const String _themeKey = 'theme_mode';
  static const String _localeKey = 'locale_code';
  static const String _onboardingKey = 'onboarding_completed';
  static const String _recentSearchesKey = 'recent_searches';

  /// Maximum number of remembered search queries.
  static const int maxRecentSearches = 8;

  final Box<Object> _box;

  /// `Hive.initFlutter()` must have been called first.
  static Future<AppPreferences> open() async {
    final preferences = AppPreferences._(await Hive.openBox<Object>(_boxName));
    await preferences._migrateLegacyBoxes();
    return preferences;
  }

  // ── Theme ──────────────────────────────────────────────────────────────────

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_box.get(_themeKey)] ?? ThemeMode.system;

  Future<void> setThemeMode(ThemeMode mode) => _box.put(_themeKey, mode.name);

  // ── Locale ─────────────────────────────────────────────────────────────────

  Locale get locale => Locale(_box.get(_localeKey) as String? ?? 'en');

  Future<void> setLocale(Locale locale) =>
      _box.put(_localeKey, locale.languageCode);

  // ── Onboarding ─────────────────────────────────────────────────────────────

  bool get onboardingCompleted => _box.get(_onboardingKey) as bool? ?? false;

  Future<void> setOnboardingCompleted() => _box.put(_onboardingKey, true);

  // ── Recent searches ────────────────────────────────────────────────────────

  List<String> get recentSearches =>
      (_box.get(_recentSearchesKey) as List?)?.whereType<String>().toList() ??
      const [];

  /// Moves [query] to the front, without case-insensitive duplicates.
  Future<void> addRecentSearch(String query) {
    final normalized = query.trim();
    if (normalized.isEmpty) return Future.value();
    final lower = normalized.toLowerCase();
    final updated = [
      normalized,
      for (final item in recentSearches)
        if (item.toLowerCase() != lower) item,
    ].take(maxRecentSearches).toList();
    return _box.put(_recentSearchesKey, updated);
  }

  Future<void> clearRecentSearches() => _box.delete(_recentSearchesKey);

  // ── Migration ──────────────────────────────────────────────────────────────

  /// Copies values from the per-setting boxes of older versions, then deletes
  /// those boxes. Runs only while they still exist on disk.
  Future<void> _migrateLegacyBoxes() async {
    Future<void> migrate(
      String box,
      Future<void> Function(Box<dynamic> legacy) copy,
    ) async {
      if (!await Hive.boxExists(box)) return;
      final legacy = await Hive.openBox<dynamic>(box);
      await copy(legacy);
      await legacy.deleteFromDisk();
    }

    await migrate('theme_settings', (legacy) async {
      final value = legacy.get('theme_mode');
      if (value is String) await _box.put(_themeKey, value);
    });
    await migrate('locale_settings', (legacy) async {
      final value = legacy.get('locale_code');
      if (value is String) await _box.put(_localeKey, value);
    });
    await migrate('onboarding_settings', (legacy) async {
      if (legacy.get('is_onboarding_completed') == true) {
        await _box.put(_onboardingKey, true);
      }
    });
    await migrate('recent_searches', (legacy) async {
      final raw = legacy.get('queries');
      if (raw is! String) return;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          await _box.put(
            _recentSearchesKey,
            decoded.whereType<String>().toList(),
          );
        }
      } on FormatException {
        // Corrupt legacy value: nothing worth keeping.
      }
    });
  }
}
