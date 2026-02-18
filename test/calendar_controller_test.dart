import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calendar_vn/src/di/providers.dart';
import 'package:calendar_vn/src/features/calendar/presentation/controllers/calendar_controller.dart';

void main() {
  test('CalendarController changes month direction', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(calendarControllerProvider.notifier);
    final initial = container.read(calendarControllerProvider);

    controller.goToNextMonth();
    final afterNext = container.read(calendarControllerProvider);
    expect(afterNext.direction, MonthNavDirection.forward);
    expect(afterNext.focusedMonth, isNot(initial.focusedMonth));

    controller.goToPreviousMonth();
    final afterPrev = container.read(calendarControllerProvider);
    expect(afterPrev.direction, MonthNavDirection.backward);
    expect(afterPrev.focusedMonth, initial.focusedMonth);
  });

  test('setMonth selects first day of month', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(calendarControllerProvider.notifier);
    controller.setMonth(2026, 5);

    final state = container.read(calendarControllerProvider);
    expect(state.focusedMonth.year, 2026);
    expect(state.focusedMonth.month, 5);
    expect(state.selectedDate.year, 2026);
    expect(state.selectedDate.month, 5);
    expect(state.selectedDate.day, 1);
  });
}
