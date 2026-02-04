import '../../../../core/utils/date_only.dart';
import '../entities/holiday.dart';
import 'vn_lunar_converter.dart';

class HolidayService {
  List<Holiday> holidaysForYear(int year, {required double timeZone}) {
    final holidays = <Holiday>[];

    // Solar (Gregorian) holidays.
    holidays.addAll([
      Holiday(
        date: DateTime(year, 1, 1),
        nameVi: 'Tết dương lịch',
        nameEn: 'New Year\'s Day',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: DateTime(year, 3, 8),
        nameVi: 'Ngày Quốc tế Phụ nữ',
        nameEn: 'International Women\'s Day',
        kind: HolidayKind.observance,
      ),
      Holiday(
        date: DateTime(year, 4, 30),
        nameVi: 'Ngày Giải phóng miền Nam',
        nameEn: 'Reunification Day',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: DateTime(year, 5, 1),
        nameVi: 'Ngày Quốc tế Lao động',
        nameEn: 'International Workers\' Day',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: DateTime(year, 9, 2),
        nameVi: 'Quốc khánh',
        nameEn: 'National Day',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: DateTime(year, 10, 20),
        nameVi: 'Ngày Phụ nữ Việt Nam',
        nameEn: 'Vietnamese Women\'s Day',
        kind: HolidayKind.observance,
      ),
      Holiday(
        date: DateTime(year, 11, 20),
        nameVi: 'Ngày Nhà giáo Việt Nam',
        nameEn: 'Vietnamese Teachers\' Day',
        kind: HolidayKind.observance,
      ),
      Holiday(
        date: DateTime(year, 12, 25),
        nameVi: 'Giáng sinh',
        nameEn: 'Christmas',
        kind: HolidayKind.observance,
      ),
    ]);

    // Lunar holidays (converted to solar).
    final tet1 = VnLunarConverter.lunarToSolar(
      lunarDay: 1,
      lunarMonth: 1,
      lunarYear: year,
      isLeapMonth: false,
      timeZone: timeZone,
    );
    holidays.addAll([
      Holiday(
        date: dateOnly(tet1),
        nameVi: 'Tết Nguyên đán (Mùng 1)',
        nameEn: 'Lunar New Year (Day 1)',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: dateOnly(tet1.add(const Duration(days: 1))),
        nameVi: 'Tết Nguyên đán (Mùng 2)',
        nameEn: 'Lunar New Year (Day 2)',
        kind: HolidayKind.publicHoliday,
      ),
      Holiday(
        date: dateOnly(tet1.add(const Duration(days: 2))),
        nameVi: 'Tết Nguyên đán (Mùng 3)',
        nameEn: 'Lunar New Year (Day 3)',
        kind: HolidayKind.publicHoliday,
      ),
    ]);

    final hungKings = VnLunarConverter.lunarToSolar(
      lunarDay: 10,
      lunarMonth: 3,
      lunarYear: year,
      isLeapMonth: false,
      timeZone: timeZone,
    );
    holidays.add(
      Holiday(
        date: dateOnly(hungKings),
        nameVi: 'Giỗ Tổ Hùng Vương (10/3 ÂL)',
        nameEn: 'Hung Kings\' Temple Festival',
        kind: HolidayKind.publicHoliday,
      ),
    );

    final midAutumn = VnLunarConverter.lunarToSolar(
      lunarDay: 15,
      lunarMonth: 8,
      lunarYear: year,
      isLeapMonth: false,
      timeZone: timeZone,
    );
    holidays.add(
      Holiday(
        date: dateOnly(midAutumn),
        nameVi: 'Tết Trung thu (15/8 ÂL)',
        nameEn: 'Mid-Autumn Festival',
        kind: HolidayKind.observance,
      ),
    );

    // Normalize to date-only.
    return holidays
        .map(
          (h) => Holiday(
            date: dateOnly(h.date),
            nameVi: h.nameVi,
            nameEn: h.nameEn,
            kind: h.kind,
          ),
        )
        .toList();
  }
}

