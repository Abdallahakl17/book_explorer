import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app language and remembers the choice between launches.
///
/// Switching to Arabic flips the whole layout to right to left, because the
/// direction comes from the locale rather than from hardcoded alignment.
@injectable
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._preferences) : super(_readStored(_preferences));

  final SharedPreferences _preferences;

  static const String _storageKey = 'app_language_code';

  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const List<Locale> supportedLocales = <Locale>[english, arabic];

  static Locale _readStored(SharedPreferences preferences) {
    final code = preferences.getString(_storageKey);
    for (final locale in supportedLocales) {
      if (locale.languageCode == code) return locale;
    }
    return english;
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.any((item) => item.languageCode == locale.languageCode)) {
      return;
    }
    final normalized = Locale(locale.languageCode);
    await _preferences.setString(_storageKey, normalized.languageCode);
    emit(normalized);
  }

  Future<void> toggle() async {
    await setLocale(state.languageCode == arabic.languageCode ? english : arabic);
  }
}
