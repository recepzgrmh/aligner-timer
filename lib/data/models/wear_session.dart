import 'package:hive/hive.dart';

part 'wear_session.g.dart';

@HiveType(typeId: 1)
class WearSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime startTime;

  @HiveField(2)
  DateTime? endTime;

  @HiveField(3)
  bool isActive;

  @HiveField(4)
  String dateKey; // YYYY-MM-DD formatında

  WearSession({
    required this.id,
    required this.startTime,
    this.endTime,
    this.isActive = true,
    required this.dateKey,
  });

  Duration get duration {
    if (isActive) {
      return DateTime.now().difference(startTime);
    }
    return endTime?.difference(startTime) ?? Duration.zero;
  }

  int get durationMinutes => duration.inMinutes;

  factory WearSession.start({
    required String id,
    required DateTime startTime,
    required String dateKey,
  }) {
    return WearSession(
      id: id,
      startTime: startTime,
      isActive: true,
      dateKey: dateKey,
    );
  }

  WearSession stop() {
    return WearSession(
      id: id,
      startTime: startTime,
      endTime: DateTime.now(),
      isActive: false,
      dateKey: dateKey,
    );
  }
}
