import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';


import '../../../data/models/daily_summary.dart';

class ComplianceChart extends StatelessWidget {
  final List<DailySummary> summaries;

  const ComplianceChart({
    super.key,
    required this.summaries,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Verileri sırala (en eskiden en yeniye)
    final sortedSummaries = summaries.reversed.toList();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Uyum Grafiği',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: theme.colorScheme.surface,
                      
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final summary = sortedSummaries[groupIndex];
                        return BarTooltipItem(
                          '${(summary.compliancePercentage * 100).toInt()}%\n',
                          theme.textTheme.bodyMedium!,
                          children: [
                            TextSpan(
                              text: summary.dateKey.substring(5), // MM-DD
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= sortedSummaries.length) {
                            return const SizedBox.shrink();
                          }
                          final summary = sortedSummaries[value.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              summary.dateKey.substring(8), // Gün
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value % 50 == 0) {
                            return Text(
                              '${value.toInt()}%',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        reservedSize: 40,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    drawVerticalLine: false,
                    horizontalInterval: 50,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(sortedSummaries.length, (index) {
                    final summary = sortedSummaries[index];
                    final percentage = summary.compliancePercentage * 100;
                    
                    Color barColor;
                    if (percentage < 50) {
                      barColor = theme.colorScheme.error;
                    } else if (percentage < 80) {
                      barColor = Colors.orange;
                    } else {
                      barColor = theme.colorScheme.primary;
                    }
                    
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: percentage.clamp(0, 100),
                          color: barColor,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
