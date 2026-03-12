import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';
import '../providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // İlerleme göstergesi
              LinearProgressIndicator(
                value: (state.currentStep + 1) / 6,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 32),
              
              // Adım içeriği
              Expanded(
                child: _buildStepContent(context, state, notifier),
              ),
              
              // Navigasyon butonları
              _buildNavigationButtons(context, state, notifier),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    switch (state.currentStep) {
      case 0:
        return _buildWelcomeStep(context);
      case 1:
        return _buildDailyTargetStep(context, state, notifier);
      case 2:
        return _buildDaysPerAlignerStep(context, state, notifier);
      case 3:
        return _buildCurrentAlignerStep(context, state, notifier);
      case 4:
        return _buildStartDateStep(context, state, notifier);
      case 5:
        return _buildRemindersStep(context, state, notifier);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWelcomeStep(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 100,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 32),
        Text(
          AppStrings.onboardingTitle1,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          AppStrings.onboardingDesc1,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDailyTargetStep(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    final hours = state.settings.dailyTargetMinutes ~/ 60;
    final minutes = state.settings.dailyTargetMinutes % 60;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.onboardingTitle2,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.onboardingDesc2,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 48),
        Text(
          '${hours}sa ${minutes}dk',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 32),
        Slider(
          value: state.settings.dailyTargetMinutes.toDouble(),
          min: 720, // 12 saat
          max: 1440, // 24 saat
          divisions: 24,
          label: '${hours}sa ${minutes}dk',
          onChanged: (value) {
            notifier.updateDailyTarget(value.toInt());
          },
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('20 saat'),
              selected: state.settings.dailyTargetMinutes == 1200,
              onSelected: (_) => notifier.updateDailyTarget(1200),
            ),
            ChoiceChip(
              label: const Text('22 saat'),
              selected: state.settings.dailyTargetMinutes == 1320,
              onSelected: (_) => notifier.updateDailyTarget(1320),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDaysPerAlignerStep(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    final options = [7, 10, 14];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.onboardingTitle3,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.onboardingDesc3,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 48),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: options.map((days) {
            return ChoiceChip(
              label: Text('$days gün'),
              selected: state.settings.daysPerAligner == days,
              onSelected: (_) => notifier.updateDaysPerAligner(days),
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCurrentAlignerStep(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.onboardingTitle4,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.onboardingDesc4,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 48),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: state.settings.currentAlignerNumber > 1
                  ? () => notifier.updateCurrentAligner(state.settings.currentAlignerNumber - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
              iconSize: 40,
            ),
            const SizedBox(width: 32),
            Text(
              state.settings.currentAlignerNumber.toString(),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 32),
            IconButton(
              onPressed: () => notifier.updateCurrentAligner(state.settings.currentAlignerNumber + 1),
              icon: const Icon(Icons.add_circle_outline),
              iconSize: 40,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStartDateStep(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.onboardingTitle5,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.onboardingDesc5,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 48),
        Card(
          child: CalendarDatePicker(
            initialDate: state.settings.treatmentStartDate,
            firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
            lastDate: DateTime.now(),
            onDateChanged: (date) {
              notifier.updateTreatmentStartDate(date);
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          state.settings.treatmentStartDate.formattedTurkish,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

  Widget _buildRemindersStep(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.onboardingTitle6,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.onboardingDesc6,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        _buildTimePickerTile(
          context,
          label: AppStrings.morningReminderLabel,
          hour: state.settings.morningReminderHour,
          minute: state.settings.morningReminderMinute,
          onChanged: (hour, minute) => notifier.updateMorningReminder(hour, minute),
        ),
        const SizedBox(height: 16),
        _buildTimePickerTile(
          context,
          label: AppStrings.eveningReminderLabel,
          hour: state.settings.eveningReminderHour,
          minute: state.settings.eveningReminderMinute,
          onChanged: (hour, minute) => notifier.updateEveningReminder(hour, minute),
        ),
      ],
    );
  }

  Widget _buildTimePickerTile(
    BuildContext context, {
    required String label,
    required int hour,
    required int minute,
    required void Function(int hour, int minute) onChanged,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text('${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}'),
      trailing: const Icon(Icons.access_time),
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: hour, minute: minute),
        );
        if (time != null) {
          onChanged(time.hour, time.minute);
        }
      },
    );
  }

  Widget _buildNavigationButtons(BuildContext context, OnboardingState state, OnboardingNotifier notifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (state.currentStep > 0)
          TextButton(
            onPressed: notifier.previousStep,
            child: const Text(AppStrings.back),
          )
        else
          const SizedBox.shrink(),
        
        ElevatedButton(
          onPressed: state.isLoading
              ? null
              : () async {
                  if (state.currentStep < 5) {
                    notifier.nextStep();
                  } else {
                    await notifier.completeOnboarding();
                    if (context.mounted) {
                      context.go('/');
                    }
                  }
                },
          child: state.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(state.currentStep < 5 ? AppStrings.next : AppStrings.done),
        ),
      ],
    );
  }
}
