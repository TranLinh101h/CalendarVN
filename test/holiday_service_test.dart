import 'package:flutter_test/flutter_test.dart';
import 'package:calendar_vn/src/features/calendar/domain/services/holiday_service.dart';

void main() {
  test('Holiday service includes key solar holidays', () {
    final service = HolidayService();
    const timeZone = 7.0;
    final holidays = service.holidaysForYear(2025, timeZone: timeZone);

    final hasApril30 = holidays.any((h) => h.date.month == 4 && h.date.day == 30);
    final hasMay1 = holidays.any((h) => h.date.month == 5 && h.date.day == 1);
    final hasSep2 = holidays.any((h) => h.date.month == 9 && h.date.day == 2);

    expect(hasApril30, isTrue);
    expect(hasMay1, isTrue);
    expect(hasSep2, isTrue);
  });

  test('Holiday service includes Tet (lunar)', () {
    final service = HolidayService();
    const timeZone = 7.0;
    final holidays = service.holidaysForYear(2025, timeZone: timeZone);

    // Tet 2025: 2025-01-29 (Mung 1)
    final hasTet = holidays.any((h) => h.date.year == 2025 && h.date.month == 1 && h.date.day == 29);
    expect(hasTet, isTrue);
  });
}

