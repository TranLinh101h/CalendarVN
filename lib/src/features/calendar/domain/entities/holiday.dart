enum HolidayKind {
  publicHoliday,
  observance,
}

class Holiday {
  const Holiday({
    required this.date,
    required this.nameVi,
    required this.nameEn,
    this.kind = HolidayKind.observance,
  });

  /// Date-only (year/month/day) in local time.
  final DateTime date;
  final String nameVi;
  final String nameEn;
  final HolidayKind kind;

  String nameForLanguageCode(String languageCode) =>
      languageCode.toLowerCase().startsWith('vi') ? nameVi : nameEn;
}

