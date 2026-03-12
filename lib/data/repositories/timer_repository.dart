import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/extensions/duration_extensions.dart';
import '../models/daily_summary.dart';
import '../models/wear_session.dart';
import 'local_storage_repository.dart';

final timerRepositoryProvider = Provider<TimerRepository>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return TimerRepository(localStorage);
});

/// Repository for managing wear timer sessions
/// 
/// Handles:
/// - Starting/stopping wear sessions
/// - Midnight crossing (sessions spanning multiple days)
/// - Daily summary calculations
/// - State validation
class TimerRepository {
  final LocalStorageRepository _localStorage;
  final _uuid = const Uuid();

  TimerRepository(this._localStorage);

  /// Check if there's an active session
  Future<bool> hasActiveSession() async {
    final activeSession = await _localStorage.getActiveSession();
    return activeSession != null;
  }

  /// Get the current active session (if any)
  Future<WearSession?> getActiveSession() async {
    return await _localStorage.getActiveSession();
  }

  /// Start a new wear session
  /// 
  /// Throws [StateError] if there's already an active session
  Future<WearSession> startSession() async {
    // Check for existing active session
    final existingSession = await _localStorage.getActiveSession();
    if (existingSession != null) {
      throw StateError('Cannot start session: already have active session ${existingSession.id}');
    }

    final now = DateTime.now();
    final dateKey = now.dateKey;

    final session = WearSession.start(
      id: _uuid.v4(),
      startTime: now,
      dateKey: dateKey,
    );

    await _localStorage.saveSession(session);
    
    if (kDebugMode) {
      print('TimerRepository: Started session ${session.id} at $dateKey');
    }
    
    return session;
  }

  /// Stop the current active session
  /// 
  /// Returns the stopped session, or null if no active session
  /// Handles midnight crossing by splitting the session at midnight
  Future<WearSession?> stopSession() async {
    final activeSession = await _localStorage.getActiveSession();
    if (activeSession == null) {
      if (kDebugMode) {
        print('TimerRepository: No active session to stop');
      }
      return null;
    }

    final now = DateTime.now();
    final today = now.dateKey;

    // Check if session spans midnight (started on a different day)
    if (activeSession.dateKey != today) {
      return await _stopCrossDaySession(activeSession, now);
    }

    // Normal same-day stop
    final stoppedSession = activeSession.stop();
    await _localStorage.saveSession(stoppedSession);
    await _updateDailySummary(today);

    if (kDebugMode) {
      print('TimerRepository: Stopped session ${stoppedSession.id}, duration: ${stoppedSession.durationMinutes}min');
    }

    return stoppedSession;
  }

  /// Handle stopping a session that spans midnight
  /// 
  /// Splits the session at midnight and creates separate sessions for each day
  Future<WearSession> _stopCrossDaySession(WearSession activeSession, DateTime stopTime) async {
    final yesterdayKey = activeSession.dateKey;
    final todayKey = stopTime.dateKey;

    // Parse yesterday's date
    final yesterdayDate = DateTimeExtensions.fromDateKey(yesterdayKey);

    // 1. Complete yesterday's session at 23:59:59.999
    final yesterdayEnd = yesterdayDate.endOfDay;
    final yesterdaySession = WearSession(
      id: activeSession.id,
      startTime: activeSession.startTime,
      endTime: yesterdayEnd,
      isActive: false,
      dateKey: yesterdayKey,
    );
    await _localStorage.saveSession(yesterdaySession);
    await _updateDailySummary(yesterdayKey);

    // 2. Create today's session from 00:00:00 to now
    final todayStart = stopTime.startOfDay;
    final todaySession = WearSession(
      id: _uuid.v4(),
      startTime: todayStart,
      endTime: stopTime,
      isActive: false,
      dateKey: todayKey,
    );
    await _localStorage.saveSession(todaySession);
    await _updateDailySummary(todayKey);

    if (kDebugMode) {
      print('TimerRepository: Cross-day stop handled');
      print('  Yesterday: ${yesterdaySession.durationMinutes}min');
      print('  Today: ${todaySession.durationMinutes}min');
    }

    return todaySession;
  }

  /// Get total wear time for today
  Future<Duration> getTodayTotalWearTime() async {
    final dateKey = DateTime.now().dateKey;
    return getTotalWearTimeForDate(dateKey);
  }

  /// Get total wear time for a specific date
  Future<Duration> getTotalWearTimeForDate(String dateKey) async {
    final sessions = await _localStorage.getSessionsForDate(dateKey);
    final activeSession = await _localStorage.getActiveSession();

    int totalMinutes = 0;

    // Add completed sessions for this date
    for (final session in sessions) {
      if (!session.isActive) {
        totalMinutes += session.durationMinutes;
      }
    }

    // Add active session if it belongs to this date
    if (activeSession != null && activeSession.dateKey == dateKey) {
      totalMinutes += activeSession.durationMinutes;
    }

    return Duration(minutes: totalMinutes);
  }

  /// Get or create today's summary
  Future<DailySummary> getTodaySummary() async {
    final dateKey = DateTime.now().dateKey;
    return getSummaryForDate(dateKey);
  }

