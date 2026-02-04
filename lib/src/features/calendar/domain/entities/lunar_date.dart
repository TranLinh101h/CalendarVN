class LunarDate {
  const LunarDate({
    required this.day,
    required this.month,
    required this.year,
    required this.isLeapMonth,
  });

  final int day;
  final int month;
  final int year;
  final bool isLeapMonth;

  @override
  String toString() {
    final leap = isLeapMonth ? ' (leap)' : '';
    return '$day/$month/$year$leap';
  }
}

