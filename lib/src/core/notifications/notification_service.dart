import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../utils/date_only.dart';
import '../../features/calendar/domain/entities/day_note.dart';

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);

    tz.initializeTimeZones();
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
    }

    _initialized = true;
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    if (!_initialized) return;
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  Future<void> scheduleImportantDay(DateTime date, {required String title}) async {
    if (kIsWeb) return;
    if (!_initialized) return;
    final id = _importantId(date);
    final scheduled = _scheduleAt(date);
    if (scheduled == null) return;

    await _plugin.zonedSchedule(
      id,
      title,
      'Ngày quan trọng hôm nay',
      scheduled,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelImportantDay(DateTime date) async {
    if (kIsWeb) return;
    if (!_initialized) return;
    await _plugin.cancel(_importantId(date));
  }

  Future<void> scheduleNote(DateTime date, DayNote note, {required String title}) async {
    if (kIsWeb) return;
    if (!_initialized) return;
    final scheduled = _scheduleAt(date);
    if (scheduled == null) return;

    await _plugin.zonedSchedule(
      note.id,
      title,
      note.text,
      scheduled,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelNote(int noteId) async {
    if (kIsWeb) return;
    if (!_initialized) return;
    await _plugin.cancel(noteId);
  }

  Future<void> scheduleHoliday(DateTime date, {required String name}) async {
    if (kIsWeb) return;
    if (!_initialized) return;
    final id = _holidayId(date);
    final scheduled = _scheduleAt(date);
    if (scheduled == null) return;

    await _plugin.zonedSchedule(
      id,
      'Lịch Việt',
      name,
      scheduled,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  NotificationDetails _details() {
    const android = AndroidNotificationDetails(
      'calendar_reminders',
      'Calendar Reminders',
      channelDescription: 'Reminder notifications for calendar notes and important days.',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const ios = DarwinNotificationDetails();
    return const NotificationDetails(android: android, iOS: ios);
  }

  tz.TZDateTime? _scheduleAt(DateTime date) {
    final target = dateOnly(date);
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime(
      tz.local,
      target.year,
      target.month,
      target.day,
      8,
    );
    if (scheduled.isBefore(now)) return null;
    return scheduled;
  }

  int _importantId(DateTime date) =>
      date.year * 10000 + date.month * 100 + date.day;

  int _holidayId(DateTime date) =>
      50000000 + date.year * 10000 + date.month * 100 + date.day;
}
