import '../entities/day_entry.dart';

abstract class DayEntryRepository {
  Map<String, DayEntry> readAll();
  Future<void> writeAll(Map<String, DayEntry> entries);
}

