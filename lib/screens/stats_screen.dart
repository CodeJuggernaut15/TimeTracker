import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/session.dart';
import '../providers/stats_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/stat_tile.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final sessions = stats.sessions;

    // Calculate last 7 days daily focus times
    final now = DateTime.now();
    final List<DateTime> last7Days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)),
    );
    final List<int> dailyMinutes = List.generate(7, (i) {
      final date = last7Days[i];
      final daySessions = sessions.where((s) {
        final sDate = DateTime.fromMillisecondsSinceEpoch(s.completedAt);
        return s.completed &&
            sDate.year == date.year &&
            sDate.month == date.month &&
            sDate.day == date.day;
      });
      return daySessions.fold(0, (sum, s) => sum + s.minutes);
    });

    // Calculate weekly task breakdown (last 7 days)
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final weeklySessions = sessions
        .where((s) =>
            s.completed &&
            DateTime.fromMillisecondsSinceEpoch(s.completedAt).isAfter(sevenDaysAgo))
        .toList();
    final weeklyTotalMinutes =
        weeklySessions.fold(0, (sum, s) => sum + s.minutes);

    final Map<String, int> taskMinutes = {};
    for (final s in weeklySessions) {
      taskMinutes[s.taskName] = (taskMinutes[s.taskName] ?? 0) + s.minutes;
    }
    final sortedTasks = taskMinutes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Your progress')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    value: '${stats.streak}',
                    label: 'day streak',
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatTile(
                    icon: Icons.star_rounded,
                    value: '${stats.points}',
                    label: 'points',
                    color: AppColors.reward,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatTile(
                    icon: Icons.schedule_rounded,
                    value: formatMinutes(stats.totalMinutes),
                    label: 'focused',
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _weeklyBarChart(last7Days, dailyMinutes),
            _taskBreakdown(sortedTasks, weeklyTotalMinutes),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Recent sessions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (sessions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Center(
                  child: Text(
                    'No sessions yet. Start a focus session to see it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...sessions.take(30).map((s) => _sessionTile(s)),
          ],
        ),
      ),
    );
  }

  Widget _weeklyBarChart(List<DateTime> days, List<int> minutes) {
    final maxMin = minutes.fold<int>(0, (max, m) => m > max ? m : max);
    final displayMax = maxMin == 0 ? 60 : maxMin;

    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Activity',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final date = days[i];
                final min = minutes[i];
                final ratio = min / displayMax;
                final height = ratio * 80.0;
                final dayLabel = weekdays[date.weekday - 1];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      min > 0 ? '${min}m' : '-',
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: height.clamp(4.0, 80.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDim],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dayLabel,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskBreakdown(List<MapEntry<String, int>> sortedTasks, int totalMin) {
    if (sortedTasks.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Task Breakdown (Past 7 Days)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedTasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final entry = sortedTasks[index];
              final name = entry.key;
              final min = entry.value;
              final percent = totalMin == 0 ? 0.0 : (min / totalMin);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${formatMinutes(min)} (${(percent * 100).toStringAsFixed(0)}%)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceHigh,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sessionTile(Session s) {
    final date = DateTime.fromMillisecondsSinceEpoch(s.completedAt);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            s.completed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: s.completed ? AppColors.success : AppColors.textMuted,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.taskName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${formatMinutes(s.minutes)} · ${_formatDate(date)}',
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (s.pointsEarned > 0)
            Text(
              '+${s.pointsEarned}',
              style: const TextStyle(
                color: AppColors.reward,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    if (isToday) return 'Today $hh:$mm';
    return '${d.day}/${d.month} $hh:$mm';
  }
}
