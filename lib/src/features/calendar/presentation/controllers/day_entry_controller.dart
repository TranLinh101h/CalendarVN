import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_only.dart';
import '../../../../di/providers.dart';
import '../../domain/entities/day_entry.dart';
import '../../domain/entities/day_note.dart';

class DayEntryController extends Notifier<Map<String, DayEntry>> {
  @override
  Map<String, DayEntry> build() {
    final repo = ref.read(dayEntryRepositoryProvider);
    return repo.readAll();
  }

  DayEntry? entryFor(DateTime date) => state[dateKey(dateOnly(date))];

  Future<void> toggleImportant(DateTime date) async {
    final entry = _ensureEntry(date);
    final updated = entry.copyWith(isImportant: !entry.isImportant);
    await _saveEntry(updated);

    final notifier = ref.read(notificationServiceProvider);
    if (updated.isImportant) {
      await notifier.scheduleImportantDay(
        updated.date,
        title: 'Lịch Việt',
      );
    } else {
      await notifier.cancelImportantDay(updated.date);
    }
  }

  Future<void> addNote(DateTime date, String text, {bool markImportant = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final entry = _ensureEntry(date);
    final note = DayNote(
      id: DateTime.now().millisecondsSinceEpoch,
      text: trimmed,
      createdAt: DateTime.now(),
    );
    final updated = entry.copyWith(
      isImportant: markImportant ? true : entry.isImportant,
      notes: [...entry.notes, note],
    );

    await _saveEntry(updated);

    final notifier = ref.read(notificationServiceProvider);
    await notifier.scheduleNote(
      updated.date,
      note,
      title: 'Lịch Việt',
    );

    if (markImportant && !entry.isImportant) {
      await notifier.scheduleImportantDay(updated.date, title: 'Lịch Việt');
    }
  }

  Future<void> removeNote(DateTime date, int noteId) async {
    final entry = _ensureEntry(date);
    final updatedNotes = entry.notes.where((n) => n.id != noteId).toList();
    final updated = entry.copyWith(notes: updatedNotes);

    if (!updated.isImportant && updated.notes.isEmpty) {
      await _removeEntry(updated);
    } else {
      await _saveEntry(updated);
    }

    await ref.read(notificationServiceProvider).cancelNote(noteId);
  }

  DayEntry _ensureEntry(DateTime date) {
    final d = dateOnly(date);
    final key = dateKey(d);
    return state[key] ?? DayEntry(date: d, isImportant: false, notes: const []);
  }

  Future<void> _saveEntry(DayEntry entry) async {
    final repo = ref.read(dayEntryRepositoryProvider);
    final next = {...state, entry.key: entry};
    state = next;
    await repo.writeAll(next);
  }

  Future<void> _removeEntry(DayEntry entry) async {
    final repo = ref.read(dayEntryRepositoryProvider);
    final next = {...state}..remove(entry.key);
    state = next;
    await repo.writeAll(next);
  }
}
