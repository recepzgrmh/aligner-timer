import 'package:flutter/material.dart';

import '../../../core/constants/strings.dart';

class AlignerInfoCard extends StatelessWidget {
  final int currentAligner;
  final int daysUntilChange;
  final VoidCallback onChangeAligner;

  const AlignerInfoCard({
    super.key,
    required this.currentAligner,
    required this.daysUntilChange,
    required this.onChangeAligner,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isChangeDay = daysUntilChange <= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.alignerInfo,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isChangeDay)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      AppStrings.alignerChangeReminder,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    icon: Icons.looks_one_outlined,
                    label: AppStrings.currentAligner,
                    value: '$currentAligner',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    icon: Icons.calendar_today_outlined,
                    label: AppStrings.daysUntilChange,
                    value: isChangeDay ? 'Bugün!' : '$daysUntilChange ${AppStrings.day}',
                    valueColor: isChangeDay ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
            ),
            if (isChangeDay) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onChangeAligner,
                  icon: const Icon(Icons.change_circle_outlined),
                  label: const Text(AppStrings.changeAligner),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
