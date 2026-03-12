import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../core/constants/strings.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../services/subscription/mock_subscription_service.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremiumAsync = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.premiumTitle),
      ),
      body: isPremiumAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text(AppStrings.errorGeneric)),
        data: (isPremium) {
          if (isPremium) {
            return _buildPremiumActiveView(context, ref);
          }
          return _buildPremiumUpsellView(context, ref);
        },
      ),
    );
  }

  Widget _buildPremiumActiveView(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.workspace_premium,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.premiumActive,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tüm premium özelliklerin keyfini çıkarıyorsunuz!',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Demo: Premium'u kapat
            Card(
              child: ListTile(
                leading: const Icon(Icons.toggle_off_outlined),
                title: const Text(AppStrings.premiumDemo),
                trailing: Switch(
                  value: true,
                  onChanged: (_) async {
                    await ref.read(subscriptionServiceProvider).deactivatePremium();
                    ref.invalidate(isPremiumProvider);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumUpsellView(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.premiumTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.premiumSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Özellikler
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Premium Özellikler',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem(
                    context,
                    icon: Icons.calendar_month_outlined,
                    text: AppStrings.premiumFeature1,
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.bar_chart_outlined,
                    text: AppStrings.premiumFeature2,
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.widgets_outlined,
                    text: AppStrings.premiumFeature3,
                    isComingSoon: true,
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.cloud_sync_outlined,
                    text: AppStrings.premiumFeature4,
                    isComingSoon: true,
                  ),
                  _buildFeatureItem(
                    context,
                    icon: Icons.event_note_outlined,
                    text: AppStrings.premiumFeature5,
                    isComingSoon: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Fiyatlandırma
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Aylık
                  _buildPriceOption(
                    context,
                    title: AppStrings.premiumMonthly,
                    price: AppStrings.premiumMonthlyPrice,
                    isSelected: false,
                    onTap: () {},
                  ),
                  const Divider(height: 24),
                  
                  // Yıllık (önerilen)
                  Stack(
                    children: [
                      _buildPriceOption(
                        context,
                        title: AppStrings.premiumYearly,
                        price: AppStrings.premiumYearlyPrice,
                        isSelected: true,
                        isRecommended: true,
                        onTap: () {},
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppStrings.premiumBestValue,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // CTA Butonu
          ElevatedButton(
            onPressed: () async {
              // Demo: Premium'u aktifleştir
              await ref.read(subscriptionServiceProvider).activatePremium(
                duration: const Duration(days: 30),
                type: 'monthly',
              );
              ref.invalidate(isPremiumProvider);
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              AppStrings.premiumCta,
              style: TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          
          // Demo toggle
          Card(
            child: ListTile(
              leading: const Icon(Icons.toggle_off_outlined),
              title: const Text(AppStrings.premiumDemo),
              trailing: Switch(
                value: false,
                onChanged: (_) async {
                  await ref.read(subscriptionServiceProvider).activatePremium(
                    duration: const Duration(days: 30),
                  );
                  ref.invalidate(isPremiumProvider);
                },
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // Yasal metin
          Text(
            'Abonelik otomatik olarak yenilenir. İstediğiniz zaman Ayarlar\'dan iptal edebilirsiniz.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    bool isComingSoon = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (isComingSoon)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Yakında',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceOption(
    BuildContext context, {
    required String title,
    required String price,
    required bool isSelected,
    bool isRecommended = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withAlpha(13)
              : null,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isRecommended)
                    Text(
                      AppStrings.premiumSave,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              price,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
