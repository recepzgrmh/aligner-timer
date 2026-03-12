import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/user_settings.dart';
import '../../../data/repositories/local_storage_repository.dart';
import '../../../services/notification_scheduler.dart';
import '../../../services/notification_service.dart';

/// Ayarlar ekranı
final settingsProvider = FutureProvider<UserSettings>((ref) async {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return await localStorage.getSettings();
});

/// Settings notifier for updating settings
final settingsNotifierProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<UserSettings>>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return SettingsNotifier(localStorage);
});

class SettingsNotifier extends StateNotifier<AsyncValue<UserSettings>> {
  final LocalStorageRepository _localStorage;
  final NotificationScheduler _notificationScheduler = NotificationScheduler(NotificationService());

  SettingsNotifier(this._localStorage) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _localStorage.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    try {
      await _localStorage.saveSettings(newSettings);
      
      // Reschedule notifications if enabled
      if (newSettings.notificationsEnabled) {
        await _notificationScheduler.scheduleAllReminders(newSettings);
      } else {
        await _notificationScheduler.cancelAllReminders();
      }
      
      state = AsyncValue.data(newSettings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> resetOnboarding() async {
    try {
      final current = await _localStorage.getSettings();
      final updated = current.copyWith(onboardingCompleted: false);
      await _localStorage.saveSettings(updated);
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> resetAllData() async {
    try {
      await _localStorage.resetAllData();
      final defaultSettings = UserSettings.defaultSettings();
      state = AsyncValue.data(defaultSettings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
      ),
      body: settingsAsync.when(
        loading: () => const _LoadingView(),
        error: (err, stack) => const _ErrorView(),
        data: (settings) => _SettingsContent(settings: settings),
      ),
    );
  }
}

/// Yükleme durumu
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
          Text('Ayarlar yükleniyor...'),
        ],
      ),
    );
  }
}

/// Hata durumu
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
          const Text(AppStrings.errorLoadData),
        ],
      ),
    );
  }
}

/// Ayarlar içerik görünümü
class _SettingsContent extends StatelessWidget {
  final UserSettings settings;

  const _SettingsContent({required this.settings});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Kartı
                    const _PremiumCardSection(),
                    const SizedBox(height: 24),

                    // Genel Ayarlar
                    _SettingsSectionTitle(
                      title: AppStrings.generalSettings,
                      delay: const Duration(milliseconds: 100),
                    ),
                    const SizedBox(height: 8),
                    _GeneralSettingsCard(settings: settings),
                    const SizedBox(height: 24),

                    // Bildirim Ayarları
                    _SettingsSectionTitle(
                      title: AppStrings.notificationSettings,
                      delay: const Duration(milliseconds: 300),
                    ),
                    const SizedBox(height: 8),
                    _NotificationSettingsCard(settings: settings),
                    const SizedBox(height: 24),

                    // Veri Ayarları
                    _SettingsSectionTitle(
                      title: AppStrings.dataSettings,
                      delay: const Duration(milliseconds: 500),
                    ),
                    const SizedBox(height: 8),
                    _DataSettingsCard(settings: settings),
                    const SizedBox(height: 32),

                    // Yasal Uyarı
                    const _DisclaimerSection(),
                    const SizedBox(height: 16),

                    // Versiyon
                    const _VersionSection(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Ayarlar bölümü başlığı
class _SettingsSectionTitle extends StatelessWidget {
  final String title;
  final Duration delay;

  const _SettingsSectionTitle({required this.title, required this.delay});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colorScheme.primary,
        letterSpacing: 0.5,
      ),
    )
        .animate()
        .fadeIn(delay: delay);
  }
}

/// Premium kart bölümü
class _PremiumCardSection extends ConsumerWidget {
  const _PremiumCardSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremiumAsync = ref.watch(isPremiumProvider);

    return isPremiumAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, stack) => const SizedBox.shrink(),
      data: (isPremium) => isPremium
          ? const _PremiumActiveCard()
          : const _PremiumUpsellCard(),
    );
  }
}

/// Premium aktif kartı
class _PremiumActiveCard extends StatelessWidget {
  const _PremiumActiveCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Premium aktif',
      child: Card(
        color: colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                PhosphorIcons.crown(PhosphorIconsStyle.fill),
                color: colorScheme.primary,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.premiumActive,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tüm premium özellikler aktif',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onPrimaryContainer
                            .withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 400))
        .slideY(begin: 0.1, end: 0);
  }
}

/// Premium upsell kartı
class _PremiumUpsellCard extends StatelessWidget {
  const _PremiumUpsellCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: 'Premium özellikleri keşfet',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/premium'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  PhosphorIcons.crown(PhosphorIconsStyle.bold),
                  color: colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.goPremium,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Daha fazla özellik için Premium\'a geçin',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant,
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
      ),
    )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 400))
        .slideY(begin: 0.1, end: 0);
  }
}

/// Genel ayarlar kartı
class _GeneralSettingsCard extends ConsumerWidget {
  final UserSettings settings;

