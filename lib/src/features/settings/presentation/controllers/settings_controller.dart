import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../di/providers.dart';
import '../../domain/entities/app_locale.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_mode.dart';

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final repo = ref.read(settingsRepositoryProvider);
    return AppSettings(
      locale: repo.readLocale(),
      themeMode: repo.readThemeMode(),
      showLunar: repo.readShowLunar(),
      showHolidays: repo.readShowHolidays(),
      backgroundImagePath: repo.readBackgroundImagePath(),
    );
  }

  Future<void> setLocale(AppLocale locale) async {
    if (state.locale == locale) return;
    final repo = ref.read(settingsRepositoryProvider);
    state = state.copyWith(locale: locale);
    await repo.writeLocale(locale);
  }

  Future<void> toggleLocale() async {
    final next = state.locale == AppLocale.vi ? AppLocale.en : AppLocale.vi;
    await setLocale(next);
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (state.themeMode == mode) return;
    final repo = ref.read(settingsRepositoryProvider);
    state = state.copyWith(themeMode: mode);
    await repo.writeThemeMode(mode);
  }

  Future<void> setShowLunar(bool value) async {
    if (state.showLunar == value) return;
    final repo = ref.read(settingsRepositoryProvider);
    state = state.copyWith(showLunar: value);
    await repo.writeShowLunar(value);
  }

  Future<void> setShowHolidays(bool value) async {
    if (state.showHolidays == value) return;
    final repo = ref.read(settingsRepositoryProvider);
    state = state.copyWith(showHolidays: value);
    await repo.writeShowHolidays(value);
  }

  Future<void> setBackgroundImageFromPath(String sourcePath) async {
    final repo = ref.read(settingsRepositoryProvider);
    final storedPath = await repo.saveBackgroundImage(sourcePath);
    state = state.copyWith(backgroundImagePath: storedPath);
  }

  Future<void> clearBackgroundImage() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.clearBackgroundImage();
    state = state.copyWith(clearBackgroundImage: true);
  }
}

