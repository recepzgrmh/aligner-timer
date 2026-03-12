import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user_settings.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../services/notification_scheduler.dart';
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
  final NotificationScheduler _notificationScheduler = NotificationScheduler(NotificationService());

  OnboardingNotifier(this._localStorage)
      : super(OnboardingState(
          settings: UserSettings.defaultSettings(),
        ));

  void nextStep() {
    if (state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void updateDailyTarget(int minutes) {
    state = state.copyWith(
      settings: state.settings.copyWith(dailyTargetMinutes: minutes),
    );
  }

  void updateDaysPerAligner(int days) {
    state = state.copyWith(
      settings: state.settings.copyWith(daysPerAligner: days),
    );
  }

  void updateCurrentAligner(int number) {
    state = state.copyWith(
      settings: state.settings.copyWith(currentAlignerNumber: number),
    );
  }

  void updateTreatmentStartDate(DateTime date) {
    state = state.copyWith(
      settings: state.settings.copyWith(treatmentStartDate: date),
    );
  }

  void updateMorningReminder(int hour, int minute) {
    state = state.copyWith(
      settings: state.settings.copyWith(
        morningReminderHour: hour,
        morningReminderMinute: minute,
      ),
    );
  }

  void updateEveningReminder(int hour, int minute) {
    state = state.copyWith(
      settings: state.settings.copyWith(
        eveningReminderHour: hour,
        eveningReminderMinute: minute,
      ),
    );
  }

  void updateNotificationsEnabled(bool enabled) {
    state = state.copyWith(
      settings: state.settings.copyWith(notificationsEnabled: enabled),
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(isLoading: true);
    
    try {
      // Request notification permissions
      if (state.settings.notificationsEnabled) {
        final granted = await _notificationScheduler.requestPermissions();
        
        if (granted) {
          // Schedule all reminders
          await _notificationScheduler.scheduleAllReminders(state.settings);
          
          if (kDebugMode) {
            print('Onboarding: Notifications scheduled successfully');
          }
        } else {
          // User denied permissions, update settings
          state = state.copyWith(
            settings: state.settings.copyWith(notificationsEnabled: false),
          );
        }
      }
      
      // Save settings with onboarding completed
      final completedSettings = state.settings.copyWith(onboardingCompleted: true);
      await _localStorage.saveSettings(completedSettings);
      
      state = state.copyWith(
        settings: completedSettings,
        isLoading: false,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Onboarding: Error completing onboarding: $e');
      }
      state = state.copyWith(isLoading: false);
    }
  }
}