  /// Get or create summary for a specific date
  Future<DailySummary> getSummaryForDate(String dateKey) async {
    final settings = await _localStorage.getSettings();
    final existingSummary = await _localStorage.getSummaryForDate(dateKey);

    if (existingSummary != null) {
      // Update if active session exists for this date
      final activeSession = await _localStorage.getActiveSession();
      if (activeSession != null && activeSession.dateKey == dateKey) {
        return _createOrUpdateSummary(dateKey, settings.dailyTargetMinutes, settings.currentAlignerNumber);
      }
      return existingSummary;
    }

    // Create new summary
    return _createOrUpdateSummary(dateKey, settings.dailyTargetMinutes, settings.currentAlignerNumber);
  }

  /// Create or update daily summary
  Future<DailySummary> _createOrUpdateSummary(
    String dateKey,
    int dailyTargetMinutes,
    int alignerNumber,
  ) async {
    final totalMinutes = await _calculateTotalMinutesForDate(dateKey);

    final sessions = await _localStorage.getSessionsForDate(dateKey);
    final sessionIds = sessions.map((s) => s.id).toList();

    final summary = DailySummary(
      dateKey: dateKey,
      totalWearMinutes: totalMinutes,
      goalAchieved: totalMinutes >= dailyTargetMinutes,
      sessionIds: sessionIds,
      dailyTargetMinutes: dailyTargetMinutes,
      alignerNumber: alignerNumber,
    );

    await _localStorage.saveSummary(summary);
    return summary;
  }

  /// Calculate total minutes for a date
  Future<int> _calculateTotalMinutesForDate(String dateKey) async {
    final sessions = await _localStorage.getSessionsForDate(dateKey);
    final activeSession = await _localStorage.getActiveSession();

    int totalMinutes = 0;

    for (final session in sessions) {
      if (!session.isActive) {
        totalMinutes += session.durationMinutes;
      }
    }

    if (activeSession != null && activeSession.dateKey == dateKey) {
      totalMinutes += activeSession.durationMinutes;
    }

    return totalMinutes;
  }

  /// Update daily summary for a date
  Future<void> _updateDailySummary(String dateKey) async {
    final settings = await _localStorage.getSettings();
    await _createOrUpdateSummary(dateKey, settings.dailyTargetMinutes, settings.currentAlignerNumber);
  }

  /// Handle day change - must be called on app startup and when resuming
  /// 
  /// If there's an active session from a previous day, it handles the midnight
  /// crossing by splitting the session and updating summaries
  Future<void> handleDayChange() async {
    final activeSession = await _localStorage.getActiveSession();
    if (activeSession == null) return;

    final today = DateTime.now().dateKey;

    if (activeSession.dateKey == today) {
      // No day change, nothing to do
      return;
    }

    // Session spans midnight - finalize yesterday, start new today
    if (kDebugMode) {
      print('TimerRepository: Handling day change from ${activeSession.dateKey} to $today');
    }

    final now = DateTime.now();
    await _stopCrossDaySession(activeSession, now);

    // Note: We don't auto-start a new session - user needs to explicitly start
    // This prevents counting time when aligners might have been removed overnight
  }

  /// Force stop any active session (for data reset or emergency stop)
  Future<void> forceStopAllSessions() async {
    final activeSession = await _localStorage.getActiveSession();
    if (activeSession != null) {
      final stopped = activeSession.stop();
      await _localStorage.saveSession(stopped);
      await _updateDailySummary(stopped.dateKey);
    }
  }

  /// Validate timer state consistency
  /// 
  /// Returns true if state is valid, false if there are issues
  Future<bool> validateState() async {
    try {
      final sessions = await _localStorage.getSessionsForDate(DateTime.now().dateKey);
      final activeSession = await _localStorage.getActiveSession();

      // Check for multiple active sessions (shouldn't happen with proper implementation)
      int activeCount = 0;
      for (final session in sessions) {
        if (session.isActive) activeCount++;
      }
      if (activeSession != null) activeCount++;

      // Active session in memory counts as 1, but shouldn't be in today's completed sessions
      if (activeCount > 1) {
        if (kDebugMode) {
          print('TimerRepository: Validation failed - multiple active sessions found');
        }
        return false;
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('TimerRepository: Validation error: $e');
      }
      return false;
    }
  }

  /// Repair timer state if inconsistent
  Future<void> repairState() async {
    if (kDebugMode) {
      print('TimerRepository: Repairing state...');
    }

    // Find all sessions marked as active
    final allSessions = await _localStorage.getSessionsForDate(DateTime.now().dateKey);
    final now = DateTime.now();
    final today = now.dateKey;

    for (final session in allSessions) {
      if (session.isActive) {
        // If it's from a different day, stop it at midnight
        if (session.dateKey != today) {
          final date = DateTimeExtensions.fromDateKey(session.dateKey);
          final endTime = date.endOfDay;
          final fixed = WearSession(
            id: session.id,
            startTime: session.startTime,
            endTime: endTime,
            isActive: false,
            dateKey: session.dateKey,
          );
          await _localStorage.saveSession(fixed);
          await _updateDailySummary(session.dateKey);
        }
      }
    }

    if (kDebugMode) {
      print('TimerRepository: State repair complete');
    }
  }
}
