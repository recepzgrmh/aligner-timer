import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/daily_summary.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/models/wear_session.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../data/repositories/timer_repository.dart';

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final timerRepo = ref.watch(timerRepositoryProvider);
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return DashboardNotifier(timerRepo, localStorage);
});

class DashboardState {
  final UserSettings? settings;
  final DailySummary? todaySummary;
  final WearSession? activeSession;
  final Duration currentSessionDuration;
  final bool isLoading;
  final DateTime lastUpdated;

  DashboardState({
    this.settings,
    this.todaySummary,
    this.activeSession,
    this.currentSessionDuration = Duration.zero,
    this.isLoading = true,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  DashboardState copyWith({
    UserSettings? settings,
    DailySummary? todaySummary,
    WearSession? activeSession,
    Duration? currentSessionDuration,
    bool? isLoading,
    DateTime? lastUpdated,
  }) {
    return DashboardState(
      settings: settings ?? this.settings,
      todaySummary: todaySummary ?? this.todaySummary,
      activeSession: activeSession ?? this.activeSession,
      currentSessionDuration: currentSessionDuration ?? this.currentSessionDuration,
      isLoading: isLoading ?? this.isLoading,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Duration get totalWearTime {
    final summaryMinutes = todaySummary?.totalWearMinutes ?? 0;
    return Duration(minutes: summaryMinutes) + currentSessionDuration;
  }

  double get compliancePercentage {
    if (settings == null) return 0.0;
    final totalMinutes = totalWearTime.inMinutes;
    final targetMinutes = settings!.dailyTargetMinutes;
    return (totalMinutes / targetMinutes).clamp(0.0, 1.0);
  }

  bool get isGoalAchieved {
    if (settings == null) return false;
    return totalWearTime.inMinutes >= settings!.dailyTargetMinutes;
  }

  bool get hasActiveSession => activeSession != null;
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final TimerRepository _timerRepo;
  final LocalStorageRepository _localStorage;
  Timer? _timer;

  DashboardNotifier(this._timerRepo, this._localStorage) : super(DashboardState()) {
    _init();
  }

  Future<void> _init() async {
    await loadData();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.hasActiveSession) {
        _updateCurrentSessionDuration();
      }
    });
  }

  void _updateCurrentSessionDuration() {
    if (state.activeSession != null) {
      final duration = DateTime.now().difference(state.activeSession!.startTime);
      state = state.copyWith(currentSessionDuration: duration, lastUpdated: DateTime.now());
    }
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true);
    
    final settings = await _localStorage.getSettings();
    final summary = await _timerRepo.getTodaySummary();
    final activeSession = await _timerRepo.getActiveSession();

    // Gün değişimi kontrolü
    await _timerRepo.handleDayChange();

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
  }

  Future<void> startSession() async {
    final session = await _timerRepo.startSession();
    state = state.copyWith(
      activeSession: session,
      currentSessionDuration: Duration.zero,
    );
  }

  Future<void> stopSession() async {
    await _timerRepo.stopSession();
    
    // Güncel özet
    final summary = await _timerRepo.getTodaySummary();
    
    state = state.copyWith(
      activeSession: null,
      currentSessionDuration: Duration.zero,
      todaySummary: summary,
    );
  }

  Future<void> changeAligner() async {
    if (state.settings == null) return;
    
    final currentSettings = state.settings!;
    final newSettings = UserSettings(
      dailyTargetMinutes: currentSettings.dailyTargetMinutes,
      daysPerAligner: currentSettings.daysPerAligner,
      currentAlignerNumber: currentSettings.currentAlignerNumber + 1,
      treatmentStartDate: DateTime.now(),
      morningReminderHour: currentSettings.morningReminderHour,
      morningReminderMinute: currentSettings.morningReminderMinute,
      eveningReminderHour: currentSettings.eveningReminderHour,
      eveningReminderMinute: currentSettings.eveningReminderMinute,
      notificationsEnabled: currentSettings.notificationsEnabled,
      onboardingCompleted: currentSettings.onboardingCompleted,
    );
    
    await _localStorage.saveSettings(newSettings);
    await loadData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
