import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/storage/app_preferences.dart';

/// The user's chosen app language, persisted in [AppPreferences].
final class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._preferences) : super(_preferences.locale);

  final AppPreferences _preferences;

  Future<void> updateLocale(Locale locale) async {
    emit(locale);
    await _preferences.setLocale(locale);
  }

  String get currentLanguageName =>
      state.languageCode == 'bn' ? 'Bangla' : 'English';

  Future<void> updateLocaleFromName(String languageName) =>
      updateLocale(Locale(languageName == 'Bangla' ? 'bn' : 'en'));
}
