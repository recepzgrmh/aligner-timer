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

class TimerRepository {
  final LocalStorageRepository _localStorage;
  final _uuid = const Uuid();

  TimerRepository(this._localStorage);

  Future<bool> hasActiveSession() async {
    final activeSession = await _localStorage.getActiveSession();
    return activeSession != null;
  }

  Future<WearSession?> getActiveSession() async {
    return await _localStorage.getActiveSession();
  }

  Future<WearSession> startSession() async {
    final now = DateTime.now();
    final dateKey = now.dateKey;
    
    final session = WearSession.start(
      id: _uuid.v4(),
      startTime: now,
      dateKey: dateKey,
    );
    
    await _localStorage.saveSession(session);
    return session;
  }

  Future<WearSession?> stopSession() async {
    final activeSession = await _localStorage.getActiveSession();
    if (activeSession == null) return null;

    final stoppedSession = activeSession.stop();
    await _localStorage.saveSession(stoppedSession);
    
    // Günlük özet güncelle
    await _updateDailySummary(stoppedSession.dateKey);
    
    return stoppedSession;
  }

  Future<Duration> getTodayTotalWearTime() async {
    final dateKey = DateTime.now().dateKey;
    final sessions = await _localStorage.getSessionsForDate(dateKey);
    
    int totalMinutes = 0;
    
    for (final session in sessions) {
      if (session.isActive) {
        totalMinutes += session.durationMinutes;
      } else {
        totalMinutes += session.durationMinutes;
      }
    }
    
    return Duration(minutes: totalMinutes);
  }

  Future<DailySummary> getTodaySummary() async {
    final dateKey = DateTime.now().dateKey;
    final existingSummary = await _localStorage.getSummaryForDate(dateKey);
    
    if (existingSummary != null) {
      // Aktif oturum varsa güncelle
      final activeSession = await _localStorage.getActiveSession();
      if (activeSession != null) {
        final totalTime = await getTodayTotalWearTime();
        final settings = await _localStorage.getSettings();
        
        final updatedSummary = DailySummary(
          dateKey: dateKey,
          totalWearMinutes: totalTime.inMinutes,
          goalAchieved: totalTime.inMinutes >= settings.dailyTargetMinutes,
          sessionIds: existingSummary.sessionIds,
          dailyTargetMinutes: settings.dailyTargetMinutes,
          alignerNumber: settings.currentAlignerNumber,
        );
        
        await _localStorage.saveSummary(updatedSummary);
        return updatedSummary;
      }
      
      return existingSummary;
    }
    
    // Yeni özet oluştur
    final settings = await _localStorage.getSettings();
    final totalTime = await getTodayTotalWearTime();
    
    final newSummary = DailySummary(
      dateKey: dateKey,
      totalWearMinutes: totalTime.inMinutes,
      goalAchieved: totalTime.inMinutes >= settings.dailyTargetMinutes,
      sessionIds: [],
      dailyTargetMinutes: settings.dailyTargetMinutes,
      alignerNumber: settings.currentAlignerNumber,
    );
    
    await _localStorage.saveSummary(newSummary);
    return newSummary;
  }

  Future<void> _updateDailySummary(String dateKey) async {
    final sessions = await _localStorage.getSessionsForDate(dateKey);
    final settings = await _localStorage.getSettings();
    
    int totalMinutes = 0;
    final sessionIds = <String>[];
    
    for (final session in sessions) {
      if (!session.isActive) {
        totalMinutes += session.durationMinutes;
        sessionIds.add(session.id);
      }
    }
    
    final summary = DailySummary(
      dateKey: dateKey,
      totalWearMinutes: totalMinutes,
      goalAchieved: totalMinutes >= settings.dailyTargetMinutes,
      sessionIds: sessionIds,
      dailyTargetMinutes: settings.dailyTargetMinutes,
      alignerNumber: settings.currentAlignerNumber,
    );
    
    await _localStorage.saveSummary(summary);
  }

  Future<void> handleDayChange() async {
    // Aktif oturum varsa ve gün değiştiyse
    final activeSession = await _localStorage.getActiveSession();
    if (activeSession != null) {
      final today = DateTime.now().dateKey;
      
      if (activeSession.dateKey != today) {
        // Dünkü oturumu bitir
        final yesterdayEnd = DateTime(
          int.parse(activeSession.dateKey.split('-')[0]),
          int.parse(activeSession.dateKey.split('-')[1]),
          int.parse(activeSession.dateKey.split('-')[2]),
          23, 59, 59,
        );
        
        final stoppedSession = WearSession(
          id: activeSession.id,
          startTime: activeSession.startTime,
          endTime: yesterdayEnd,
          isActive: false,
          dateKey: activeSession.dateKey,
        );
        
        await _localStorage.saveSession(stoppedSession);
        await _updateDailySummary(activeSession.dateKey);
        
        // Bugün için yeni oturum başlat
        final newSession = WearSession.start(
          id: _uuid.v4(),
          startTime: DateTime.now(),
          dateKey: today,
        );
        
        await _localStorage.saveSession(newSession);
      }
    }
  }
}
