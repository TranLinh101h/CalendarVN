import 'dart:math' as math;

import '../entities/lunar_date.dart';

/// Vietnamese lunar calendar converter based on the algorithm by Ho Ngoc Duc.
///
/// This implementation works well for modern dates (Gregorian calendar) and is
/// widely used in Vietnamese lunar calendar apps.
class VnLunarConverter {
  static const double _pi = math.pi;

  static LunarDate solarToLunar(DateTime date, {required double timeZone}) {
    final dd = date.day;
    final mm = date.month;
    final yy = date.year;

    final dayNumber = _jdFromDate(dd, mm, yy);
    final k = _int((dayNumber - 2415021.076998695) / 29.530588853);
    var monthStart = _getNewMoonDay(k + 1, timeZone);
    if (monthStart > dayNumber) {
      monthStart = _getNewMoonDay(k, timeZone);
    }

    var a11 = _getLunarMonth11(yy, timeZone);
    var b11 = a11;
    int lunarYear;
    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = _getLunarMonth11(yy - 1, timeZone);
    } else {
      lunarYear = yy + 1;
      b11 = _getLunarMonth11(yy + 1, timeZone);
    }

    final lunarDay = dayNumber - monthStart + 1;
    final diff = _int((monthStart - a11) / 29);

    var lunarLeap = false;
    var lunarMonth = diff + 11;

    if (b11 - a11 > 365) {
      final leapMonthDiff = _getLeapMonthOffset(a11, timeZone);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) {
          lunarLeap = true;
        }
      }
    }

    if (lunarMonth > 12) lunarMonth -= 12;
    if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;

    return LunarDate(
      day: lunarDay,
      month: lunarMonth,
      year: lunarYear,
      isLeapMonth: lunarLeap,
    );
  }

  static DateTime lunarToSolar({
    required int lunarDay,
    required int lunarMonth,
    required int lunarYear,
    required bool isLeapMonth,
    required double timeZone,
  }) {
    final (a11, b11) = _getA11B11(lunarMonth, lunarYear, timeZone);
    final k = _int((a11 - 2415021.076998695) / 29.530588853 + 0.5);
    var off = lunarMonth - 11;
    if (off < 0) off += 12;

    if (b11 - a11 > 365) {
      final leapOff = _getLeapMonthOffset(a11, timeZone);
      var leapMonth = leapOff - 2;
      if (leapMonth < 0) leapMonth += 12;

      if (isLeapMonth && lunarMonth != leapMonth) {
        // Invalid leap month.
        return DateTime(0);
      }

      if (isLeapMonth || off >= leapOff) off += 1;
    }

    final monthStart = _getNewMoonDay(k + off, timeZone);
    return _jdToDate(monthStart + lunarDay - 1);
  }

  static (int a11, int b11) _getA11B11(int lunarMonth, int lunarYear, double timeZone) {
    if (lunarMonth < 11) {
      final a11 = _getLunarMonth11(lunarYear - 1, timeZone);
      final b11 = _getLunarMonth11(lunarYear, timeZone);
      return (a11, b11);
    }
    final a11 = _getLunarMonth11(lunarYear, timeZone);
    final b11 = _getLunarMonth11(lunarYear + 1, timeZone);
    return (a11, b11);
  }

  static int _jdFromDate(int dd, int mm, int yy) {
    final a = (14 - mm) ~/ 12;
    final y = yy + 4800 - a;
    final m = mm + 12 * a - 3;

    var jd = dd +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    if (jd < 2299161) {
      jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
    }
    return jd;
  }

  static DateTime _jdToDate(int jd) {
    int a, b, c;
    if (jd > 2299160) {
      a = jd + 32044;
      b = (4 * a + 3) ~/ 146097;
      c = a - (b * 146097) ~/ 4;
    } else {
      b = 0;
      c = jd + 32082;
    }
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = b * 100 + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  static int _getNewMoonDay(int k, double timeZone) {
    final t = k / 1236.85;
    final t2 = t * t;
    final t3 = t2 * t;
    final dr = _pi / 180.0;

    var jd1 = 2415020.75933 +
        29.53058868 * k +
        0.0001178 * t2 -
        0.000000155 * t3;
    jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);

    final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    final mpr =
        306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    final f =
        21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;

    var c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) +
        0.0021 * math.sin(2 * dr * m);
    c1 -= 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
    c1 -= 0.0004 * math.sin(dr * 3 * mpr);
    c1 += 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
    c1 -= 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
    c1 -= 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
    c1 += 0.0010 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));

    final deltaT = (t < -11)
        ? 0.001 +
            0.000839 * t +
            0.0002261 * t2 -
            0.00000845 * t3 -
            0.000000081 * t * t3
        : -0.000278 + 0.000265 * t + 0.000262 * t2;

    final jdNew = jd1 + c1 - deltaT;
    return _int(jdNew + 0.5 + timeZone / 24.0);
  }

  static int _getSunLongitude(int jdn, double timeZone) {
    final t = (jdn - 2451545.5 - timeZone / 24.0) / 36525.0;
    final t2 = t * t;
    final dr = _pi / 180.0;

    final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;

    var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
    dl += (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
        0.000290 * math.sin(dr * 3 * m);

    var l = l0 + dl;
    l = l * dr;
    l = l - _pi * 2 * _int(l / (_pi * 2));
    return _int(l / _pi * 6);
  }

  static int _getLunarMonth11(int yy, double timeZone) {
    final off = _jdFromDate(31, 12, yy) - 2415021;
    final k = _int(off / 29.530588853);
    var nm = _getNewMoonDay(k, timeZone);
    final sunLong = _getSunLongitude(nm, timeZone);
    if (sunLong >= 9) {
      nm = _getNewMoonDay(k - 1, timeZone);
    }
    return nm;
  }

  static int _getLeapMonthOffset(int a11, double timeZone) {
    final k = _int((a11 - 2415021.076998695) / 29.530588853 + 0.5);
    var last = 0;
    var i = 1;
    var arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    do {
      last = arc;
      i++;
      arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    } while (arc != last && i < 14);
    return i - 1;
  }

  static int _int(double d) => d.floor();
}

