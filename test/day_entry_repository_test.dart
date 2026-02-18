import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calendar_vn/src/features/calendar/data/repositories/day_entry_repository_impl.dart';
import 'package:calendar_vn/src/features/calendar/domain/entities/day_entry.dart';
import 'package:calendar_vn/src/features/calendar/domain/entities/day_note.dart';

void main() {
  test('DayEntryRepository persists and restores entries', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = DayEntryRepositoryImpl(prefs: prefs);

    final entry = DayEntry(
      date: DateTime(2026, 2, 5),
      isImportant: true,
      notes: [
        DayNote(id: 1, text: 'Note 1', createdAt: DateTime(2026, 2, 5, 9)),
        DayNote(id: 2, text: 'Note 2', createdAt: DateTime(2026, 2, 5, 10)),
      ],
    );

    await repo.writeAll({entry.key: entry});

    final restored = repo.readAll();
    expect(restored.length, 1);
    expect(restored[entry.key]?.isImportant, isTrue);
    expect(restored[entry.key]?.notes.length, 2);
    expect(restored[entry.key]?.notes.first.text, 'Note 1');
  });
}

