import 'package:book_explorer/core/localization/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts in English and remembers a switch to Arabic', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cubit = LocaleCubit(preferences);

    expect(cubit.state.languageCode, 'en');

    await cubit.setLocale(LocaleCubit.arabic);

    expect(cubit.state.languageCode, 'ar');
    expect(preferences.getString('app_language_code'), 'ar');
  });

  test('restores the language saved by a previous launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_language_code': 'ar',
    });
    final preferences = await SharedPreferences.getInstance();

    final cubit = LocaleCubit(preferences);

    expect(cubit.state.languageCode, 'ar');
  });

  test('falls back to English when the stored language is not supported', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_language_code': 'fr',
    });
    final preferences = await SharedPreferences.getInstance();

    final cubit = LocaleCubit(preferences);

    expect(cubit.state.languageCode, 'en');
  });

  test('toggles between the two supported languages', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cubit = LocaleCubit(preferences);

    await cubit.toggle();
    expect(cubit.state.languageCode, 'ar');

    await cubit.toggle();
    expect(cubit.state.languageCode, 'en');
  });

  test('ignores a language the app does not ship', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cubit = LocaleCubit(preferences);

    await cubit.setLocale(const Locale('fr'));

    expect(cubit.state.languageCode, 'en');
  });
}
