import '../entities/app_locale.dart';
import '../entities/app_theme_mode.dart';

abstract class SettingsRepository {
  AppLocale readLocale();
  Future<void> writeLocale(AppLocale locale);

  AppThemeMode readThemeMode();
  Future<void> writeThemeMode(AppThemeMode mode);

  bool readShowLunar();
  Future<void> writeShowLunar(bool value);

  bool readShowHolidays();
  Future<void> writeShowHolidays(bool value);

  String? readBackgroundImagePath();

  /// Persist the picked file into app-owned storage (when supported) and store
  /// the resulting path in settings. Returns the stored path.
  Future<String> saveBackgroundImage(String sourcePath);

  /// Clears the saved background image and setting.
  Future<void> clearBackgroundImage();
}

