import 'package:flutter/foundation.dart';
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

/// Repository for local data persistence using Hive
/// 
/// Handles all CRUD operations for:
/// - UserSettings
/// - WearSession
/// - DailySummary
/// - DailyNote
/// - SubscriptionStatus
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

  /// Initialize Hive boxes
  /// 
  /// Safe to call multiple times - subsequent calls are no-ops.
  Future<void> init() async {
    if (_initialized) return;
    
    try {
      _settingsBoxInstance = await Hive.openBox<UserSettings>(_settingsBox);
      _sessionsBoxInstance = await Hive.openBox<WearSession>(_sessionsBox);
      _summariesBoxInstance = await Hive.openBox<DailySummary>(_summariesBox);
      _notesBoxInstance = await Hive.openBox<DailyNote>(_notesBox);
      _subscriptionBoxInstance = await Hive.openBox<SubscriptionStatus>(_subscriptionBox);
      
      _initialized = true;
      
      if (kDebugMode) {
        print('LocalStorageRepository: Initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('LocalStorageRepository: Error initializing: $e');
      }
      rethrow;
    }
  }

  /// Ensure repository is initialized
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  // ==================== User Settings ====================

  /// Get user settings, creating defaults if not found
  Future<UserSettings> getSettings() async {
    await _ensureInitialized();
    
    try {
      final settings = _settingsBoxInstance!.get('user_settings');
      if (settings == null) {
        final defaultSettings = UserSettings.defaultSettings();
        await _settingsBoxInstance!.put('user_settings', defaultSettings);
        return defaultSettings;
      }
      return settings;
    } catch (e) {
      if (kDebugMode) {
        print('LocalStorageRepository: Error getting settings: $e');
      }
      // Return defaults on error
      return UserSettings.defaultSettings();
    }
  }

  /// Save user settings
  Future<void> saveSettings(UserSettings settings) async {
    await _ensureInitialized();
    await _settingsBoxInstance!.put('user_settings', settings);
  }

  /// Check if onboarding is completed
  Future<bool> isOnboardingCompleted() async {
    try {
      final settings = await getSettings();
      return settings.onboardingCompleted;
    } catch (e) {
      return false;
    }
  }

  // ==================== Wear Sessions ====================

  /// Get all sessions for a specific date
  Future<List<WearSession>> getSessionsForDate(String dateKey) async {
    await _ensureInitialized();
    
    return _sessionsBoxInstance!.values
        .where((session) => session.dateKey == dateKey)
        .toList();
  }

  /// Get the currently active session (if any)
  Future<WearSession?> getActiveSession() async {
    await _ensureInitialized();
    
    try {
      return _sessionsBoxInstance!.values.firstWhere(
        (session) => session.isActive,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get all sessions (useful for debugging/backup)
  Future<List<WearSession>> getAllSessions() async {
    await _ensureInitialized();
    return _sessionsBoxInstance!.values.toList();
  }

  /// Save a session
  Future<void> saveSession(WearSession session) async {
    await _ensureInitialized();
    await _sessionsBoxInstance!.put(session.id, session);
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    await _ensureInitialized();
    await _sessionsBoxInstance!.delete(sessionId);
  }

  /// Delete all sessions for a date
  Future<void> deleteSessionsForDate(String dateKey) async {
    await _ensureInitialized();
    final sessions = await getSessionsForDate(dateKey);
    for (final session in sessions) {
      await deleteSession(session.id);
    }
  }

  // ==================== Daily Summaries ====================

  /// Get summary for a specific date
  Future<DailySummary?> getSummaryForDate(String dateKey) async {
    await _ensureInitialized();
    return _summariesBoxInstance!.get(dateKey);
  }

  /// Save a daily summary
  Future<void> saveSummary(DailySummary summary) async {
    await _ensureInitialized();
    await _summariesBoxInstance!.put(summary.dateKey, summary);
  }

  /// Get summaries for the last N days
  /// 
  /// Returns in descending order (newest first)
  Future<List<DailySummary>> getLastNDays(int n) async {
    await _ensureInitialized();
    
    final summaries = _summariesBoxInstance!.values.toList();
    summaries.sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return summaries.take(n).toList();
  }

  /// Get all summaries within a date range
  Future<List<DailySummary>> getSummariesInRange(
    String startDateKey,
    String endDateKey,
  ) async {
    await _ensureInitialized();
    
    return _summariesBoxInstance!.values
        .where((s) => s.dateKey.compareTo(startDateKey) >= 0)
        .where((s) => s.dateKey.compareTo(endDateKey) <= 0)
        .toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
  }

  // ==================== Daily Notes ====================

  /// Get note for a specific date
  Future<DailyNote?> getNoteForDate(String dateKey) async {
    await _ensureInitialized();
    return _notesBoxInstance!.get(dateKey);
  }

  /// Save a daily note
  Future<void> saveNote(DailyNote note) async {
    await _ensureInitialized();
    await _notesBoxInstance!.put(note.dateKey, note);
  }

  /// Delete a note
  Future<void> deleteNote(String dateKey) async {
    await _ensureInitialized();
    await _notesBoxInstance!.delete(dateKey);
  }

  // ==================== Subscription Status ====================

  /// Get subscription status, creating free tier if not found
  Future<SubscriptionStatus> getSubscriptionStatus() async {
    await _ensureInitialized();
    
    try {
      final status = _subscriptionBoxInstance!.get('subscription');
      if (status == null) {
        final defaultStatus = SubscriptionStatus.free();
        await _subscriptionBoxInstance!.put('subscription', defaultStatus);
        return defaultStatus;
      }
      return status;
    } catch (e) {
      if (kDebugMode) {
        print('LocalStorageRepository: Error getting subscription: $e');
      }
      return SubscriptionStatus.free();
    }
  }

  /// Save subscription status
  Future<void> saveSubscriptionStatus(SubscriptionStatus status) async {
    await _ensureInitialized();
    await _subscriptionBoxInstance!.put('subscription', status);
  }

  // ==================== Data Management ====================

  /// Reset all data (for debugging/user request)
  Future<void> resetAllData() async {
    await _ensureInitialized();
    
    if (kDebugMode) {
      print('LocalStorageRepository: Resetting all data...');
    }
    
    await Future.wait([
      if (_sessionsBoxInstance != null) _sessionsBoxInstance!.clear(),
      if (_summariesBoxInstance != null) _summariesBoxInstance!.clear(),
      if (_notesBoxInstance != null) _notesBoxInstance!.clear(),
    ]);
    
    // Reset settings to defaults but keep onboarding state
    final currentSettings = await getSettings();
    final defaultSettings = UserSettings.defaultSettings()
        .copyWith(onboardingCompleted: currentSettings.onboardingCompleted);
    await saveSettings(defaultSettings);
    
    // Reset subscription to free
    await saveSubscriptionStatus(SubscriptionStatus.free());
    
    if (kDebugMode) {
      print('LocalStorageRepository: Data reset complete');
    }
  }

  /// Get storage statistics (for debugging)
  Future<Map<String, int>> getStorageStats() async {
    await _ensureInitialized();
    
    return {
      'sessions': _sessionsBoxInstance?.length ?? 0,
      'summaries': _summariesBoxInstance?.length ?? 0,
      'notes': _notesBoxInstance?.length ?? 0,
    };
  }

  /// Close all boxes (call on app shutdown)
  Future<void> close() async {
    await Future.wait([
      _settingsBoxInstance?.close() ?? Future.value(),
      _sessionsBoxInstance?.close() ?? Future.value(),
      _summariesBoxInstance?.close() ?? Future.value(),
      _notesBoxInstance?.close() ?? Future.value(),
      _subscriptionBoxInstance?.close() ?? Future.value(),
    ]);
    _initialized = false;
  }
}
