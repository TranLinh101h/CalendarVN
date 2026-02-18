import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/season.dart';
import '../core/notifications/notification_service.dart';
import '../features/calendar/domain/repositories/day_entry_repository.dart';
import '../features/calendar/domain/services/holiday_service.dart';
import '../features/calendar/presentation/controllers/calendar_controller.dart';
import '../features/calendar/domain/entities/day_entry.dart';
import '../features/calendar/presentation/controllers/day_entry_controller.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/domain/repositories/settings_repository.dart';
import '../features/settings/presentation/controllers/settings_controller.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError('settingsRepositoryProvider must be overridden in main().');
});

final dayEntryRepositoryProvider = Provider<DayEntryRepository>((ref) {
  throw UnimplementedError('dayEntryRepositoryProvider must be overridden in main().');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final holidayServiceProvider = Provider<HolidayService>((ref) => HolidayService());

final calendarControllerProvider =
    NotifierProvider<CalendarController, CalendarState>(CalendarController.new);

final dayEntryControllerProvider =
    NotifierProvider<DayEntryController, Map<String, DayEntry>>(DayEntryController.new);

/// Used to derive seasonal colors (reacts to calendar navigation).
final seedDateProvider = Provider<DateTime>((ref) {
  return ref.watch(calendarControllerProvider).focusedMonth;
});

final seasonProvider = Provider<Season>((ref) {
  return Season.fromMonth(ref.watch(seedDateProvider).month);
});
