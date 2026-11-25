import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/storage/app_preferences.dart';

/// The user's chosen [ThemeMode], persisted in [AppPreferences].
final class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferences) : super(_preferences.themeMode);

  final AppPreferences _preferences;

  Future<void> updateTheme(ThemeMode mode) async {
    emit(mode);
    await _preferences.setThemeMode(mode);
  }

  String get currentThemeName => switch (state) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };

  Future<void> updateThemeFromName(String themeName) =>
      updateTheme(switch (themeName) {
        'Light' => ThemeMode.light,
        'Dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      });
}
