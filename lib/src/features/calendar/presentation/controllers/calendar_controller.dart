import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_only.dart';

class CalendarState {
  const CalendarState({
    required this.focusedMonth,
    required this.selectedDate,
    required this.direction,
  });

  /// First day of the month being displayed (date-only).
  final DateTime focusedMonth;

  /// Selected date (date-only).
  final DateTime selectedDate;

  final MonthNavDirection direction;

  CalendarState copyWith({
    DateTime? focusedMonth,
    DateTime? selectedDate,
    MonthNavDirection? direction,
  }) {
    return CalendarState(
      focusedMonth: focusedMonth ?? this.focusedMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      direction: direction ?? this.direction,
    );
  }
}

enum MonthNavDirection { forward, backward, none }

class CalendarController extends Notifier<CalendarState> {
  @override
  CalendarState build() {
    final now = DateTime.now();
    final focusedMonth = DateTime(now.year, now.month);
    final selectedDate = dateOnly(now);
    return CalendarState(
      focusedMonth: focusedMonth,
      selectedDate: selectedDate,
      direction: MonthNavDirection.none,
    );
  }

  void goToPreviousMonth() {
    _setFocusedMonth(
      DateTime(state.focusedMonth.year, state.focusedMonth.month - 1),
      direction: MonthNavDirection.backward,
    );
  }

  void goToNextMonth() {
    _setFocusedMonth(
      DateTime(state.focusedMonth.year, state.focusedMonth.month + 1),
      direction: MonthNavDirection.forward,
    );
  }

  void jumpToToday() {
    final now = DateTime.now();
    state = state.copyWith(
      focusedMonth: DateTime(now.year, now.month),
      selectedDate: dateOnly(now),
      direction: MonthNavDirection.none,
    );
  }

  void selectDate(DateTime date) {
    final d = dateOnly(date);
    state = state.copyWith(selectedDate: d);

    // If user taps a day from another month (leading/trailing cells), jump there.
    if (d.year != state.focusedMonth.year || d.month != state.focusedMonth.month) {
      final direction = _compareMonth(DateTime(d.year, d.month), state.focusedMonth);
      _setFocusedMonth(DateTime(d.year, d.month), direction: direction);
    }
  }

  void setMonth(int year, int month) {
    final target = DateTime(year, month);
    final direction = _compareMonth(target, state.focusedMonth);
    state = state.copyWith(
      focusedMonth: target,
      selectedDate: DateTime(year, month, 1),
      direction: direction,
    );
  }

  void _setFocusedMonth(DateTime focusedMonth, {required MonthNavDirection direction}) {
    final month = DateTime(focusedMonth.year, focusedMonth.month);
    state = state.copyWith(focusedMonth: month, direction: direction);
  }

  MonthNavDirection _compareMonth(DateTime target, DateTime current) {
    final a = target.year * 12 + target.month;
    final b = current.year * 12 + current.month;
    if (a == b) return MonthNavDirection.none;
    return a > b ? MonthNavDirection.forward : MonthNavDirection.backward;
  }
}
