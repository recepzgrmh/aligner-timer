import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_button.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/timer_button.dart';

/// Dashboard ekranı - Ana sayfa
/// 
/// Hiyerarşi:
/// 1. Durum göstergesi (takılı/çıkarıldı)
/// 2. Hero timer butonu
/// 3. İlerleme kartı (bugünkü toplam, hedefe kalan)
/// 4. Bilgi kartları (mevcut plak, değişime kalan)
/// 5. Geçmiş butonu
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      extendBody: true,
      appBar: AppBar(
        title: const Text(AppStrings.dashboardTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
            tooltip: 'Ayarlar',
          ),
        ],
      ),
      body: state.isLoading || state.settings == null
          ? const _LoadingView()
          : _DashboardContent(state: state),
      bottomNavigationBar: _BottomNavBar(),
    );
  }
}

/// Bottom navigation bar
class _BottomNavBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
      ),
    );
  }
}

/// Loading state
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
          Text('Yükleniyor...'),
        ],
      ),
    );
  }
}

/// Main dashboard content
class _DashboardContent extends StatelessWidget {
  final DashboardState state;

  const _DashboardContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth > 600;

        return RefreshIndicator(
          onRefresh: () async {
            final container = ProviderScope.containerOf(context);
            await container.read(dashboardProvider.notifier).loadData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Status indicator
                    _StatusChip(isActive: state.hasActiveSession)
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 100))
                        .slideY(begin: -0.2, end: 0),
                    
                    const SizedBox(height: 32),

                    // Hero timer button
                    _TimerSection(
                      isActive: state.hasActiveSession,
                      duration: state.hasActiveSession
                          ? state.currentSessionDuration
                          : state.totalWearTime,
                    ),
                    
                    const SizedBox(height: 40),

                    // Today's progress card
                    _ProgressCard(
                      totalWearTime: state.totalWearTime,
                      targetDuration: state.settings!.dailyTargetDuration,
                      compliancePercentage: state.compliancePercentage,
                      isGoalAchieved: state.isGoalAchieved,
                    ),
                    
                    const SizedBox(height: 20),

                    // Info cards row
                    isWideScreen
                        ? _WideInfoCards(state: state)
                        : _NarrowInfoCards(state: state),
                    
                    const SizedBox(height: 24),

                    // History button
                    _HistoryButton(),
                    
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Status chip - shows aligner in/out state
class _StatusChip extends StatelessWidget {
  final bool isActive;

  const _StatusChip({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.successContainer
            : colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive 
              ? AppColors.success.withValues(alpha: 0.5)
              : colorScheme.outlineVariant,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pulsing dot for active state
          if (isActive)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.1, 1.1))
                .fadeIn()
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 10),
          Text(
            isActive ? AppStrings.alignerIn : AppStrings.alignerOut,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? AppColors.onSuccessContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Timer section with button
class _TimerSection extends ConsumerWidget {
  final bool isActive;
  final Duration duration;

  const _TimerSection({
    required this.isActive,
    required this.duration,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Timer button
        AnimatedButton(
          onTap: () {
            if (isActive) {
              ref.read(dashboardProvider.notifier).stopSession();
            } else {
              ref.read(dashboardProvider.notifier).startSession();
            }
          },
          scale: 0.95,
          child: TimerButton(
            isActive: isActive,
            duration: duration,
            onTap: () {}, // Handled by AnimatedButton
          ),
        )
            .animate()
            .scale(
              delay: const Duration(milliseconds: 200),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
            ),
        
        const SizedBox(height: 16),
        
        // Helpful microcopy
        Text(
          isActive 
              ? AppStrings.timerHintActive 
              : AppStrings.timerHintStart,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 400)),
      ],
    );
  }
}

/// Progress card - today's wear time and goal
class _ProgressCard extends StatelessWidget {
  final Duration totalWearTime;
  final Duration targetDuration;
  final double compliancePercentage;
  final bool isGoalAchieved;

