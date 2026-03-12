import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/daily_summary.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/models/wear_session.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../data/repositories/timer_repository.dart';
import '../../../services/notification_service.dart';

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final timerRepo = ref.watch(timerRepositoryProvider);
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return DashboardNotifier(timerRepo, localStorage);
});

/// Dashboard state containing all UI-relevant data
class DashboardState {
  final UserSettings? settings;
  final DailySummary? todaySummary;
  final WearSession? activeSession;
  final Duration currentSessionDuration;
  final bool isLoading;
  final DateTime lastUpdated;
  final String? error;

  DashboardState({
    this.settings,
    this.todaySummary,
    this.activeSession,
    this.currentSessionDuration = Duration.zero,
    this.isLoading = true,
    DateTime? lastUpdated,
    this.error,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  DashboardState copyWith({
    UserSettings? settings,
    DailySummary? todaySummary,
    WearSession? activeSession,
    Duration? currentSessionDuration,
    bool? isLoading,
    DateTime? lastUpdated,
    String? error,
  }) {
    return DashboardState(
      settings: settings ?? this.settings,
      todaySummary: todaySummary ?? this.todaySummary,
      activeSession: activeSession ?? this.activeSession,
      currentSessionDuration: currentSessionDuration ?? this.currentSessionDuration,
      isLoading: isLoading ?? this.isLoading,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      error: error,
    );
  }

  /// Total wear time today including active session
  Duration get totalWearTime {
    final summaryMinutes = todaySummary?.totalWearMinutes ?? 0;
    
    // If active session is already counted in summary, don't double count
    if (activeSession != null && 
        todaySummary?.sessionIds.contains(activeSession!.id) == true) {
      return Duration(minutes: summaryMinutes);
    }
    
    // Add current running session duration
    return Duration(minutes: summaryMinutes) + currentSessionDuration;
  }

  /// Compliance percentage (0.0 to 1.0)
  double get compliancePercentage {
    if (settings == null) return 0.0;
    final totalMinutes = totalWearTime.inMinutes;
    final targetMinutes = settings!.dailyTargetMinutes;
    if (targetMinutes == 0) return 0.0;
    return (totalMinutes / targetMinutes).clamp(0.0, 1.0);
  }

  /// Whether daily goal is achieved
  bool get isGoalAchieved {
    if (settings == null) return false;
    return totalWearTime.inMinutes >= settings!.dailyTargetMinutes;
  }

  /// Whether there's an active wear session
  bool get hasActiveSession => activeSession != null;

  /// Days until next aligner change
  int get daysUntilNextChange => settings?.daysUntilNextAlignerChange ?? 0;

  /// Whether aligner change is due
  bool get isAlignerChangeDue => settings?.isAlignerChangeDue ?? false;
}

/// Dashboard state notifier handling timer and settings logic
class DashboardNotifier extends StateNotifier<DashboardState> {
  final TimerRepository _timerRepo;
  final LocalStorageRepository _localStorage;
  final NotificationService _notificationService = NotificationService();
  Timer? _timer;

  DashboardNotifier(this._timerRepo, this._localStorage) : super(DashboardState()) {
    _init();
  }

  Future<void> _init() async {
    await loadData();
    _startTimer();
  }

  /// Start periodic timer to update UI
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.hasActiveSession) {
        _updateCurrentSessionDuration();
      }
    });
  }

  /// Update the displayed duration of active session
  void _updateCurrentSessionDuration() {
    if (state.activeSession != null) {
      final duration = DateTime.now().difference(state.activeSession!.startTime);
      state = state.copyWith(currentSessionDuration: duration, lastUpdated: DateTime.now());
    }
  }

  /// Load all dashboard data
  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // Handle any day changes (midnight crossing)
      await _timerRepo.handleDayChange();
      
      // Reload data after potential day change handling
      final settings = await _localStorage.getSettings();
      final summary = await _timerRepo.getTodaySummary();
      final activeSession = await _timerRepo.getActiveSession();

      state = state.copyWith(
        settings: settings,
        todaySummary: summary,
        activeSession: activeSession,
        currentSessionDuration: activeSession != null
            ? DateTime.now().difference(activeSession.startTime)
            : Duration.zero,
        isLoading: false,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error loading data: $e');
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Veriler yüklenirken hata oluştu',
      );
    }
  }

  /// Start a new wear session
  Future<void> startSession() async {
    try {
      // Prevent starting if already active
      if (state.hasActiveSession) {
        if (kDebugMode) {
          print('DashboardNotifier: Cannot start - already active');
        }
        return;
      }

      final session = await _timerRepo.startSession();
      final summary = await _timerRepo.getTodaySummary();

      state = state.copyWith(
        activeSession: session,
        todaySummary: summary,
        currentSessionDuration: Duration.zero,
        error: null,
      );

      // Cancel any "remind to wear" notifications since user just started
      await _notificationService.cancelNotification(NotificationIds.remindToWear);
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error starting session: $e');
      }
      state = state.copyWith(error: 'Oturum başlatılamadı');
    }
  }

  /// Stop the current wear session
  Future<void> stopSession() async {
    try {
      // Prevent stopping if not active
      if (!state.hasActiveSession) {
        if (kDebugMode) {
          print('DashboardNotifier: Cannot stop - no active session');
        }
        return;
      }

      final stoppedSession = await _timerRepo.stopSession();
      final summary = await _timerRepo.getTodaySummary();

      state = state.copyWith(
        activeSession: null,
        currentSessionDuration: Duration.zero,
        todaySummary: summary,
        error: null,
      );

      // Schedule reminder to put aligners back in
      if (stoppedSession != null) {
        await _scheduleReminders();
      }
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error stopping session: $e');
      }
      state = state.copyWith(error: 'Oturum durdurulamadı');
    }
  }

  /// Schedule notification reminders
  Future<void> _scheduleReminders() async {
    final settings = state.settings;
    if (settings == null || !settings.notificationsEnabled) return;

    try {
      // Schedule a reminder to reinsert aligners after 2 hours
      final remindTime = DateTime.now().add(const Duration(hours: 2));
      await _notificationService.scheduleDailyReminder(
        id: NotificationIds.remindToWear,
        title: 'Aligner Timer',
        body: 'Plaklarınızı takmayı unutmayın!',
        hour: remindTime.hour,
        minute: remindTime.minute,
      );
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error scheduling reminders: $e');
      }
    }
  }

  /// Move to next aligner (manual change)
  Future<void> changeAligner() async {
    if (state.settings == null) return;

    try {
      final newSettings = state.settings!.moveToNextAligner();
      await _localStorage.saveSettings(newSettings);

      // Schedule aligner change reminder for next cycle
      await _scheduleAlignerChangeReminder(newSettings);

      await loadData();
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error changing aligner: $e');
      }
      state = state.copyWith(error: 'Plak değiştirilemedi');
    }
  }

  /// Schedule reminder for next aligner change
  Future<void> _scheduleAlignerChangeReminder(UserSettings settings) async {
    if (!settings.notificationsEnabled) return;

    try {
      await _notificationService.scheduleDailyReminder(
        id: NotificationIds.alignerChange,
        title: 'Plak Değişim Zamanı',
        body: 'Yeni plağa geçme zamanınız geldi!',
        hour: 9, // Morning reminder
        minute: 0,
      );
    } catch (e) {
      if (kDebugMode) {
        print('DashboardNotifier: Error scheduling aligner change: $e');
      }
    }
  }

  /// Toggle timer state (start if stopped, stop if started)
  Future<void> toggleTimer() async {
    if (state.hasActiveSession) {
      await stopSession();
    } else {
      await startSession();
    }
  }

  /// Refresh dashboard data
  Future<void> refresh() async {
    await loadData();
  }

  /// Clear any error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Notification ID constants
class NotificationIds {
  static const int morningReminder = 1;
  static const int eveningReminder = 2;
  static const int remindToWear = 3;
  static const int alignerChange = 4;
}
