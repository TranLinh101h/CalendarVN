import '../../../../core/utils/date_only.dart';
import 'day_note.dart';

class DayEntry {
  const DayEntry({
    required this.date,
    required this.isImportant,
    required this.notes,
  });

  final DateTime date;
  final bool isImportant;
  final List<DayNote> notes;

  DayEntry copyWith({
    DateTime? date,
    bool? isImportant,
    List<DayNote>? notes,
  }) {
    return DayEntry(
      date: date ?? this.date,
      isImportant: isImportant ?? this.isImportant,
      notes: notes ?? this.notes,
    );
  }

  String get key => dateKey(date);

  Map<String, dynamic> toJson() => {
        'date': dateKey(date),
        'isImportant': isImportant,
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  factory DayEntry.fromJson(Map<String, dynamic> json) => DayEntry(
        date: parseDateKey(json['date'] as String),
        isImportant: json['isImportant'] as bool? ?? false,
        notes: (json['notes'] as List<dynamic>? ?? [])
            .map((n) => DayNote.fromJson(n as Map<String, dynamic>))
            .toList(),
      );
}

