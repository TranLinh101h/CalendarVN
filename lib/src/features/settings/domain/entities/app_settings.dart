import 'app_locale.dart';
import 'app_theme_mode.dart';

class AppSettings {
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.showLunar,
    required this.showHolidays,
    required this.backgroundImagePath,
  });

  final AppLocale locale;
  final AppThemeMode themeMode;
  final bool showLunar;
  final bool showHolidays;
  final String? backgroundImagePath;

  AppSettings copyWith({
    AppLocale? locale,
    AppThemeMode? themeMode,
    bool? showLunar,
    bool? showHolidays,
    String? backgroundImagePath,
    bool clearBackgroundImage = false,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      showLunar: showLunar ?? this.showLunar,
      showHolidays: showHolidays ?? this.showHolidays,
      backgroundImagePath:
          clearBackgroundImage ? null : (backgroundImagePath ?? this.backgroundImagePath),
    );
  }
}

