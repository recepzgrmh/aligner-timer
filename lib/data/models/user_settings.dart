import 'package:hive/hive.dart';

part 'user_settings.g.dart';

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
    this.dailyTargetMinutes = 1320, // 22 saat
    this.daysPerAligner = 14,
    this.currentAlignerNumber = 1,
    required this.treatmentStartDate,
    this.morningReminderHour = 8,
    this.morningReminderMinute = 0,
    this.eveningReminderHour = 21,
    this.eveningReminderMinute = 0,
    this.notificationsEnabled = true,
    this.onboardingCompleted = false,
  });

  Duration get dailyTargetDuration => Duration(minutes: dailyTargetMinutes);

  DateTime get nextAlignerChangeDate {
    final daysInCurrent = DateTime.now().difference(treatmentStartDate).inDays % daysPerAligner;
    final daysUntilChange = daysPerAligner - daysInCurrent;
    return DateTime.now().add(Duration(days: daysUntilChange));
  }

  int get daysUntilNextAlignerChange {
    final daysInCurrent = DateTime.now().difference(treatmentStartDate).inDays % daysPerAligner;
    return daysPerAligner - daysInCurrent;
  }

  factory UserSettings.defaultSettings() {
    return UserSettings(
      treatmentStartDate: DateTime.now(),
    );
  }
}
