import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/day_entry.dart';
import '../../domain/repositories/day_entry_repository.dart';

class DayEntryRepositoryImpl implements DayEntryRepository {
  DayEntryRepositoryImpl({required SharedPreferences prefs}) : _prefs = prefs;

  final SharedPreferences _prefs;

  static const _kEntries = 'calendar.dayEntries';

  @override
  Map<String, DayEntry> readAll() {
    final raw = _prefs.getString(_kEntries);
    if (raw == null || raw.isEmpty) return {};

    final decoded = json.decode(raw);
    if (decoded is! Map<String, dynamic>) return {};

    return decoded.map(
      (key, value) => MapEntry(
        key,
        DayEntry.fromJson(value as Map<String, dynamic>),
      ),
    );
  }

  @override
  Future<void> writeAll(Map<String, DayEntry> entries) async {
    final jsonMap = entries.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(_kEntries, json.encode(jsonMap));
  }
}

