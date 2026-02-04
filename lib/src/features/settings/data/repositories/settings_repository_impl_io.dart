import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_locale.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required SharedPreferences prefs}) : _prefs = prefs;

  final SharedPreferences _prefs;

  static const _kLocale = 'settings.locale';
  static const _kThemeMode = 'settings.themeMode';
  static const _kShowLunar = 'settings.showLunar';
  static const _kShowHolidays = 'settings.showHolidays';
  static const _kBackgroundImagePath = 'settings.backgroundImagePath';

  @override
  AppLocale readLocale() => AppLocale.fromLanguageCode(_prefs.getString(_kLocale));

  @override
  Future<void> writeLocale(AppLocale locale) async {
    await _prefs.setString(_kLocale, locale.languageCode);
  }

  @override
  AppThemeMode readThemeMode() => AppThemeMode.fromValue(_prefs.getString(_kThemeMode));

  @override
  Future<void> writeThemeMode(AppThemeMode mode) async {
    await _prefs.setString(_kThemeMode, mode.value);
  }

  @override
  bool readShowLunar() => _prefs.getBool(_kShowLunar) ?? true;

  @override
  Future<void> writeShowLunar(bool value) async {
    await _prefs.setBool(_kShowLunar, value);
  }

  @override
  bool readShowHolidays() => _prefs.getBool(_kShowHolidays) ?? true;

  @override
  Future<void> writeShowHolidays(bool value) async {
    await _prefs.setBool(_kShowHolidays, value);
  }

  @override
  String? readBackgroundImagePath() => _prefs.getString(_kBackgroundImagePath);

  @override
  Future<String> saveBackgroundImage(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final backgroundsDir = Directory('${appDir.path}/backgrounds');
    if (!backgroundsDir.existsSync()) {
      backgroundsDir.createSync(recursive: true);
    }

    final sourceFile = File(sourcePath);
    final ext = _safeExtension(sourcePath);
    final fileName = 'bg_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = '${backgroundsDir.path}/$fileName';

    await sourceFile.copy(destPath);
    await _prefs.setString(_kBackgroundImagePath, destPath);
    return destPath;
  }

  @override
  Future<void> clearBackgroundImage() async {
    final path = _prefs.getString(_kBackgroundImagePath);
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
    await _prefs.remove(_kBackgroundImagePath);
  }

  String _safeExtension(String path) {
    final dot = path.lastIndexOf('.');
    if (dot == -1 || dot == path.length - 1) return '.jpg';
    final ext = path.substring(dot).toLowerCase();
    if (ext.length > 5) return '.jpg';
    return ext;
  }
}

