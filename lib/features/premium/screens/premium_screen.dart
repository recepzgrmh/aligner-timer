import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants/strings.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_button.dart';
import '../../../services/subscription/mock_subscription_service.dart';

/// Premium ekranı - Paywall ve aktif durum
/// 
/// İki durum:
/// 1. Premium aktif değil - Upsell görünümü
/// 2. Premium aktif - Teşekkür görünümü
class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremiumAsync = ref.watch(isPremiumProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      appBar: AppBar(
        title: const Text(AppStrings.premiumTitle),
        centerTitle: true,
      ),
      body: isPremiumAsync.when(
        loading: () => const _LoadingView(),
        error: (err, stack) => const _ErrorView(),
        data: (isPremium) => isPremium
            ? const _PremiumActiveView()
            : const _PremiumUpsellView(),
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
      child: CircularProgressIndicator(),
    );
  }
}

/// Error state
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

/// Premium aktif görünümü
class _PremiumActiveView extends StatelessWidget {
  const _PremiumActiveView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            children: [
              const SizedBox(height: 24),
              
              // Success icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.successContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIcons.crown(PhosphorIconsStyle.fill),
                  size: 48,
                  color: AppColors.success,
                ),
              )
                  .animate()
                  .scale(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutBack,
                  ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                AppStrings.premiumActive,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              // Subtitle
              Text(
                'Tüm premium özellikler aktif. Takibinizi bir üst seviyeye taşıyın.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Features list
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature1,
                      isActive: true,
                    ),
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature2,
                      isActive: true,
                    ),
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature3,
                      isActive: true,
                    ),
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature4,
                      isActive: true,
                    ),
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature5,
                      isActive: true,
                    ),
                    _FeatureRow(
                      icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      text: AppStrings.premiumFeature6,
                      isActive: true,
                    ),
                  ]
                      .animate(interval: const Duration(milliseconds: 50))
                      .fadeIn()
                      .slideX(),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Manage subscription button (hook for future)
              _TextButton(
                text: AppStrings.premiumManage,
                onTap: () {
                  // TODO: Implement subscription management
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Abonelik yönetimi yakında geliyor'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Premium upsell görünümü
class _PremiumUpsellView extends StatefulWidget {
  const _PremiumUpsellView();

  @override
  State<_PremiumUpsellView> createState() => _PremiumUpsellViewState();
}

class _PremiumUpsellViewState extends State<_PremiumUpsellView> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const _HeaderSection(),
              const SizedBox(height: 32),

              // Features
              const _FeaturesSection(),
              const SizedBox(height: 32),

              // Plan selection
              _PlanSelection(
                isYearly: _isYearly,
                onToggle: (value) => setState(() => _isYearly = value),
              ),
              const SizedBox(height: 24),

              // CTA Button
              _SubscribeButton(isYearly: _isYearly),
              const SizedBox(height: 16),

              // Cancel note
              const _CancelAnytimeText(),
              const SizedBox(height: 24),

              // Restore purchases
              _TextButton(
                text: AppStrings.premiumRestore,
                onTap: () {
                  // TODO: Implement restore purchases
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Satın alma geri yükleme yakında geliyor'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Header section with icon and title
class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              PhosphorIcons.crown(PhosphorIconsStyle.fill),
              size: 36,
              color: Colors.white,
            ),
          )
              .animate()
              .scale(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
              ),
          const SizedBox(height: 20),
          Text(
            AppStrings.premiumTitle,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 100))
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: 8),
          Text(
            AppStrings.premiumSubtitle,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200))
              .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }
}

/// Features list section
class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    final features = [
      (PhosphorIcons.calendarCheck(), AppStrings.premiumFeature1),
      (PhosphorIcons.chartLineUp(), AppStrings.premiumFeature2),
      (PhosphorIcons.bellRinging(), AppStrings.premiumFeature3),
      (PhosphorIcons.infinity(), AppStrings.premiumFeature4),
      (PhosphorIcons.fileArrowUp(), AppStrings.premiumFeature5),
      (PhosphorIcons.stack(), AppStrings.premiumFeature6),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Premium ile neler var?',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...features.map((feature) => _FeatureRow(
            icon: feature.$1,
            text: feature.$2,
            isActive: false,
          )),
        ]
            .animate(interval: const Duration(milliseconds: 30))
            .fadeIn()
            .slideX(),
      ),
    );
  }
}

/// Feature row widget
class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isActive;

  const _FeatureRow({
    required this.icon,
    required this.text,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.success : colorScheme.primary,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          if (isActive)
            Icon(
              PhosphorIcons.check(),
              color: AppColors.success,
              size: 18,
            ),
        ],
      ),
    );
  }
}

/// Plan selection cards
class _PlanSelection extends StatelessWidget {
  final bool isYearly;
  final ValueChanged<bool> onToggle;

  const _PlanSelection({
    required this.isYearly,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Yearly plan (emphasized)
        AnimatedButton(
          onTap: () => onToggle(true),
          child: _PlanCard(
            title: AppStrings.premiumYearly,
            price: '₺199,99',
            period: '/yıl',
            badge: AppStrings.premiumBestValue,
            badgeColor: AppColors.secondary,
            isSelected: isYearly,
            savings: AppStrings.premiumSave,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 300))
            .slideY(begin: 0.1, end: 0),
        
        const SizedBox(height: 12),
        
        // Monthly plan
        AnimatedButton(
          onTap: () => onToggle(false),
          child: _PlanCard(
            title: AppStrings.premiumMonthly,
            price: '₺29,99',
            period: '/ay',
            isSelected: !isYearly,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 400))
            .slideY(begin: 0.1, end: 0),
      ],
    );
  }
}

/// Plan card widget
class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? badge;
  final Color? badgeColor;
  final bool isSelected;
  final String? savings;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    this.badge,
    this.badgeColor,
    required this.isSelected,
    this.savings,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isSelected 
            ? colorScheme.primaryContainer 
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
              ? colorScheme.primary 
              : colorScheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected ? [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: Row(
        children: [
          // Selection indicator
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected 
                  ? colorScheme.primary 
                  : Colors.transparent,
              border: Border.all(
                color: isSelected 
                    ? colorScheme.primary 
                    : colorScheme.outline,
                width: 2,
              ),
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          
          // Plan info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor ?? AppColors.secondary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (savings != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    savings!,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.8)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface,
                ),
              ),
              Text(
                period,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                          .withValues(alpha: 0.7)
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Subscribe button
class _SubscribeButton extends ConsumerWidget {
  final bool isYearly;

  const _SubscribeButton({required this.isYearly});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedButton(
      onTap: () async {
        await ref.read(subscriptionServiceProvider).activatePremium(
          duration: Duration(days: isYearly ? 365 : 30),
          type: isYearly ? 'yearly' : 'monthly',
        );
        ref.invalidate(isPremiumProvider);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: AppGradients.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PhosphorIcons.crown(PhosphorIconsStyle.fill),
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            const Text(
              AppStrings.premiumCta,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: const Duration(milliseconds: 500))
        .slideY(begin: 0.2, end: 0);
  }
}

/// Cancel anytime text
class _CancelAnytimeText extends StatelessWidget {
  const _CancelAnytimeText();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            PhosphorIcons.shieldCheck(),
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            AppStrings.premiumCancelAnytime,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text button for secondary actions
class _TextButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _TextButton({
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedButton(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
