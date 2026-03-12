import 'package:hive/hive.dart';

import 'aligner_plan.dart';

part 'user_settings.g.dart';

/// User settings model containing all user preferences and treatment plan
/// 
/// This model combines user preferences (daily target, notifications)
/// with the aligner treatment plan.
@HiveType(typeId: 0)
class UserSettings extends HiveObject {
  @HiveField(0)
  int dailyTargetMinutes;

  @HiveField(1)
  int daysPerAligner;

  @HiveField(2)
  int currentAlignerNumber;

  @HiveField(3)
  DateTime treatmentStartDate;

  @HiveField(4)
  int morningReminderHour;

  @HiveField(5)
  int morningReminderMinute;

  @HiveField(6)
  int eveningReminderHour;

  @HiveField(7)
  int eveningReminderMinute;

  @HiveField(8)
  bool notificationsEnabled;

  @HiveField(9)
  bool onboardingCompleted;

  UserSettings({
    this.dailyTargetMinutes = 1320, // 22 hours default
    this.daysPerAligner = 14,
    this.currentAlignerNumber = 1,
    required this.treatmentStartDate,
    this.morningReminderHour = 8,
    this.morningReminderMinute = 0,
    this.eveningReminderHour = 21,
    this.eveningReminderMinute = 0,
    this.notificationsEnabled = true,
    this.onboardingCompleted = false,
  }) {
    // Validate inputs
    assert(dailyTargetMinutes > 0, 'Daily target must be positive');
    assert(dailyTargetMinutes <= 1440, 'Daily target cannot exceed 24 hours');
    assert(daysPerAligner > 0, 'Days per aligner must be positive');
    assert(currentAlignerNumber > 0, 'Current aligner number must be >= 1');
    assert(morningReminderHour >= 0 && morningReminderHour < 24, 'Invalid morning hour');
    assert(morningReminderMinute >= 0 && morningReminderMinute < 60, 'Invalid morning minute');
    assert(eveningReminderHour >= 0 && eveningReminderHour < 24, 'Invalid evening hour');
    assert(eveningReminderMinute >= 0 && eveningReminderMinute < 60, 'Invalid evening minute');
  }

  /// Daily target as Duration
  Duration get dailyTargetDuration => Duration(minutes: dailyTargetMinutes);

  /// Get the aligner plan for calculations
  AlignerPlan get alignerPlan => AlignerPlan(
        currentAlignerNumber: currentAlignerNumber,
        daysPerAligner: daysPerAligner,
        treatmentStartDate: treatmentStartDate,
      );

  /// Next aligner change date (calculated from plan)
  DateTime get nextAlignerChangeDate {
    return alignerPlan.nextChangeDate(DateTime.now());
  }

  /// Days until next aligner change
  int get daysUntilNextAlignerChange {
    return alignerPlan.daysUntilNextChange(DateTime.now());
  }

  /// Current aligner progress (0.0 to 1.0)
  double get currentAlignerProgress {
    return alignerPlan.currentAlignerProgress(DateTime.now());
  }

  /// Check if aligner change is due today or overdue
  bool get isAlignerChangeDue {
    return alignerPlan.isChangeDue(DateTime.now());
  }

  /// Move to next aligner (manual change)
  UserSettings moveToNextAligner() {
    final newPlan = alignerPlan.moveToNextAligner(DateTime.now());
    return copyWith(
      currentAlignerNumber: newPlan.currentAlignerNumber,
      treatmentStartDate: newPlan.treatmentStartDate,
    );
  }

  /// Factory for default settings
  factory UserSettings.defaultSettings() {
    return UserSettings(
      treatmentStartDate: DateTime.now(),
    );
  }

  /// Create a copy with optional field updates
  UserSettings copyWith({
    int? dailyTargetMinutes,
    int? daysPerAligner,
    int? currentAlignerNumber,
    DateTime? treatmentStartDate,
    int? morningReminderHour,
    int? morningReminderMinute,
    int? eveningReminderHour,
    int? eveningReminderMinute,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
  }) {
    return UserSettings(
      dailyTargetMinutes: dailyTargetMinutes ?? this.dailyTargetMinutes,
      daysPerAligner: daysPerAligner ?? this.daysPerAligner,
      currentAlignerNumber: currentAlignerNumber ?? this.currentAlignerNumber,
      treatmentStartDate: treatmentStartDate ?? this.treatmentStartDate,
      morningReminderHour: morningReminderHour ?? this.morningReminderHour,
      morningReminderMinute: morningReminderMinute ?? this.morningReminderMinute,
      eveningReminderHour: eveningReminderHour ?? this.eveningReminderHour,
      eveningReminderMinute: eveningReminderMinute ?? this.eveningReminderMinute,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  /// Convert reminder times to formatted strings
  String get morningReminderTimeFormatted {
    return '${morningReminderHour.toString().padLeft(2, '0')}:${morningReminderMinute.toString().padLeft(2, '0')}';
  }

  String get eveningReminderTimeFormatted {
    return '${eveningReminderHour.toString().padLeft(2, '0')}:${eveningReminderMinute.toString().padLeft(2, '0')}';
  }
}
