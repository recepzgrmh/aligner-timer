import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user_settings.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../services/notification_service.dart';

final onboardingProvider = StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return OnboardingNotifier(localStorage);
});

class OnboardingState {
  final int currentStep;
  final UserSettings settings;
  final bool isLoading;

  OnboardingState({
    this.currentStep = 0,
    required this.settings,
    this.isLoading = false,
  });

  OnboardingState copyWith({
    int? currentStep,
    UserSettings? settings,
    bool? isLoading,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final LocalStorageRepository _localStorage;
  final NotificationService _notificationService = NotificationService();

  OnboardingNotifier(this._localStorage)
      : super(OnboardingState(
          settings: UserSettings.defaultSettings(),
        ));

  void nextStep() {
    if (state.currentStep < 5) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void updateDailyTarget(int minutes) {
    final newSettings = UserSettings(
      dailyTargetMinutes: minutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  void updateDaysPerAligner(int days) {
    final newSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: days,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  void updateCurrentAligner(int number) {
    final newSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: number,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  void updateTreatmentStartDate(DateTime date) {
    final newSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: date,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  void updateMorningReminder(int hour, int minute) {
    final newSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: hour,
      morningReminderMinute: minute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  void updateEveningReminder(int hour, int minute) {
    final newSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: hour,
      eveningReminderMinute: minute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: state.settings.onboardingCompleted,
    );
    state = state.copyWith(settings: newSettings);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(isLoading: true);
    
    // Bildirim izinlerini iste
    if (state.settings.notificationsEnabled) {
      await _notificationService.requestPermissions();
      
      // Günlük hatırlatmaları planla
      await _notificationService.scheduleDailyReminder(
        id: 1,
        title: 'Aligner Timer',
        body: 'Plaklarınızı takmayı unutmayın!',
        hour: state.settings.morningReminderHour,
        minute: state.settings.morningReminderMinute,
      );
      
      await _notificationService.scheduleDailyReminder(
        id: 2,
        title: 'Aligner Timer',
        body: 'Bugünkü hedefinizi tamamladınız mı?',
        hour: state.settings.eveningReminderHour,
        minute: state.settings.eveningReminderMinute,
      );
    }
    
    // Ayarları kaydet
    final completedSettings = UserSettings(
      dailyTargetMinutes: state.settings.dailyTargetMinutes,
      daysPerAligner: state.settings.daysPerAligner,
      currentAlignerNumber: state.settings.currentAlignerNumber,
      treatmentStartDate: state.settings.treatmentStartDate,
      morningReminderHour: state.settings.morningReminderHour,
      morningReminderMinute: state.settings.morningReminderMinute,
      eveningReminderHour: state.settings.eveningReminderHour,
      eveningReminderMinute: state.settings.eveningReminderMinute,
      notificationsEnabled: state.settings.notificationsEnabled,
      onboardingCompleted: true,
    );
    
    await _localStorage.saveSettings(completedSettings);
    state = state.copyWith(isLoading: false);
  }
}
