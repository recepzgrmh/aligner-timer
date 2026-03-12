import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_button.dart';
import '../providers/onboarding_provider.dart';

/// Onboarding ekranı - 4 adımlı akış
/// 
/// Adımlar:
/// 1. Hoşgeldiniz
/// 2. Günlük hedef
/// 3. Plak planı
/// 4. Tedavi başlangıcı
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLow,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button (step 1+ only)
            _buildSkipButton(context, state, notifier),
            
            // Progress indicator
            _ProgressIndicator(currentStep: state.currentStep),
            const SizedBox(height: 24),

            // Main content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.05, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _buildStepContent(state, notifier),
              ),
            ),

            // Navigation buttons
            _NavigationButtons(
              currentStep: state.currentStep,
              isLoading: state.isLoading,
              onNext: () => _handleNext(context, state, notifier),
              onPrevious: notifier.previousStep,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkipButton(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    if (state.currentStep == 0) {
      return const SizedBox(height: 56);
    }
    return SizedBox(
      height: 56,
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: notifier.completeOnboarding,
          child: const Text(AppStrings.skip),
        ),
      ),
    );
  }

  Widget _buildStepContent(OnboardingState state, OnboardingNotifier notifier) {
    switch (state.currentStep) {
      case 0:
        return const _WelcomeStep(key: ValueKey('welcome'));
      case 1:
        return _TargetStep(
          key: const ValueKey('target'),
          state: state,
          notifier: notifier,
        );
      case 2:
        return _PlanStep(
          key: const ValueKey('plan'),
          state: state,
          notifier: notifier,
        );
      case 3:
        return _DateStep(
          key: const ValueKey('date'),
          state: state,
          notifier: notifier,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _handleNext(
    BuildContext context,
    OnboardingState state,
    OnboardingNotifier notifier,
  ) async {
    if (state.currentStep < 3) {
      notifier.nextStep();
    } else {
      await notifier.completeOnboarding();
      if (context.mounted) {
        context.go('/');
      }
    }
  }
}

/// Progress indicator - 4 segments
class _ProgressIndicator extends StatelessWidget {
  final int currentStep;

  const _ProgressIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= currentStep;
          final isCurrent = index == currentStep;
          
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive 
                    ? colorScheme.primary 
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(2),
                boxShadow: isCurrent ? [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 4,
                    spreadRadius: 0,
                  ),
                ] : null,
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Welcome step - Hero illustration and intro
class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          
          // Hero icon with animation
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              PhosphorIcons.tooth(PhosphorIconsStyle.fill),
              size: 64,
              color: Colors.white,
            ),
          )
              .animate()
              .scale(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
              )
              .fadeIn(),
          
          const SizedBox(height: 48),
          
          // Title
          Text(
            AppStrings.onboardingWelcomeTitle,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200))
              .slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 16),
          
          // Description
          Text(
            AppStrings.onboardingWelcomeDesc,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 350))
              .slideY(begin: 0.2, end: 0),
          
          const Spacer(),
        ],
      ),
    );
  }
}

/// Target step - Daily goal selection
class _TargetStep extends StatelessWidget {
  final OnboardingState state;
  final OnboardingNotifier notifier;

  const _TargetStep({super.key, required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final hours = state.settings.dailyTargetMinutes ~/ 60;
    final minutes = state.settings.dailyTargetMinutes % 60;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // Title
          Text(
            AppStrings.onboardingTargetTitle,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          )
              .animate()
              .fadeIn()
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 8),
          
          // Description
          Text(
            AppStrings.onboardingTargetDesc,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 100))
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 48),
          
          // Time display
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${hours}sa ${minutes}dk',
                style: textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200))
              .scale(begin: const Offset(0.9, 0.9)),
          
          const SizedBox(height: 40),
          
          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colorScheme.primary,
              inactiveTrackColor: colorScheme.surfaceContainerHighest,
              thumbColor: colorScheme.primary,
              overlayColor: colorScheme.primary.withValues(alpha: 0.12),
              trackHeight: 6,
            ),
            child: Slider(
              value: state.settings.dailyTargetMinutes.toDouble(),
              min: 720,
              max: 1440,
              divisions: 24,
              onChanged: (value) {
                notifier.updateDailyTarget(value.toInt());
              },
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 300)),
          
          const SizedBox(height: 32),
          
          // Quick select chips
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TimeChip(
                label: '20 saat',
                isSelected: state.settings.dailyTargetMinutes == 1200,
                onTap: () => notifier.updateDailyTarget(1200),
              ),
              const SizedBox(width: 12),
              _TimeChip(
                label: '22 saat',
                isSelected: state.settings.dailyTargetMinutes == 1320,
                isRecommended: true,
                onTap: () => notifier.updateDailyTarget(1320),
              ),
            ],
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 400))
              .slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Plan step - Days per aligner and current aligner
