import 'package:hive/hive.dart';

import '../../core/extensions/duration_extensions.dart';

part 'wear_session.g.dart';

/// Model for a single aligner wear session
/// 
/// A session represents a continuous period where the aligners are worn.
/// Sessions are date-keyed to the day they started.
@HiveType(typeId: 1)
class WearSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime startTime;

  @HiveField(2)
  DateTime? endTime;

  @HiveField(3)
  bool isActive;

  /// Date key in YYYY-MM-DD format for the day this session belongs to
  @HiveField(4)
  String dateKey;

  WearSession({
    required this.id,
    required this.startTime,
    this.endTime,
    this.isActive = true,
    required this.dateKey,
  }) {
    // Validation
    if (id.isEmpty) {
      throw ArgumentError('Session ID cannot be empty');
    }
    if (dateKey.isEmpty) {
      throw ArgumentError('Date key cannot be empty');
    }
    if (endTime != null && endTime!.isBefore(startTime)) {
      throw ArgumentError('End time cannot be before start time');
    }
  }

  /// Duration of the session
  /// 
  /// For active sessions, calculates from start to now.
  /// For completed sessions, returns the stored duration.
  Duration get duration {
    if (isActive) {
      return DateTime.now().difference(startTime);
    }
    return endTime?.difference(startTime) ?? Duration.zero;
  }

  /// Duration in minutes (rounded down)
  int get durationMinutes => duration.inMinutes;

  /// Duration in hours (as double)
  double get durationHours => duration.inMinutes / 60.0;

  /// Factory to create a new active session
  /// 
  /// [id] - Unique session identifier
  /// [startTime] - When the session started
  /// [dateKey] - The date key (YYYY-MM-DD) this session belongs to
  factory WearSession.start({
    required String id,
    required DateTime startTime,
    required String dateKey,
  }) {
    return WearSession(
      id: id,
      startTime: startTime,
      isActive: true,
      dateKey: dateKey,
    );
  }

  /// Create a stopped version of this session
  /// 
  /// Returns a new WearSession with isActive=false and endTime=now.
  /// Does not modify the original session.
  WearSession stop() {
    if (!isActive) {
      throw StateError('Cannot stop an already stopped session');
    }
    
    final now = DateTime.now();
    
    return WearSession(
      id: id,
      startTime: startTime,
      endTime: now,
      isActive: false,
      dateKey: dateKey,
    );
  }

  /// Create a stopped session with a specific end time
  /// 
  /// Useful for midnight crossing scenarios where we need to
  /// stop at a specific time (e.g., 23:59:59)
  WearSession stopAt(DateTime endTime) {
    if (!isActive) {
      throw StateError('Cannot stop an already stopped session');
    }
    
    if (endTime.isBefore(startTime)) {
      throw ArgumentError('End time cannot be before start time');
    }

    return WearSession(
      id: id,
      startTime: startTime,
      endTime: endTime,
      isActive: false,
      dateKey: dateKey,
    );
  }

  /// Check if this session spans midnight (crosses into next day)
  bool get spansMidnight {
    if (isActive) {
      // Check if start date is different from today
      return DateTime.now().isDifferentDay(startTime);
    }
    if (endTime == null) return false;
    
    return startTime.isDifferentDay(endTime!);
  }

  /// Get the duration that falls on a specific date
  /// 
  /// For sessions spanning midnight, this returns only the portion
  /// that falls on the given date key.
  Duration durationOnDate(String targetDateKey) {
    if (dateKey != targetDateKey && !spansMidnight) {
      return Duration.zero;
    }

    final targetDate = _parseDateKey(targetDateKey);
    final targetStart = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final targetEnd = targetStart.add(const Duration(days: 1));

    final sessionStart = startTime;
    final sessionEnd = isActive ? DateTime.now() : endTime!;

    // Calculate overlap
    final overlapStart = sessionStart.isAfter(targetStart) ? sessionStart : targetStart;
    final overlapEnd = sessionEnd.isBefore(targetEnd) ? sessionEnd : targetEnd;

    if (overlapStart.isBefore(overlapEnd)) {
      return overlapEnd.difference(overlapStart);
    }
    return Duration.zero;
  }

  /// Parse a date key string to DateTime
  static DateTime _parseDateKey(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid dateKey format: $dateKey');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  @override
  String toString() {
    return 'WearSession(id: $id, dateKey: $dateKey, isActive: $isActive, duration: ${durationMinutes}min)';
  }
}
