// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calendar_vn/src/app/calendar_app.dart';
import 'package:calendar_vn/src/di/providers.dart';
import 'package:calendar_vn/src/features/calendar/domain/entities/day_entry.dart';
import 'package:calendar_vn/src/features/calendar/domain/repositories/day_entry_repository.dart';
import 'package:calendar_vn/src/features/settings/domain/entities/app_locale.dart';
import 'package:calendar_vn/src/features/settings/domain/entities/app_theme_mode.dart';
import 'package:calendar_vn/src/features/settings/domain/repositories/settings_repository.dart';

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<void> clearBackgroundImage() async {}

  @override
  String? readBackgroundImagePath() => null;

  @override
  AppLocale readLocale() => AppLocale.vi;

  @override
  bool readShowHolidays() => true;

  @override
  bool readShowLunar() => true;

  @override
  AppThemeMode readThemeMode() => AppThemeMode.system;

  @override
  Future<String> saveBackgroundImage(String sourcePath) async => sourcePath;

  @override
  Future<void> writeLocale(AppLocale locale) async {}

  @override
  Future<void> writeShowHolidays(bool value) async {}

  @override
  Future<void> writeShowLunar(bool value) async {}

  @override
  Future<void> writeThemeMode(AppThemeMode mode) async {}
}

class _FakeDayEntryRepository implements DayEntryRepository {
  @override
  Map<String, DayEntry> readAll() => {};

  @override
  Future<void> writeAll(Map<String, DayEntry> entries) async {}
}

void main() {
  testWidgets('Calendar app boots', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(_FakeSettingsRepository()),
          dayEntryRepositoryProvider.overrideWithValue(_FakeDayEntryRepository()),
        ],
        child: const CalendarApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Lịch Việt'), findsOneWidget);
  });
}