class _PlanStep extends StatelessWidget {
  final OnboardingState state;
  final OnboardingNotifier notifier;

  const _PlanStep({super.key, required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // Title
          Text(
            AppStrings.onboardingPlanTitle,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          )
              .animate()
              .fadeIn()
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 8),
          
          // Description
          Text(
            AppStrings.onboardingPlanDesc,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 100))
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 40),
          
          // Days per aligner section
          _SectionLabel(label: 'Plak başına gün'),
          const SizedBox(height: 16),
          
          Row(
            children: [7, 10, 14].map((days) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _DayChip(
                  days: days,
                  isSelected: state.settings.daysPerAligner == days,
                  onTap: () => notifier.updateDaysPerAligner(days),
                ),
              );
            }).toList(),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200))
              .slideY(begin: 0.1, end: 0),
          
          const SizedBox(height: 40),
          
          // Current aligner section
          _SectionLabel(label: 'Mevcut plak numarası'),
          const SizedBox(height: 16),
          
          // Aligner counter
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CounterButton(
                  icon: Icons.remove,
                  onTap: state.settings.currentAlignerNumber > 1
                      ? () => notifier.updateCurrentAligner(
                          state.settings.currentAlignerNumber - 1)
                      : null,
                ),
                const SizedBox(width: 40),
                Column(
                  children: [
                    Text(
                      '${state.settings.currentAlignerNumber}',
                      style: textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      'plak',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 40),
                _CounterButton(
                  icon: Icons.add,
                  onTap: () => notifier.updateCurrentAligner(
                      state.settings.currentAlignerNumber + 1),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 300))
              .slideY(begin: 0.1, end: 0),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Date step - Treatment start date
class _DateStep extends StatelessWidget {
  final OnboardingState state;
  final OnboardingNotifier notifier;

  const _DateStep({super.key, required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // Title
          Text(
            AppStrings.onboardingDateTitle,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          )
              .animate()
              .fadeIn()
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 8),
          
          // Description
          Text(
            AppStrings.onboardingDateDesc,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 100))
              .slideX(begin: -0.1, end: 0),
          
          const SizedBox(height: 24),
          
          // Selected date display
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                state.settings.treatmentStartDate.formattedTurkish,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200)),
          
          const SizedBox(height: 24),
          
          // Calendar
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CalendarDatePicker(
                initialDate: state.settings.treatmentStartDate,
                firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
                lastDate: DateTime.now(),
                onDateChanged: (date) {
                  notifier.updateTreatmentStartDate(date);
                },
              ),
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 300))
              .slideY(begin: 0.1, end: 0),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Navigation buttons row
class _NavigationButtons extends StatelessWidget {
  final int currentStep;
  final bool isLoading;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const _NavigationButtons({
    required this.currentStep,
    required this.isLoading,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        children: [
          // Back button
          if (currentStep > 0)
            TextButton.icon(
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text(AppStrings.back),
            )
          else
            const SizedBox(width: 80),
          
          const Spacer(),
          
          // Next/Done button
          AnimatedButton(
            onTap: isLoading ? () {} : onNext,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: isLoading 
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                    : Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentStep < 3 ? AppStrings.next : AppStrings.done,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          currentStep < 3 
                              ? Icons.arrow_forward 
                              : Icons.check,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Time selection chip
class _TimeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isRecommended;
  final VoidCallback onTap;

  const _TimeChip({
    required this.label,
    required this.isSelected,
    this.isRecommended = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primary 
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? colorScheme.primary 
                : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSelected 
                    ? colorScheme.onPrimary 
                    : colorScheme.onSurface,
              ),
            ),
            if (isRecommended) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.successContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Önerilen',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected 
                        ? Colors.white 
                        : AppColors.onSuccessContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Day selection chip
class _DayChip extends StatelessWidget {
  final int days;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayChip({
    required this.days,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedButton(
      onTap: onTap,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primary 
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? colorScheme.primary 
                : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$days',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: isSelected 
                    ? colorScheme.onPrimary 
                    : colorScheme.onSurface,
              ),
            ),
            Text(
              'gün',
              style: TextStyle(
                fontSize: 12,
                color: isSelected 
                    ? colorScheme.onPrimary.withValues(alpha: 0.8)
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section label
class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

/// Counter button (+/-)
class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CounterButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isEnabled = onTap != null;

    return AnimatedButton(
      onTap: onTap ?? () {},
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isEnabled 
              ? colorScheme.primaryContainer 
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isEnabled 
              ? colorScheme.onPrimaryContainer 
              : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
