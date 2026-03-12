import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/strings.dart';

import '../../../core/providers/subscription_provider.dart';
import '../providers/history_provider.dart';
import '../widgets/compliance_chart.dart';
import '../widgets/daily_list_item.dart';
import '../widgets/streak_card.dart';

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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text(AppStrings.errorGeneric)),
        data: (isPremium) {
          return Column(
            children: [
              // Gün seçimi
              Padding(
                padding: const EdgeInsets.all(16),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 7,
                      label: Text(AppStrings.last7Days),
                    ),
                    ButtonSegment(
                      value: 30,
                      label: Text(AppStrings.last30Days),
                    ),
                  ],
                  selected: {_selectedDays},
                  onSelectionChanged: (selected) {
                    final days = selected.first;
                    if (days == 30 && !isPremium) {
                      _showPremiumDialog(context);
                      return;
                    }
                    setState(() {
                      _selectedDays = days;
                    });
                    ref.read(historyProvider.notifier).loadHistory(days);
                  },
                ),
              ),
              
              // İçerik
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.summaries.isEmpty
                        ? _buildEmptyState(context)
                        : _buildContent(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, HistoryState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Streak kartı
          if (state.bestStreak != null)
            StreakCard(
              bestStreak: state.bestStreak!,
              averageCompliance: state.averageCompliance ?? 0,
            ),
          const SizedBox(height: 16),
          
          // Grafik
          if (state.summaries.isNotEmpty)
            ComplianceChart(summaries: state.summaries),
          const SizedBox(height: 16),
          
          // Günlük liste
          Text(
            'Günlük Kayıtlar',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...state.summaries.map((summary) {
            final note = state.notes[summary.dateKey];
            return DailyListItem(
              summary: summary,
              note: note,
              onAddNote: () => _showAddNoteDialog(context, summary.dateKey),
            );
          }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.emptyHistory,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.emptyHistoryDesc,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showPremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.premiumTitle),
        content: const Text(
          '30 günlük geçmiş görünümü Premium özelliğidir. Premium\'a geçmek ister misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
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
    final noteController = TextEditingController();
    int? selectedPainLevel;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text(AppStrings.addNote),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  hintText: 'Notunuzu yazın...',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.painLevel,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (index) {
                  final level = index + 1;
                  return ChoiceChip(
                    label: Text('$level'),
                    selected: selectedPainLevel == level,
                    onSelected: (_) {
                      setState(() {
                        selectedPainLevel = level;
                      });
                    },
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(historyProvider.notifier).addNote(
                  dateKey,
                  noteController.text.isEmpty ? null : noteController.text,
                  selectedPainLevel,
                );
                Navigator.pop(context);
              },
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );
  }
}
