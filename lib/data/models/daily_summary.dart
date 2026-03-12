import 'package:hive/hive.dart';

part 'daily_summary.g.dart';

/// Model for daily wear summary
/// 
/// Stores aggregated data for a single day including total wear time,
/// goal achievement status, and related session IDs.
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
  }) {
    // Validation
    if (dateKey.isEmpty) {
      throw ArgumentError('Date key cannot be empty');
    }
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateKey)) {
      throw ArgumentError('Date key must be in YYYY-MM-DD format: $dateKey');
    }
    if (totalWearMinutes < 0) {
      throw ArgumentError('Total wear minutes cannot be negative');
    }
    if (dailyTargetMinutes <= 0) {
      throw ArgumentError('Daily target must be positive');
    }
    if (alignerNumber < 1) {
      throw ArgumentError('Aligner number must be >= 1');
    }

    // Ensure goalAchieved is consistent with totalWearMinutes
    final shouldBeAchieved = totalWearMinutes >= dailyTargetMinutes;
    if (goalAchieved != shouldBeAchieved) {
      goalAchieved = shouldBeAchieved;
    }
  }

  /// Compliance percentage (0.0 to 1.0+)
  /// 
  /// Can exceed 1.0 if user wears aligners longer than target.
  /// Use [compliancePercentageClamped] for 0.0-1.0 range.
  double get compliancePercentage {
    if (dailyTargetMinutes == 0) return 0.0;
    return totalWearMinutes / dailyTargetMinutes;
  }

  /// Compliance percentage clamped to 0.0-1.0
  double get compliancePercentageClamped {
    return compliancePercentage.clamp(0.0, 1.0);
  }

  /// Total wear time as Duration
  Duration get totalWearDuration => Duration(minutes: totalWearMinutes);

  /// Daily target as Duration
  Duration get dailyTargetDuration => Duration(minutes: dailyTargetMinutes);

  /// Minutes remaining to reach goal (0 if already achieved)
  int get minutesRemaining {
    final remaining = dailyTargetMinutes - totalWearMinutes;
    return remaining > 0 ? remaining : 0;
  }

  /// Duration remaining to reach goal
  Duration get timeRemaining => Duration(minutes: minutesRemaining);

  /// Factory for creating an empty summary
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

  /// Create a copy with updated values
  DailySummary copyWith({
    String? dateKey,
    int? totalWearMinutes,
    bool? goalAchieved,
    List<String>? sessionIds,
    int? dailyTargetMinutes,
    int? alignerNumber,
  }) {
    return DailySummary(
      dateKey: dateKey ?? this.dateKey,
      totalWearMinutes: totalWearMinutes ?? this.totalWearMinutes,
      goalAchieved: goalAchieved ?? this.goalAchieved,
      sessionIds: sessionIds ?? this.sessionIds,
      dailyTargetMinutes: dailyTargetMinutes ?? this.dailyTargetMinutes,
      alignerNumber: alignerNumber ?? this.alignerNumber,
    );
  }

  /// Add a session's duration to this summary
  DailySummary addSessionDuration(String sessionId, int minutes) {
    final newSessionIds = List<String>.from(sessionIds);
    if (!newSessionIds.contains(sessionId)) {
      newSessionIds.add(sessionId);
    }
    
    return copyWith(
      totalWearMinutes: totalWearMinutes + minutes,
      sessionIds: newSessionIds,
    );
  }

  @override
  String toString() {
    return 'DailySummary(dateKey: $dateKey, total: ${totalWearMinutes}min, goal: $goalAchieved, aligner: #$alignerNumber)';
  }
}