  const _ProgressCard({
    required this.totalWearTime,
    required this.targetDuration,
    required this.compliancePercentage,
    required this.isGoalAchieved,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final remaining = targetDuration - totalWearTime;
    final isOverGoal = remaining.isNegative;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isGoalAchieved 
                          ? AppStrings.goalAchieved 
                          : AppStrings.remainingToGoal,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isGoalAchieved
                          ? totalWearTime.formattedLong
                          : isOverGoal 
                              ? '0 dk'
                              : remaining.formattedLong,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: isGoalAchieved 
                            ? AppColors.success 
                            : AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              // Percentage badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isGoalAchieved
                      ? AppColors.successContainer
                      : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(compliancePercentage * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isGoalAchieved
                        ? AppColors.onSuccessContainer
                        : colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: compliancePercentage.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isGoalAchieved ? AppColors.success : colorScheme.primary,
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Today's total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.todaysTotal,
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                totalWearTime.formattedLong,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 300))
        .slideY(begin: 0.1, end: 0);
  }
}

/// Info cards for narrow screens (2 cards)
class _NarrowInfoCards extends StatelessWidget {
  final DashboardState state;

  const _NarrowInfoCards({required this.state});

  @override
  Widget build(BuildContext context) {
    final daysUntil = state.settings!.daysUntilNextAlignerChange;
    final isChangeToday = daysUntil <= 0;

    return Row(
      children: [
        Expanded(
          child: _InfoCard(
            icon: PhosphorIcons.tooth(),
            label: AppStrings.currentAligner,
            value: '#${state.settings!.currentAlignerNumber}',
            color: AppColors.secondary,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 400))
              .slideX(begin: -0.1, end: 0),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
            icon: isChangeToday 
                ? PhosphorIcons.bellRinging() 
                : PhosphorIcons.calendarCheck(),
            label: AppStrings.daysUntilChange,
            value: isChangeToday 
                ? AppStrings.alignerChangeToday
                : '$daysUntil ${AppStrings.day}',
            color: isChangeToday ? AppColors.warning : AppColors.primary,
            isHighlighted: isChangeToday,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 500))
              .slideX(begin: 0.1, end: 0),
        ),
      ],
    );
  }
}

/// Info cards for wide screens (3 cards)
class _WideInfoCards extends StatelessWidget {
  final DashboardState state;

  const _WideInfoCards({required this.state});

  @override
  Widget build(BuildContext context) {
    final daysUntil = state.settings!.daysUntilNextAlignerChange;
    final isChangeToday = daysUntil <= 0;

    return Row(
      children: [
        Expanded(
          child: _InfoCard(
            icon: PhosphorIcons.tooth(),
            label: AppStrings.currentAligner,
            value: '#${state.settings!.currentAlignerNumber}',
            color: AppColors.secondary,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 400))
              .slideX(begin: -0.1, end: 0),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
            icon: isChangeToday 
                ? PhosphorIcons.bellRinging() 
                : PhosphorIcons.calendarCheck(),
            label: AppStrings.daysUntilChange,
            value: isChangeToday 
                ? AppStrings.alignerChangeToday
                : '$daysUntil ${AppStrings.day}',
            color: isChangeToday ? AppColors.warning : AppColors.primary,
            isHighlighted: isChangeToday,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 500))
              .slideX(begin: 0, end: 0),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
            icon: PhosphorIcons.target(),
            label: AppStrings.complianceRate,
            value: '${state.compliancePercentage.toInt()}%',
            color: AppColors.success,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 600))
              .slideX(begin: 0.1, end: 0),
        ),
      ],
    );
  }
}

/// Info card widget
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isHighlighted;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted 
              ? color.withValues(alpha: 0.5)
              : colorScheme.outlineVariant,
          width: isHighlighted ? 2 : 1,
        ),
        boxShadow: isHighlighted ? [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// History button
class _HistoryButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedButton(
      onTap: () => context.push('/history'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 8),
            Text(
              AppStrings.historyTitle,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 600))
        .slideY(begin: 0.2, end: 0);
  }
}
