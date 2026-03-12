import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/daily_note.dart';
import '../models/daily_summary.dart';
import '../models/subscription_status.dart';
import '../models/user_settings.dart';
import '../models/wear_session.dart';

final localStorageRepositoryProvider = Provider<LocalStorageRepository>((ref) {
  return LocalStorageRepository();
});

class LocalStorageRepository {
  static const String _settingsBox = 'settings';
  static const String _sessionsBox = 'sessions';
  static const String _summariesBox = 'summaries';
  static const String _notesBox = 'notes';
  static const String _subscriptionBox = 'subscription';

  Box<UserSettings>? _settingsBoxInstance;
  Box<WearSession>? _sessionsBoxInstance;
  Box<DailySummary>? _summariesBoxInstance;
  Box<DailyNote>? _notesBoxInstance;
  Box<SubscriptionStatus>? _subscriptionBoxInstance;
  
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    
    _settingsBoxInstance = await Hive.openBox<UserSettings>(_settingsBox);
    _sessionsBoxInstance = await Hive.openBox<WearSession>(_sessionsBox);
    _summariesBoxInstance = await Hive.openBox<DailySummary>(_summariesBox);
    _notesBoxInstance = await Hive.openBox<DailyNote>(_notesBox);
    _subscriptionBoxInstance = await Hive.openBox<SubscriptionStatus>(_subscriptionBox);
    
    _initialized = true;
  }

  // User Settings
  Future<UserSettings> getSettings() async {
    if (_settingsBoxInstance == null) {
      await init();
    }
    
    final settings = _settingsBoxInstance!.get('user_settings');
    if (settings == null) {
      final defaultSettings = UserSettings.defaultSettings();
      await _settingsBoxInstance!.put('user_settings', defaultSettings);
      return defaultSettings;
    }
    return settings;
  }

  Future<void> saveSettings(UserSettings settings) async {
    if (_settingsBoxInstance == null) {
      await init();
    }
    await _settingsBoxInstance!.put('user_settings', settings);
  }

  Future<bool> isOnboardingCompleted() async {
    final settings = await getSettings();
    return settings.onboardingCompleted;
  }

  // Wear Sessions
  Future<List<WearSession>> getSessionsForDate(String dateKey) async {
    if (_sessionsBoxInstance == null) {
      await init();
    }
    
    return _sessionsBoxInstance!.values
        .where((session) => session.dateKey == dateKey)
        .toList();
  }

  Future<WearSession?> getActiveSession() async {
    if (_sessionsBoxInstance == null) {
      await init();
    }
    
    try {
      return _sessionsBoxInstance!.values.firstWhere((session) => session.isActive);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveSession(WearSession session) async {
    if (_sessionsBoxInstance == null) {
      await init();
    }
    await _sessionsBoxInstance!.put(session.id, session);
  }

  Future<void> deleteSession(String sessionId) async {
    if (_sessionsBoxInstance == null) {
      await init();
    }
    await _sessionsBoxInstance!.delete(sessionId);
  }

  // Daily Summaries
  Future<DailySummary?> getSummaryForDate(String dateKey) async {
    if (_summariesBoxInstance == null) {
      await init();
    }
    return _summariesBoxInstance!.get(dateKey);
  }

  Future<void> saveSummary(DailySummary summary) async {
    if (_summariesBoxInstance == null) {
      await init();
    }
    await _summariesBoxInstance!.put(summary.dateKey, summary);
  }

  Future<List<DailySummary>> getLastNDays(int n) async {
    if (_summariesBoxInstance == null) {
      await init();
    }
    
    final summaries = _summariesBoxInstance!.values.toList();
    summaries.sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return summaries.take(n).toList();
  }

  // Daily Notes
  Future<DailyNote?> getNoteForDate(String dateKey) async {
    if (_notesBoxInstance == null) {
      await init();
    }
    return _notesBoxInstance!.get(dateKey);
  }

  Future<void> saveNote(DailyNote note) async {
    if (_notesBoxInstance == null) {
      await init();
    }
    await _notesBoxInstance!.put(note.dateKey, note);
  }

  // Subscription Status
  Future<SubscriptionStatus> getSubscriptionStatus() async {
    if (_subscriptionBoxInstance == null) {
      await init();
    }
    
    final status = _subscriptionBoxInstance!.get('subscription');
    if (status == null) {
      final defaultStatus = SubscriptionStatus.free();
      await _subscriptionBoxInstance!.put('subscription', defaultStatus);
      return defaultStatus;
    }
    return status;
  }

  Future<void> saveSubscriptionStatus(SubscriptionStatus status) async {
    if (_subscriptionBoxInstance == null) {
      await init();
    }
    await _subscriptionBoxInstance!.put('subscription', status);
  }

  // Reset Data
  Future<void> resetAllData() async {
    if (_sessionsBoxInstance != null) {
      await _sessionsBoxInstance!.clear();
    }
    if (_summariesBoxInstance != null) {
      await _summariesBoxInstance!.clear();
    }
    if (_notesBoxInstance != null) {
      await _notesBoxInstance!.clear();
    }
    if (_settingsBoxInstance != null) {
      await _settingsBoxInstance!.clear();
    }
  }
}
