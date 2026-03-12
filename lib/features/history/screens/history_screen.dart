import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/strings.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/daily_note.dart';
import '../providers/history_provider.dart';
import '../widgets/compliance_chart.dart';
import '../widgets/daily_list_item.dart';
import '../widgets/streak_card.dart';

/// Geçmiş ekranı
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _selectedDays = 7;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyProvider.notifier).loadHistory(_selectedDays);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyProvider);
    final isPremiumAsync = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
      ),
      body: isPremiumAsync.when(
        loading: () => const _LoadingView(),
        error: (err, _) => const _ErrorView(),
        data: (isPremium) => _HistoryContent(
          state: state,
          isPremium: isPremium,
          selectedDays: _selectedDays,
          onDaysChanged: (days) => _onDaysChanged(days, isPremium),
          onAddNote: (dateKey) => _showAddNoteDialog(context, dateKey),
        ),
      ),
    );
  }

  void _onDaysChanged(int days, bool isPremium) {
    if (days == 30 && !isPremium) {
      _showPremiumDialog(context);
      return;
    }
    setState(() {
      _selectedDays = days;
    });
    ref.read(historyProvider.notifier).loadHistory(days);
  }

  void _showPremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.premiumTitle),
        content: const Text(
          '30 günlük geçmiş görünümü Premium özelliğidir.\n\nPremium\'a geçmek ister misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/premium');
            },
            child: const Text(AppStrings.goPremium),
          ),
        ],
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context, String dateKey) {
    final note = ref.read(historyProvider).notes[dateKey];
    showDialog(
      context: context,
      builder: (context) => _AddNoteDialog(
        dateKey: dateKey,
        existingNote: note,
        onSave: (note, painLevel) {
          ref.read(historyProvider.notifier).addNote(dateKey, note, painLevel);
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Geçmiş yükleniyor...'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          const Text(AppStrings.errorGeneric),
        ],
      ),
    );
  }
}

class _HistoryContent extends StatelessWidget {
  final HistoryState state;
  final bool isPremium;
  final int selectedDays;
  final ValueChanged<int> onDaysChanged;
  final ValueChanged<String> onAddNote;

  const _HistoryContent({
    required this.state,
    required this.isPremium,
    required this.selectedDays,
    required this.onDaysChanged,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            _DaysSelector(
              selectedDays: selectedDays,
              onSelectionChanged: onDaysChanged,
              isPremium: isPremium,
            ),
            Expanded(
              child: state.isLoading
                  ? const _LoadingView()
                  : state.summaries.isEmpty
                      ? const _EmptyState()
                      : _HistoryList(
                          state: state,
                          onAddNote: onAddNote,
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _DaysSelector extends StatelessWidget {
  final int selectedDays;
  final ValueChanged<int> onSelectionChanged;
  final bool isPremium;

  const _DaysSelector({
    required this.selectedDays,
    required this.onSelectionChanged,
    required this.isPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        label: 'Zaman aralığı seçimi',
        child: SegmentedButton<int>(
          segments: [
            const ButtonSegment(
              value: 7,
              label: Text(AppStrings.last7Days),
            ),
            ButtonSegment(
              value: 30,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(AppStrings.last30Days),
                  if (!isPremium) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.lock,
                      size: 12,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ],
          selected: {selectedDays},
          onSelectionChanged: (selected) {
            onSelectionChanged(selected.first);
          },
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  final HistoryState state;
  final ValueChanged<String> onAddNote;

  const _HistoryList({
    required this.state,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.bestStreak != null)
                StreakCard(
                  bestStreak: state.bestStreak!,
                  averageCompliance: state.averageCompliance ?? 0,
                )
                    .animate()
                    .fadeIn(duration: const Duration(milliseconds: 400))
                    .slideY(begin: 0.1, end: 0),
              const SizedBox(height: 16),
              if (state.summaries.isNotEmpty)
                ComplianceChart(summaries: state.summaries)
                    .animate()
                    .fadeIn(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                    )
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),
              const SizedBox(height: 24),
              Text(
                'Günlük Kayıtlar',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
              const SizedBox(height: 12),
              ...state.summaries.asMap().entries.map((entry) {
                final index = entry.key;
                final summary = entry.value;
                final note = state.notes[summary.dateKey];

                return DailyListItem(
                  summary: summary,
                  note: note,
                  onAddNote: () => onAddNote(summary.dateKey),
                )
                    .animate()
                    .fadeIn(
                      delay: Duration(milliseconds: 400 + (index * 50)),
                      duration: const Duration(milliseconds: 400),
                    )
                    .slideX(begin: 0.05, end: 0);
              }),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 64,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.emptyHistory,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              AppStrings.emptyHistoryDesc,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddNoteDialog extends StatefulWidget {
  final String dateKey;
  final DailyNote? existingNote;
  final Function(String? note, int? painLevel) onSave;

  const _AddNoteDialog({
    required this.dateKey,
    this.existingNote,
    required this.onSave,
  });

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  late TextEditingController _noteController;
  int? _selectedPainLevel;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.existingNote?.note ?? '');
    _selectedPainLevel = widget.existingNote?.painLevel;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = widget.dateKey.split('-');
    final formattedDate = '${parts[2]}.${parts[1]}.${parts[0]}';

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.addNote),
          Text(
            formattedDate,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.painLevel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                final level = index + 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text('$level'),
                      selected: _selectedPainLevel == level,
                      onSelected: (selected) {
                        setState(() {
                          _selectedPainLevel = selected ? level : null;
                        });
                      },
                      backgroundColor: _getPainColor(level).withValues(alpha: 0.2),
                      selectedColor: _getPainColor(level),
                      labelStyle: TextStyle(
                        color: _selectedPainLevel == level
                            ? Colors.white
                            : _getPainColor(level),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: AppStrings.noteHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final noteText = _noteController.text.trim();
            widget.onSave(
              noteText.isEmpty ? null : noteText,
              _selectedPainLevel,
            );
            Navigator.pop(context);
          },
          child: const Text(AppStrings.save),
        ),
      ],
    );
  }

  Color _getPainColor(int level) {
    switch (level) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }
}
