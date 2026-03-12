import 'package:hive/hive.dart';

part 'daily_summary.g.dart';

@HiveType(typeId: 2)
class DailySummary extends HiveObject {
  @HiveField(0)
  String dateKey; // YYYY-MM-DD formatında

  @HiveField(1)
  int totalWearMinutes;

  @HiveField(2)
  bool goalAchieved;

  @HiveField(3)
  List<String> sessionIds;

  @HiveField(4)
  int dailyTargetMinutes;

  @HiveField(5)
  int alignerNumber;

  DailySummary({
    required this.dateKey,
    this.totalWearMinutes = 0,
    this.goalAchieved = false,
    required this.sessionIds,
    required this.dailyTargetMinutes,
    required this.alignerNumber,
  });

  double get compliancePercentage {
    if (dailyTargetMinutes == 0) return 0.0;
    return (totalWearMinutes / dailyTargetMinutes).clamp(0.0, 1.0);
  }

  factory DailySummary.empty({
    required String dateKey,
    required int dailyTargetMinutes,
    required int alignerNumber,
  }) {
    return DailySummary(
      dateKey: dateKey,
      totalWearMinutes: 0,
      goalAchieved: false,
      sessionIds: [],
      dailyTargetMinutes: dailyTargetMinutes,
      alignerNumber: alignerNumber,
    );
  }
}
