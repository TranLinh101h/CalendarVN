import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app/calendar_app.dart';
import 'src/core/notifications/notification_service.dart';
import 'src/di/providers.dart';
import 'src/features/calendar/domain/services/holiday_service.dart';
import 'src/features/calendar/data/repositories/day_entry_repository_impl.dart';
import 'src/features/settings/domain/entities/app_locale.dart';
import 'src/features/settings/data/repositories/settings_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settingsRepo = SettingsRepositoryImpl(prefs: prefs);
  final dayEntryRepo = DayEntryRepositoryImpl(prefs: prefs);
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.requestPermissions();
  _scheduleHolidayNotifications(notificationService, settingsRepo.readLocale());

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepo),
        dayEntryRepositoryProvider.overrideWithValue(dayEntryRepo),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const CalendarApp(),
    ),
  );
}

void _scheduleHolidayNotifications(
  NotificationService notificationService,
  AppLocale locale,
) {
  // Use Vietnam time zone for holiday conversion.
  const timeZone = 7.0;
  final service = HolidayService();
  final now = DateTime.now();
  final years = [now.year, now.year + 1];

  for (final y in years) {
    final holidays = service.holidaysForYear(y, timeZone: timeZone);
    for (final h in holidays) {
      if (h.date.isBefore(DateTime(now.year, now.month, now.day))) continue;
      final name = locale == AppLocale.en ? h.nameEn : h.nameVi;
      notificationService.scheduleHoliday(
        h.date,
        name: name,
      );
    }
  }
}
