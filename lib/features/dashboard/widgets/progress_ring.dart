import 'package:flutter/material.dart';

import '../../../core/constants/strings.dart';
import '../../../core/extensions/duration_extensions.dart';

class ProgressRing extends StatelessWidget {
  final double progress;
  final Duration totalWearTime;
  final Duration targetDuration;
  final bool isGoalAchieved;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.totalWearTime,
    required this.targetDuration,
    required this.isGoalAchieved,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (progress * 100).toInt();

    Color progressColor;
    if (progress < 0.5) {
      progressColor = theme.colorScheme.error;
    } else if (progress < 0.8) {
      progressColor = Colors.orange;
    } else {
      progressColor = theme.colorScheme.primary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              isGoalAchieved ? AppStrings.goalAchieved : AppStrings.keepGoing,
              style: theme.textTheme.titleMedium?.copyWith(
                color: isGoalAchieved ? Colors.green : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 16,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                    Text(
                      AppStrings.complianceRate,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(
                  context,
                  label: AppStrings.todayWearTime,
                  value: totalWearTime.formatted,
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: theme.dividerColor,
                ),
                _buildStat(
                  context,
                  label: AppStrings.remainingTime,
                  value: _calculateRemaining(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _calculateRemaining() {
    final remaining = targetDuration - totalWearTime;
    if (remaining.isNegative) {
      return '0dk';
    }
    return remaining.formatted;
  }

  Widget _buildStat(BuildContext context, {required String label, required String value}) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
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
