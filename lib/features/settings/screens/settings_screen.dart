import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../services/notification_service.dart';

import '../../../core/providers/subscription_provider.dart';


final settingsProvider = FutureProvider<UserSettings>((ref) async {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return await localStorage.getSettings();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text(AppStrings.errorLoadData)),
        data: (settings) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Premium Kartı
            _buildPremiumCard(context, ref),
            const SizedBox(height: 24),
            
            // Genel Ayarlar
            Text(
              AppStrings.generalSettings,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: const Text(AppStrings.dailyTargetLabel),
                    subtitle: Text(
                      Duration(minutes: settings.dailyTargetMinutes).formattedLong,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditDailyTarget(context, ref, settings),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.calendar_view_week_outlined),
                    title: const Text(AppStrings.daysPerAlignerLabel),
                    subtitle: Text('${settings.daysPerAligner} gün'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditDaysPerAligner(context, ref, settings),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.looks_one_outlined),
                    title: const Text(AppStrings.currentAlignerLabel),
                    subtitle: Text('Plak #${settings.currentAlignerNumber}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditCurrentAligner(context, ref, settings),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Bildirim Ayarları
            Text(
              AppStrings.notificationSettings,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: const Text('Bildirimleri Etkinleştir'),
                    value: settings.notificationsEnabled,
                    onChanged: (value) => _toggleNotifications(context, ref, settings, value),
                  ),
                  if (settings.notificationsEnabled) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.wb_sunny_outlined),
                      title: const Text(AppStrings.morningReminderLabel),
                      subtitle: Text(
                        '${settings.morningReminderHour.toString().padLeft(2, '0')}:${settings.morningReminderMinute.toString().padLeft(2, '0')}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showEditReminderTime(
                        context,
                        ref,
                        settings,
                        isMorning: true,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.nights_stay_outlined),
                      title: const Text(AppStrings.eveningReminderLabel),
                      subtitle: Text(
                        '${settings.eveningReminderHour.toString().padLeft(2, '0')}:${settings.eveningReminderMinute.toString().padLeft(2, '0')}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showEditReminderTime(
                        context,
                        ref,
                        settings,
                        isMorning: false,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Veri Ayarları
            Text(
              AppStrings.dataSettings,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  AppStrings.resetData,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                onTap: () => _showResetDataDialog(context, ref),
              ),
            ),
            const SizedBox(height: 32),
            
            // Versiyon
            Center(
              child: Text(
                'Aligner Timer v1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, WidgetRef ref) {
    final isPremiumAsync = ref.watch(isPremiumProvider);
    
    return isPremiumAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, _) => const SizedBox.shrink(),
      data: (isPremium) {
        if (isPremium) {
          return Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.premiumActive,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tüm premium özellikler aktif',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        
        return Card(
          child: InkWell(
            onTap: () => context.push('/premium'),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.goPremium,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Daha fazla özellik için Premium\'a geçin',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveSettings(WidgetRef ref, UserSettings settings) async {
    final localStorage = ref.read(localStorageRepositoryProvider);
    await localStorage.saveSettings(settings);
    ref.invalidate(settingsProvider);
  }

  void _showEditDailyTarget(BuildContext context, WidgetRef ref, UserSettings settings) {
    final options = [720, 960, 1200, 1320, 1440]; // 12, 16, 20, 22, 24 saat
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppStrings.editTarget,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...options.map((minutes) {
              final hours = minutes ~/ 60;
              return ListTile(
                title: Text('$hours saat'),
                trailing: settings.dailyTargetMinutes == minutes
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  final newSettings = UserSettings(
                    dailyTargetMinutes: minutes,
                    daysPerAligner: settings.daysPerAligner,
                    currentAlignerNumber: settings.currentAlignerNumber,
                    treatmentStartDate: settings.treatmentStartDate,
                    morningReminderHour: settings.morningReminderHour,
                    morningReminderMinute: settings.morningReminderMinute,
                    eveningReminderHour: settings.eveningReminderHour,
                    eveningReminderMinute: settings.eveningReminderMinute,
                    notificationsEnabled: settings.notificationsEnabled,
                    onboardingCompleted: settings.onboardingCompleted,
                  );
                  _saveSettings(ref, newSettings);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showEditDaysPerAligner(BuildContext context, WidgetRef ref, UserSettings settings) {
    final options = [7, 10, 14];
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppStrings.editDaysPerAligner,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...options.map((days) {
              return ListTile(
                title: Text('$days gün'),
                trailing: settings.daysPerAligner == days
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  final newSettings = UserSettings(
                    dailyTargetMinutes: settings.dailyTargetMinutes,
                    daysPerAligner: days,
                    currentAlignerNumber: settings.currentAlignerNumber,
                    treatmentStartDate: settings.treatmentStartDate,
                    morningReminderHour: settings.morningReminderHour,
                    morningReminderMinute: settings.morningReminderMinute,
                    eveningReminderHour: settings.eveningReminderHour,
                    eveningReminderMinute: settings.eveningReminderMinute,
                    notificationsEnabled: settings.notificationsEnabled,
                    onboardingCompleted: settings.onboardingCompleted,
                  );
                  _saveSettings(ref, newSettings);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showEditCurrentAligner(BuildContext context, WidgetRef ref, UserSettings settings) {
    showDialog(
      context: context,
      builder: (context) {
        int currentValue = settings.currentAlignerNumber;
        return AlertDialog(
          title: const Text(AppStrings.currentAlignerLabel),
          content: StatefulBuilder(
            builder: (context, setState) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: currentValue > 1
                      ? () => setState(() => currentValue--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                const SizedBox(width: 24),
                Text(
                  '$currentValue',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(width: 24),
                IconButton(
                  onPressed: () => setState(() => currentValue++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final newSettings = UserSettings(
                  dailyTargetMinutes: settings.dailyTargetMinutes,
                  daysPerAligner: settings.daysPerAligner,
                  currentAlignerNumber: currentValue,
                  treatmentStartDate: settings.treatmentStartDate,
                  morningReminderHour: settings.morningReminderHour,
                  morningReminderMinute: settings.morningReminderMinute,
                  eveningReminderHour: settings.eveningReminderHour,
                  eveningReminderMinute: settings.eveningReminderMinute,
                  notificationsEnabled: settings.notificationsEnabled,
                  onboardingCompleted: settings.onboardingCompleted,
                );
                _saveSettings(ref, newSettings);
                Navigator.pop(context);
              },
              child: const Text(AppStrings.save),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleNotifications(
    BuildContext context,
    WidgetRef ref,
    UserSettings settings,
    bool enabled,
  ) async {
    if (enabled) {
      final notificationService = NotificationService();
      final granted = await notificationService.requestPermissions();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bildirim izni verilmedi')),
          );
        }
        return;
      }
    }
    
    final newSettings = UserSettings(
      dailyTargetMinutes: settings.dailyTargetMinutes,
      daysPerAligner: settings.daysPerAligner,
      currentAlignerNumber: settings.currentAlignerNumber,
      treatmentStartDate: settings.treatmentStartDate,
      morningReminderHour: settings.morningReminderHour,
      morningReminderMinute: settings.morningReminderMinute,
      eveningReminderHour: settings.eveningReminderHour,
      eveningReminderMinute: settings.eveningReminderMinute,
      notificationsEnabled: enabled,
      onboardingCompleted: settings.onboardingCompleted,
    );
    
    await _saveSettings(ref, newSettings);
    
    // Bildirimleri güncelle
    final notificationService = NotificationService();
    if (enabled) {
      await notificationService.scheduleDailyReminder(
        id: 1,
        title: 'Aligner Timer',
        body: 'Plaklarınızı takmayı unutmayın!',
        hour: settings.morningReminderHour,
        minute: settings.morningReminderMinute,
      );
      await notificationService.scheduleDailyReminder(
        id: 2,
        title: 'Aligner Timer',
        body: 'Bugünkü hedefinizi tamamladınız mı?',
        hour: settings.eveningReminderHour,
        minute: settings.eveningReminderMinute,
      );
    } else {
      await notificationService.cancelAll();
    }
  }

  void _showEditReminderTime(
    BuildContext context,
    WidgetRef ref,
    UserSettings settings, {
    required bool isMorning,
  }) async {
    final hour = isMorning ? settings.morningReminderHour : settings.eveningReminderHour;
    final minute = isMorning ? settings.morningReminderMinute : settings.eveningReminderMinute;
    
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    
    if (time != null) {
      final newSettings = UserSettings(
        dailyTargetMinutes: settings.dailyTargetMinutes,
        daysPerAligner: settings.daysPerAligner,
        currentAlignerNumber: settings.currentAlignerNumber,
        treatmentStartDate: settings.treatmentStartDate,
        morningReminderHour: isMorning ? time.hour : settings.morningReminderHour,
        morningReminderMinute: isMorning ? time.minute : settings.morningReminderMinute,
        eveningReminderHour: !isMorning ? time.hour : settings.eveningReminderHour,
        eveningReminderMinute: !isMorning ? time.minute : settings.eveningReminderMinute,
        notificationsEnabled: settings.notificationsEnabled,
        onboardingCompleted: settings.onboardingCompleted,
      );
      
      await _saveSettings(ref, newSettings);
      
      // Bildirimleri güncelle
      if (settings.notificationsEnabled) {
        final notificationService = NotificationService();
        await notificationService.scheduleDailyReminder(
          id: isMorning ? 1 : 2,
          title: 'Aligner Timer',
          body: isMorning ? 'Plaklarınızı takmayı unutmayın!' : 'Bugünkü hedefinizi tamamladınız mı?',
          hour: time.hour,
          minute: time.minute,
        );
      }
    }
  }

  void _showResetDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.resetData),
        content: const Text(AppStrings.resetDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final localStorage = ref.read(localStorageRepositoryProvider);
              await localStorage.resetAllData();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.resetDataSuccess)),
                );
                // Onboarding'a yönlendir
                context.go('/onboarding');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text(AppStrings.resetData),
          ),
        ],
      ),
    );
  }
}
