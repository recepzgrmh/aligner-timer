import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/strings.dart';

import '../providers/dashboard_provider.dart';
import '../widgets/aligner_info_card.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/timer_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: state.isLoading || state.settings == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref.read(dashboardProvider.notifier).loadData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ana timer kartı
                    TimerCard(
                      hasActiveSession: state.hasActiveSession,
                      sessionDuration: state.currentSessionDuration,
                      onStart: () => ref.read(dashboardProvider.notifier).startSession(),
                      onStop: () => ref.read(dashboardProvider.notifier).stopSession(),
                    ),
                    const SizedBox(height: 24),
                    
                    // İlerleme halkası
                    ProgressRing(
                      progress: state.compliancePercentage,
                      totalWearTime: state.totalWearTime,
                      targetDuration: state.settings!.dailyTargetDuration,
                      isGoalAchieved: state.isGoalAchieved,
                    ),
                    const SizedBox(height: 24),
                    
                    // Günlük hedef kartı
                    DailyGoalCard(
                      totalWearTime: state.totalWearTime,
                      targetDuration: state.settings!.dailyTargetDuration,
                      compliancePercentage: state.compliancePercentage,
                    ),
                    const SizedBox(height: 16),
                    
                    // Plak bilgisi kartı
                    AlignerInfoCard(
                      currentAligner: state.settings!.currentAlignerNumber,
                      daysUntilChange: state.settings!.daysUntilNextAlignerChange,
                      onChangeAligner: () => _showChangeAlignerDialog(context, ref),
                    ),
                    const SizedBox(height: 24),
                    
                    // Geçmiş butonu
                    OutlinedButton.icon(
                      onPressed: () => context.push('/history'),
                      icon: const Icon(Icons.history),
                      label: const Text(AppStrings.historyTitle),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              context.push('/history');
              break;
            case 2:
              context.push('/settings');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Rapor',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }

  void _showChangeAlignerDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.changeAlignerTitle),
        content: const Text(AppStrings.changeAlignerConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(dashboardProvider.notifier).changeAligner();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.changeAlignerSuccess)),
              );
            },
            child: const Text(AppStrings.changeAligner),
          ),
        ],
      ),
    );
  }
}
