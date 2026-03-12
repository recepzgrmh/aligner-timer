import 'package:hive/hive.dart';

part 'daily_note.g.dart';

/// Model for daily notes and pain tracking
/// 
/// Allows users to record notes and pain levels for each day.
@HiveType(typeId: 3)
class DailyNote extends HiveObject {
  @HiveField(0)
  String dateKey;

  @HiveField(1)
  String? note;

  /// Pain level 1-5 (null if not recorded)
  /// 1 = Very mild, 5 = Extreme
  @HiveField(2)
  int? painLevel;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime? updatedAt;

  DailyNote({
    required this.dateKey,
    this.note,
    this.painLevel,
    required this.createdAt,
    this.updatedAt,
  }) {
    // Validation
    if (dateKey.isEmpty) {
      throw ArgumentError('Date key cannot be empty');
    }
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateKey)) {
      throw ArgumentError('Date key must be in YYYY-MM-DD format: $dateKey');
    }
    if (painLevel != null && (painLevel! < 1 || painLevel! > 5)) {
      throw ArgumentError('Pain level must be between 1 and 5');
    }
  }

  /// Whether a pain level is recorded
  bool get hasPainLevel => painLevel != null && painLevel! > 0;

  /// Whether a note is recorded (non-empty)
  bool get hasNote => note != null && note!.trim().isNotEmpty;

  /// Get the note text (empty string if null)
  String get noteText => note?.trim() ?? '';

  /// Pain level description
  String get painLevelDescription {
    if (!hasPainLevel) return 'Belirtilmemiş';
    const descriptions = {
      1: 'Çok Hafif',
      2: 'Hafif',
      3: 'Orta',
      4: 'Şiddetli',
      5: 'Çok Şiddetli',
    };
    return descriptions[painLevel] ?? 'Bilinmiyor';
  }

  /// Factory for creating an empty note
  factory DailyNote.empty(String dateKey) {
    return DailyNote(
      dateKey: dateKey,
      createdAt: DateTime.now(),
    );
  }

  /// Create a copy with updated values
  DailyNote copyWith({
    String? dateKey,
    String? note,
    int? painLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyNote(
      dateKey: dateKey ?? this.dateKey,
      note: note ?? this.note,
      painLevel: painLevel ?? this.painLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Update the note text
  DailyNote updateNote(String? newNote) {
    return copyWith(
      note: newNote,
      updatedAt: DateTime.now(),
    );
  }

  /// Update the pain level
  DailyNote updatePainLevel(int? newPainLevel) {
    if (newPainLevel != null && (newPainLevel < 1 || newPainLevel > 5)) {
      throw ArgumentError('Pain level must be between 1 and 5');
    }
    return copyWith(
      painLevel: newPainLevel,
      updatedAt: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'DailyNote(dateKey: $dateKey, hasNote: $hasNote, painLevel: $painLevel)';
  }
}
