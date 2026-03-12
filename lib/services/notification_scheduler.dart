import 'package:flutter/foundation.dart';

import '../data/models/user_settings.dart';
import 'notification_service.dart';

/// Service for scheduling notifications based on user settings and app state
/// 
/// Handles:
/// - Daily wear reminders (morning/evening)
/// - Tray reinsert reminders (when aligners are removed)
/// - Aligner change reminders
/// - Compliance check reminders
class NotificationScheduler {
  final NotificationService _notificationService;

  NotificationScheduler(this._notificationService);

  /// Schedule all notifications based on user settings
  /// 
  /// Call this when:
  /// - User completes onboarding
  /// - User changes notification settings
  /// - User changes reminder times
  Future<void> scheduleAllReminders(UserSettings settings) async {
    if (!settings.notificationsEnabled) {
      await cancelAllReminders();
      return;
    }

    await Future.wait([
      _scheduleMorningReminder(settings),
      _scheduleEveningReminder(settings),
      _scheduleAlignerChangeReminder(settings),
    ]);

    if (kDebugMode) {
      print('NotificationScheduler: All reminders scheduled');
    }
  }

  /// Schedule morning reminder
  Future<void> _scheduleMorningReminder(UserSettings settings) async {
    await _notificationService.scheduleDailyReminder(
      id: NotificationIds.morningReminder,
      title: 'Günaydın! ☀️',
      body: 'Plaklarınızı takmayı unutmayın. Hedefinize ulaşmak için harika bir gün!',
      hour: settings.morningReminderHour,
      minute: settings.morningReminderMinute,
    );
  }

  /// Schedule evening compliance check reminder
  Future<void> _scheduleEveningReminder(UserSettings settings) async {
    await _notificationService.scheduleDailyReminder(
      id: NotificationIds.eveningReminder,
      title: 'Akşam Kontrolü 🌙',
      body: 'Bugünkü hedefinizi tamamladınız mı? Kontrol edin!',
      hour: settings.eveningReminderHour,
      minute: settings.eveningReminderMinute,
    );
  }

  /// Schedule aligner change reminder
  /// 
  /// Schedules for the morning of the change day
  Future<void> _scheduleAlignerChangeReminder(UserSettings settings) async {
    await _notificationService.scheduleDailyReminder(
      id: NotificationIds.alignerChange,
      title: 'Plak Değişim Zamanı! 🦷',
      body: 'Yeni plağa geçme zamanınız geldi. Plak #${settings.currentAlignerNumber + 1} hazır!',
      hour: 9, // 9 AM on change day
      minute: 0,
    );
  }

  /// Schedule a reminder to reinsert aligners after removal
  /// 
  /// Call this when user stops a wear session
  Future<void> scheduleTrayReinsertReminder({
    required int remindAfterMinutes,
    required int currentWearMinutes,
    required int dailyTargetMinutes,
  }) async {
    // Calculate how much time is needed to reach goal
    final remainingMinutes = dailyTargetMinutes - currentWearMinutes;
    
    // Don't schedule if goal is already reached
    if (remainingMinutes <= 0) {
      await cancelTrayReinsertReminder();
      return;
    }

    final now = DateTime.now();
    final remindTime = now.add(Duration(minutes: remindAfterMinutes));

    await _notificationService.scheduleDailyReminder(
      id: NotificationIds.trayReinsert,
      title: 'Plaklarınızı Takın ⏰',
      body: 'Hedefinize ulaşmak için ${remainingMinutes ~/ 60} saat ${remainingMinutes % 60} dakika daha takmanız gerekiyor.',
      hour: remindTime.hour,
      minute: remindTime.minute,
    );

    if (kDebugMode) {
      print('NotificationScheduler: Tray reinsert reminder scheduled for $remindAfterMinutes minutes');
    }
  }

  /// Cancel tray reinsert reminder
  Future<void> cancelTrayReinsertReminder() async {
    await _notificationService.cancelNotification(NotificationIds.trayReinsert);
  }

  /// Show immediate notification for aligner change
  Future<void> showAlignerChangeNotification(int newAlignerNumber) async {
    await _notificationService.showNotification(
      id: NotificationIds.alignerChangeImmediate,
      title: 'Yeni Plak Zamanı! 🎉',
      body: 'Plak #$newAlignerNumber\'e geçiş yaptınız. Başarılar!',
    );
  }

  /// Show immediate notification for goal achieved
  Future<void> showGoalAchievedNotification() async {
    await _notificationService.showNotification(
      id: NotificationIds.goalAchieved,
      title: 'Tebrikler! 🎉',
      body: 'Bugünkü hedefinizi tamamladınız. Harika iş!',
    );
  }

  /// Cancel all scheduled reminders
  Future<void> cancelAllReminders() async {
    await _notificationService.cancelAll();
  }

  /// Cancel specific reminder types
  Future<void> cancelDailyReminders() async {
    await _notificationService.cancelNotification(NotificationIds.morningReminder);
    await _notificationService.cancelNotification(NotificationIds.eveningReminder);
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    return await _notificationService.requestPermissions();
  }
}

/// Notification ID constants for scheduled notifications
class NotificationIds {
  static const int morningReminder = 1;
  static const int eveningReminder = 2;
  static const int alignerChange = 3;
  static const int trayReinsert = 4;
  static const int alignerChangeImmediate = 5;
  static const int goalAchieved = 6;
}
