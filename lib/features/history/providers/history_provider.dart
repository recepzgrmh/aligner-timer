import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/daily_note.dart';
import '../../../data/models/daily_summary.dart';
import '../../../data/repositories/local_storage_repository.dart';

final historyProvider = StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return HistoryNotifier(localStorage);
});



class HistoryState {
  final List<DailySummary> summaries;
  final Map<String, DailyNote> notes;
  final bool isLoading;
  final int? bestStreak;
  final double? averageCompliance;

  HistoryState({
    this.summaries = const [],
    this.notes = const {},
    this.isLoading = true,
    this.bestStreak,
    this.averageCompliance,
  });

  HistoryState copyWith({
    List<DailySummary>? summaries,
    Map<String, DailyNote>? notes,
    bool? isLoading,
    int? bestStreak,
    double? averageCompliance,
  }) {
    return HistoryState(
      summaries: summaries ?? this.summaries,
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      bestStreak: bestStreak ?? this.bestStreak,
      averageCompliance: averageCompliance ?? this.averageCompliance,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final LocalStorageRepository _localStorage;

  HistoryNotifier(this._localStorage) : super(HistoryState());

  Future<void> loadHistory(int days) async {
    state = state.copyWith(isLoading: true);
    
    final summaries = await _localStorage.getLastNDays(days);
    final notes = <String, DailyNote>{};
    
    for (final summary in summaries) {
      final note = await _localStorage.getNoteForDate(summary.dateKey);
      if (note != null) {
        notes[summary.dateKey] = note;
      }
    }
    
    // Hesaplamalar
    final bestStreak = _calculateBestStreak(summaries);
    final averageCompliance = _calculateAverageCompliance(summaries);
    
    state = state.copyWith(
      summaries: summaries,
      notes: notes,
      isLoading: false,
      bestStreak: bestStreak,
      averageCompliance: averageCompliance,
    );
  }

  int _calculateBestStreak(List<DailySummary> summaries) {
    if (summaries.isEmpty) return 0;
    
    int currentStreak = 0;
    int maxStreak = 0;
    
    for (final summary in summaries.reversed) {
      if (summary.goalAchieved) {
        currentStreak++;
        maxStreak = currentStreak > maxStreak ? currentStreak : maxStreak;
      } else {
        currentStreak = 0;
      }
    }
    
    return maxStreak;
  }

  double _calculateAverageCompliance(List<DailySummary> summaries) {
    if (summaries.isEmpty) return 0.0;
    
    double totalCompliance = 0;
    for (final summary in summaries) {
      totalCompliance += summary.compliancePercentage;
    }
    
    return totalCompliance / summaries.length;
  }

  Future<void> addNote(String dateKey, String? note, int? painLevel) async {
    final dailyNote = DailyNote(
      dateKey: dateKey,
      note: note,
      painLevel: painLevel,
      createdAt: DateTime.now(),
    );
    
    await _localStorage.saveNote(dailyNote);
    
    final updatedNotes = Map<String, DailyNote>.from(state.notes);
    updatedNotes[dateKey] = dailyNote;
    
    state = state.copyWith(notes: updatedNotes);
  }
}
