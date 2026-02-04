import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_only.dart';

class CalendarState {
  const CalendarState({
    required this.focusedMonth,
    required this.selectedDate,
  });

  /// First day of the month being displayed (date-only).
  final DateTime focusedMonth;

  /// Selected date (date-only).
  final DateTime selectedDate;

  CalendarState copyWith({
    DateTime? focusedMonth,
    DateTime? selectedDate,
  }) {
    return CalendarState(
      focusedMonth: focusedMonth ?? this.focusedMonth,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }
}

class CalendarController extends Notifier<CalendarState> {
  @override
  CalendarState build() {
    final now = DateTime.now();
    final focusedMonth = DateTime(now.year, now.month);
    final selectedDate = dateOnly(now);
    return CalendarState(focusedMonth: focusedMonth, selectedDate: selectedDate);
  }

  void goToPreviousMonth() {
    _setFocusedMonth(DateTime(state.focusedMonth.year, state.focusedMonth.month - 1));
  }

  void goToNextMonth() {
    _setFocusedMonth(DateTime(state.focusedMonth.year, state.focusedMonth.month + 1));
  }

  void jumpToToday() {
    final now = DateTime.now();
    state = state.copyWith(
      focusedMonth: DateTime(now.year, now.month),
      selectedDate: dateOnly(now),
    );
  }

  void selectDate(DateTime date) {
    final d = dateOnly(date);
    state = state.copyWith(selectedDate: d);

    // If user taps a day from another month (leading/trailing cells), jump there.
    if (d.year != state.focusedMonth.year || d.month != state.focusedMonth.month) {
      _setFocusedMonth(DateTime(d.year, d.month));
    }
  }

  void _setFocusedMonth(DateTime focusedMonth) {
    final month = DateTime(focusedMonth.year, focusedMonth.month);
    state = state.copyWith(focusedMonth: month);
  }
}
