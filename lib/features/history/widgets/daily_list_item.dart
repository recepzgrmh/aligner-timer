import 'package:flutter/material.dart';


import '../../../core/extensions/duration_extensions.dart';
import '../../../data/models/daily_note.dart';
import '../../../data/models/daily_summary.dart';

class DailyListItem extends StatelessWidget {
  final DailySummary summary;
  final DailyNote? note;
  final VoidCallback onAddNote;

  const DailyListItem({
    super.key,
    required this.summary,
    this.note,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (summary.compliancePercentage * 100).toInt();
    
    // Tarih parçalama
    final parts = summary.dateKey.split('-');
    final year = parts[0];
    final month = parts[1];
    final day = parts[2];
    
    final isToday = summary.dateKey == DateTime.now().dateKey;
    
    Color statusColor;
    IconData statusIcon;
    if (summary.goalAchieved) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (percentage >= 50) {
      statusColor = Colors.orange;
      statusIcon = Icons.timelapse;
    } else {
      statusColor = theme.colorScheme.error;
      statusIcon = Icons.cancel;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onAddNote,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Tarih
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isToday
                          ? theme.colorScheme.primary.withAlpha(26)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          day,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isToday ? theme.colorScheme.primary : null,
                          ),
                        ),
                        Text(
                          '$month.$year',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Süre bilgisi
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday ? 'Bugün' : '$day.$month.$year',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Duration(minutes: summary.totalWearMinutes).formatted,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Durum
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Icon(
                        statusIcon,
                        color: statusColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$percentage%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Not veya ağrı seviyesi
              if (note != null && (note!.hasNote || note!.hasPainLevel)) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    if (note!.hasPainLevel) ...[
                      Icon(
                        Icons.sentiment_dissatisfied,
                        size: 16,
                        color: _getPainColor(note!.painLevel!),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ağrı: ${note!.painLevel}/5',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _getPainColor(note!.painLevel!),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (note!.hasNote) ...[
                      Expanded(
                        child: Text(
                          note!.note!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ] else ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Not ekle',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getPainColor(int level) {
    switch (level) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
