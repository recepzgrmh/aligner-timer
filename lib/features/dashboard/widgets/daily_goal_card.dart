import 'package:flutter/material.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';

class DailyGoalCard extends StatelessWidget {
  final Duration totalWearTime;
  final Duration targetDuration;
  final double compliancePercentage;

  const DailyGoalCard({
    super.key,
    required this.totalWearTime,
    required this.targetDuration,
    required this.compliancePercentage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.dailyGoal,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        totalWearTime.formattedLong,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hedef: ${targetDuration.formattedLong}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: compliancePercentage >= 1.0
                        ? Colors.green.withAlpha(26)
                        : compliancePercentage >= 0.5
                            ? Colors.orange.withAlpha(26)
                            : Colors.red.withAlpha(26),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(compliancePercentage * 100).toInt()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: compliancePercentage >= 1.0
                          ? Colors.green
                          : compliancePercentage >= 0.5
                              ? Colors.orange
                              : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: compliancePercentage.clamp(0.0, 1.0),
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                compliancePercentage >= 1.0
                    ? Colors.green
                    : compliancePercentage >= 0.5
                        ? Colors.orange
                        : theme.colorScheme.error,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}