  const _GeneralSettingsCard({required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          _SettingsListTile(
            icon: Icons.timer_outlined,
            title: AppStrings.dailyTargetLabel,
            subtitle: Duration(minutes: settings.dailyTargetMinutes).formattedLong,
            onTap: () => _showEditDailyTarget(context, ref, settings),
          ),
          const Divider(height: 1, indent: 56),
          _SettingsListTile(
            icon: Icons.calendar_view_week_outlined,
            title: AppStrings.daysPerAlignerLabel,
            subtitle: '${settings.daysPerAligner} gün',
            onTap: () => _showEditDaysPerAligner(context, ref, settings),
          ),
          const Divider(height: 1, indent: 56),
          _SettingsListTile(
            icon: Icons.looks_one_outlined,
            title: AppStrings.currentAlignerLabel,
            subtitle: 'Plak #${settings.currentAlignerNumber}',
            onTap: () => _showEditCurrentAligner(context, ref, settings),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 200))
        .slideX(begin: 0.05, end: 0);
  }

  void _showEditDailyTarget(BuildContext context, WidgetRef ref, UserSettings settings) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _DailyTargetBottomSheet(
        settings: settings,
        onSave: (minutes) {
          final updated = settings.copyWith(dailyTargetMinutes: minutes);
          ref.read(settingsNotifierProvider.notifier).updateSettings(updated);
        },
      ),
    );
  }

  void _showEditDaysPerAligner(BuildContext context, WidgetRef ref, UserSettings settings) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _DaysPerAlignerBottomSheet(
        settings: settings,
        onSave: (days) {
          final updated = settings.copyWith(daysPerAligner: days);
          ref.read(settingsNotifierProvider.notifier).updateSettings(updated);
        },
      ),
    );
  }

  void _showEditCurrentAligner(BuildContext context, WidgetRef ref, UserSettings settings) {
    showDialog(
      context: context,
      builder: (context) => _CurrentAlignerDialog(
        settings: settings,
        onSave: (number) {
          final updated = settings.copyWith(currentAlignerNumber: number);
          ref.read(settingsNotifierProvider.notifier).updateSettings(updated);
        },
      ),
    );
  }
}

/// Bildirim ayarları kartı
class _NotificationSettingsCard extends ConsumerStatefulWidget {
  final UserSettings settings;

  const _NotificationSettingsCard({required this.settings});

  @override
  ConsumerState<_NotificationSettingsCard> createState() => _NotificationSettingsCardState();
}

class _NotificationSettingsCardState extends ConsumerState<_NotificationSettingsCard> {
  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Bildirimleri Etkinleştir'),
            subtitle: const Text('Günlük hatırlatmalar alın'),
            value: settings.notificationsEnabled,
            onChanged: (value) => _toggleNotifications(value),
          ),
          if (settings.notificationsEnabled) ...[
            const Divider(height: 1),
            _SettingsListTile(
              icon: Icons.wb_sunny_outlined,
              title: AppStrings.morningReminderLabel,
              subtitle: settings.morningReminderTimeFormatted,
              onTap: () => _showEditReminderTime(context, isMorning: true),
            ),
            const Divider(height: 1, indent: 56),
            _SettingsListTile(
              icon: Icons.nights_stay_outlined,
              title: AppStrings.eveningReminderLabel,
              subtitle: settings.eveningReminderTimeFormatted,
              onTap: () => _showEditReminderTime(context, isMorning: false),
            ),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 400))
        .slideX(begin: 0.05, end: 0);
  }

  Future<void> _toggleNotifications(bool enabled) async {
    final updated = widget.settings.copyWith(notificationsEnabled: enabled);
    await ref.read(settingsNotifierProvider.notifier).updateSettings(updated);
  }

  void _showEditReminderTime(BuildContext context, {required bool isMorning}) {
    final currentHour = isMorning 
        ? widget.settings.morningReminderHour 
        : widget.settings.eveningReminderHour;
    final currentMinute = isMorning 
        ? widget.settings.morningReminderMinute 
        : widget.settings.eveningReminderMinute;

    showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
    ).then((time) {
      if (time != null) {
        final updated = widget.settings.copyWith(
          morningReminderHour: isMorning ? time.hour : widget.settings.morningReminderHour,
          morningReminderMinute: isMorning ? time.minute : widget.settings.morningReminderMinute,
          eveningReminderHour: !isMorning ? time.hour : widget.settings.eveningReminderHour,
          eveningReminderMinute: !isMorning ? time.minute : widget.settings.eveningReminderMinute,
        );
        ref.read(settingsNotifierProvider.notifier).updateSettings(updated);
      }
    });
  }
}

/// Veri ayarları kartı
class _DataSettingsCard extends ConsumerWidget {
  final UserSettings settings;

