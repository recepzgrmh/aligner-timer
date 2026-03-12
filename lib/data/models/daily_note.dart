import 'package:hive/hive.dart';

part 'daily_note.g.dart';

@HiveType(typeId: 3)
class DailyNote extends HiveObject {
  @HiveField(0)
  String dateKey;

  @HiveField(1)
  String? note;

  @HiveField(2)
  int? painLevel; // 1-5 arası, null olabilir

  @HiveField(3)
  DateTime createdAt;

  DailyNote({
    required this.dateKey,
    this.note,
    this.painLevel,
    required this.createdAt,
  });

  bool get hasPainLevel => painLevel != null && painLevel! > 0;

  bool get hasNote => note != null && note!.trim().isNotEmpty;

  factory DailyNote.empty(String dateKey) {
    return DailyNote(
      dateKey: dateKey,
      createdAt: DateTime.now(),
    );
  }
}
