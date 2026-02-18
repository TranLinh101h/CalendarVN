import 'package:flutter_test/flutter_test.dart';
import 'package:calendar_vn/src/features/calendar/domain/services/vn_lunar_converter.dart';

void main() {
  test('Solar to Lunar conversion for Tet 2024 (VN timezone)', () {
    const timeZone = 7.0;
    final solar = DateTime(2024, 2, 10);
    final lunar = VnLunarConverter.solarToLunar(solar, timeZone: timeZone);

    expect(lunar.day, 1);
    expect(lunar.month, 1);
    expect(lunar.year, 2024);
    expect(lunar.isLeapMonth, isFalse);
  });

  test('Lunar to Solar conversion for Tet 2025 (VN timezone)', () {
    const timeZone = 7.0;
    final solar = VnLunarConverter.lunarToSolar(
      lunarDay: 1,
      lunarMonth: 1,
      lunarYear: 2025,
      isLeapMonth: false,
      timeZone: timeZone,
    );

    // Known Tet date: 2025-01-29 (Vietnam)
    expect(solar.year, 2025);
    expect(solar.month, 1);
    expect(solar.day, 29);
  });
}