  const _DataSettingsCard({required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          _SettingsListTile(
            icon: Icons.replay_outlined,
            iconColor: Theme.of(context).colorScheme.primary,
            title: 'Onboarding\'i Yeniden Göster',
            subtitle: 'Başlangıç ayarlarını yeniden yapın',
            onTap: () => _resetOnboarding(context, ref),
          ),
          const Divider(height: 1, indent: 56),
          _SettingsListTile(
            icon: Icons.delete_outline,
            iconColor: AppColors.error,
            title: AppStrings.resetData,
            titleColor: AppColors.error,
            subtitle: 'Tüm verileri sil ve sıfırla',
            onTap: () => _showResetDataDialog(context, ref),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 600))
        .slideX(begin: 0.05, end: 0);
  }

  void _resetOnboarding(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Onboarding\'i Sıfırla'),
        content: const Text('Başlangıç ayarlarını yeniden yapılandırmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(settingsNotifierProvider.notifier).resetOnboarding();
              if (context.mounted) {
                Navigator.pop(context);
                context.go('/onboarding');
              }
            },
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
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
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(settingsNotifierProvider.notifier).resetAllData();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.resetDataSuccess)),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }
}

/// Ayarlar list tile
class _SettingsListTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final Color? titleColor;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsListTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.titleColor,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: title,
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? colorScheme.onSurfaceVariant),
        title: Text(
          title,
          style: TextStyle(
            color: titleColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Yasal uyarı bölümü
class _DisclaimerSection extends StatelessWidget {
  const _DisclaimerSection();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          AppStrings.medicalDisclaimer,
          style: TextStyle(
            fontSize: 11,
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Versiyon bölümü
class _VersionSection extends StatelessWidget {
  const _VersionSection();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Text(
        'Aligner Timer v1.0.0',
        style: TextStyle(
          fontSize: 12,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// Bottom Sheet ve Dialog widget'ları

class _DailyTargetBottomSheet extends StatefulWidget {
  final UserSettings settings;
  final Function(int) onSave;

  const _DailyTargetBottomSheet({required this.settings, required this.onSave});

  @override
  State<_DailyTargetBottomSheet> createState() => _DailyTargetBottomSheetState();
}

class _DailyTargetBottomSheetState extends State<_DailyTargetBottomSheet> {
  late int _selectedMinutes;

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.settings.dailyTargetMinutes;
  }

  @override
  Widget build(BuildContext context) {
    final presetDurations = [720, 960, 1200, 1320, 1440]; // 12, 16, 20, 22, 24 hours

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Günlük Hedef',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Günde ${_selectedMinutes ~/ 60} saat ${_selectedMinutes % 60} dakika',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: _selectedMinutes.toDouble(),
              min: 360,
              max: 1440,
              divisions: 24,
              label: '${_selectedMinutes ~/ 60} saat',
              onChanged: (value) {
                setState(() {
                  _selectedMinutes = (value / 30).round() * 30; // Round to 30 min
                });
              },
            ),
            Wrap(
              spacing: 8,
              children: presetDurations.map((minutes) {
                return ChoiceChip(
                  label: Text('${minutes ~/ 60} sa'),
                  selected: _selectedMinutes == minutes,
                  onSelected: (_) {
                    setState(() {
                      _selectedMinutes = minutes;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onSave(_selectedMinutes);
                  Navigator.pop(context);
                },
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaysPerAlignerBottomSheet extends StatefulWidget {
  final UserSettings settings;
  final Function(int) onSave;

  const _DaysPerAlignerBottomSheet({required this.settings, required this.onSave});

  @override
  State<_DaysPerAlignerBottomSheet> createState() => _DaysPerAlignerBottomSheetState();
}

class _DaysPerAlignerBottomSheetState extends State<_DaysPerAlignerBottomSheet> {
  late int _selectedDays;

  @override
  void initState() {
    super.initState();
    _selectedDays = widget.settings.daysPerAligner;
  }

  @override
  Widget build(BuildContext context) {
    final presetDays = [7, 10, 14, 21];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Plak Değiştirme Süresi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Her plak $_selectedDays gün kullanılacak',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: presetDays.map((days) {
                return ChoiceChip(
                  label: Text('$days gün'),
                  selected: _selectedDays == days,
                  onSelected: (_) {
                    setState(() {
                      _selectedDays = days;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onSave(_selectedDays);
                  Navigator.pop(context);
                },
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentAlignerDialog extends StatefulWidget {
  final UserSettings settings;
  final Function(int) onSave;

  const _CurrentAlignerDialog({required this.settings, required this.onSave});

  @override
  State<_CurrentAlignerDialog> createState() => _CurrentAlignerDialogState();
}

class _CurrentAlignerDialogState extends State<_CurrentAlignerDialog> {
  late int _selectedNumber;

  @override
  void initState() {
    super.initState();
    _selectedNumber = widget.settings.currentAlignerNumber;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mevcut Plak'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Plak #$_selectedNumber'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _selectedNumber > 1
                    ? () => setState(() => _selectedNumber--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_selectedNumber',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _selectedNumber++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: () {
            widget.onSave(_selectedNumber);
            Navigator.pop(context);
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
