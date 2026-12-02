import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/stats_provider.dart';
import '../../services/week_stats.dart';
import '../../widgets/stat_card.dart';

/// Stats tab (A5): this week's average Focus Score per day as a bar chart
/// (FR-STAT-01), plus total focus time and best streak cards (FR-STAT-03).
/// Tap a bar to see that day's average and session count (FR-STAT-06).
///
/// The numbers are loaded by MainShell each time this tab is opened.
/// A9 adds the month view.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  Future<void> _reload(BuildContext context) async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) await context.read<StatsProvider>().load(uid);
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final week = stats.week;
    final text = Theme.of(context).textTheme;

    if (stats.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (week == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(stats.error ?? 'Open this tab to see your stats.'),
            TextButton(
              onPressed: () => _reload(context),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final weekEnd = week.weekStart.add(const Duration(days: 6));
    final range =
        '${DateFormat('d MMM').format(week.weekStart)} – '
        '${DateFormat('d MMM').format(weekEnd)}';

    return RefreshIndicator(
      onRefresh: () => _reload(context),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('This week', style: text.titleLarge),
          Text(range, style: text.bodyMedium),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 16),
                    child: Text(
                      'Average Focus Score per day',
                      style: text.bodyMedium,
                    ),
                  ),
                  SizedBox(height: 200, child: _WeekChart(week)),
                  if (week.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, top: 8),
                      child: Text(
                        'No sessions this week yet.',
                        style: text.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total focus',
                  value: Formatters.shortDuration(
                    Duration(seconds: week.totalFocusSeconds),
                  ),
                  footnote: _changeText(week.changePercent),
                  footnoteColor: _changeColor(week.changePercent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Best streak',
                  value: Formatters.shortDuration(
                    Duration(seconds: week.bestStreakSeconds),
                  ),
                  footnote: 'Longest stretch with no interruption',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 8 -> "↑ 8% vs last week", -5 -> "↓ 5% vs last week".
  static String _changeText(int? percent) {
    if (percent == null) return 'No data from last week';
    if (percent == 0) return 'Same as last week';
    final arrow = percent > 0 ? '↑' : '↓';
    return '$arrow ${percent.abs()}% vs last week';
  }

  static Color? _changeColor(int? percent) {
    if (percent == null || percent == 0) return null;
    return percent > 0 ? AppColors.mint : AppColors.scoreTough;
  }
}

/// Mon–Sun bars of the average score. Today's bar is mint, the others are
/// light blue. Days without sessions have no bar.
class _WeekChart extends StatelessWidget {
  const _WeekChart(this.week);

  final WeekStats week;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 100,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: AppColors.cardBorder, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 32,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text('${value.toInt()}', style: small),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                final isToday = i == week.todayIndex;
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    _days[i],
                    style: small?.copyWith(
                      color: isToday ? AppColors.mint : null,
                      fontWeight: isToday ? FontWeight.bold : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.iconBox,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final count = week.dailyCount[groupIndex];
              if (count == 0) return null; // no tooltip on empty days
              final average = week.dailyAverage[groupIndex];
              final word = count == 1 ? 'session' : 'sessions';
              return BarTooltipItem(
                '${_days[groupIndex]}: $average\n$count $word',
                const TextStyle(color: AppColors.textPrimary),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < 7; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (week.dailyAverage[i] ?? 0).toDouble(),
                  width: 18,
                  color: i == week.todayIndex
                      ? AppColors.mint
                      : AppColors.accent.withValues(alpha: 0.6),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
