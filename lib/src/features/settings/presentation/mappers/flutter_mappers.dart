import 'package:flutter/material.dart';

import '../../domain/entities/app_locale.dart';
import '../../domain/entities/app_theme_mode.dart';

extension AppLocaleX on AppLocale {
  Locale toLocale() => Locale(languageCode);
}

extension AppThemeModeX on AppThemeMode {
  ThemeMode toThemeMode() {
    return switch (this) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  }
}

