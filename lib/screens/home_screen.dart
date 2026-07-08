import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/stats_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/stat_tile.dart';
import '../widgets/task_card.dart';
import 'focus_screen.dart';
import 'stats_screen.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showDone = false;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final stats = context.watch<StatsProvider>();

    final filteredTasks = taskProvider.tasks
        .where((t) => t.isCompleted == _showDone)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context, stats, taskProvider)),
            if (filteredTasks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _emptyState(context, _showDone),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, 96),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final task = filteredTasks[i];
                      return TaskCard(
                        task: task,
                        onStart: () => _startFocus(context, task),
                        onEdit: () => _openForm(context, task: task),
                        onDelete: () => _confirmDelete(context, task),
                        onLogTime: () => _showLogTimeDialog(context, task),
                        onToggleComplete: () async {
                          await taskProvider.toggleTaskCompletion(task);
                        },
                      );
                    },
                    childCount: filteredTasks.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, StatsProvider stats, TaskProvider taskProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TimeTracker',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    color: AppColors.primary,
                    tooltip: 'New task',
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const StatsScreen()),
                    ),
                    icon: const Icon(Icons.bar_chart_rounded),
                    color: AppColors.textMuted,
                    tooltip: 'Stats',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Beat the clock. Earn your break.',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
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
                  icon: Icons.timelapse_rounded,
                  value: formatMinutes(stats.todayMinutes),
                  label: 'today',
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          _wakeUpCard(context, stats),
          _quickTimeLogCard(context, stats, taskProvider),
          _filterSelector(),
        ],
      ),
    );
  }

  Widget _filterSelector() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _filterButton(
              label: 'Active Tasks',
              isSelected: !_showDone,
              onTap: () => setState(() => _showDone = false),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _filterButton(
              label: 'Completed',
              isSelected: _showDone,
              onTap: () => setState(() => _showDone = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterButton({required String label, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceHigh,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _wakeUpCard(BuildContext context, StatsProvider stats) {
    final best = stats.bestWakeUpTime;
    final todayLogged = stats.hasLoggedWakeUpToday;
    final recent = stats.wakeUpRecords.take(3).toList();

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.wb_sunny_rounded, color: Colors.orangeAccent),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Wake-up Log',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (best != null)
                Text(
                  'Best: ${best.hour.toString().padLeft(2, '0')}:${best.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  todayLogged
                      ? 'You logged your wake-up time today.'
                      : 'Record your wake-up time to track consistency.',
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  backgroundColor: todayLogged ? AppColors.surfaceHigh : AppColors.primary,
                ),
                onPressed: todayLogged
                    ? null
                    : () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 6, minute: 0),
                        );
                        if (time != null) {
                          await stats.logWakeUpTime(time.hour, time.minute, DateTime.now());
                        }
                      },
                child: Text(
                  todayLogged ? 'Logged' : 'Log Time',
                  style: TextStyle(
                    color: todayLogged ? AppColors.textMuted : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(color: AppColors.surfaceHigh, height: 1),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Recent Wake-ups:',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final record in recent)
                  Text(
                    '${record.date.substring(5)}: ${record.hour.toString().padLeft(2, '0')}:${record.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickTimeLogCard(BuildContext context, StatsProvider stats, TaskProvider taskProvider) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.schedule_rounded, color: AppColors.primary),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Log Daily Time',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Record hours spent on your tasks today.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  backgroundColor: AppColors.primary,
                ),
                onPressed: taskProvider.isEmpty
                    ? null
                    : () => _showQuickLogDialog(context, stats, taskProvider.tasks),
                icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                label: const Text(
                  'Log Time',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showQuickLogDialog(BuildContext context, StatsProvider stats, List<Task> tasks) {
    if (tasks.isEmpty) return;
    Task selectedTask = tasks.first;
    int hours = 0;
    int minutes = 30;
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.surfaceHigh,
          title: const Text('Log Daily Time'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Task', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const SizedBox(height: 4),
              DropdownButtonFormField<Task>(
                dropdownColor: AppColors.surfaceHigh,
                value: selectedTask,
                items: tasks.map((task) {
                  return DropdownMenuItem<Task>(
                    value: task,
                    child: Text(task.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => selectedTask = val);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: hours.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Hours'),
                      onChanged: (val) {
                        hours = int.tryParse(val) ?? 0;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      initialValue: minutes.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Minutes'),
                      onChanged: (val) {
                        minutes = int.tryParse(val) ?? 0;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Date:', style: TextStyle(color: AppColors.textMuted)),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => selectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final totalMin = (hours * 60) + minutes;
                if (totalMin <= 0) {
                  return;
                }
                await stats.logManualTime(selectedTask, totalMin, selectedDate);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Logged $totalMin minutes for ${selectedTask.name}')),
                  );
                }
              },
              child: const Text('Log Time', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogTimeDialog(BuildContext context, Task task) {
    final stats = context.read<StatsProvider>();
    int hours = 0;
    int minutes = 30;
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.surfaceHigh,
          title: Text('Log time: ${task.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: hours.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Hours'),
                      onChanged: (val) {
                        hours = int.tryParse(val) ?? 0;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      initialValue: minutes.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Minutes'),
                      onChanged: (val) {
                        minutes = int.tryParse(val) ?? 0;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Date:', style: TextStyle(color: AppColors.textMuted)),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => selectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final totalMin = (hours * 60) + minutes;
                if (totalMin <= 0) {
                  return;
                }
                await stats.logManualTime(task, totalMin, selectedDate);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Logged $totalMin minutes for ${task.name}')),
                  );
                }
              },
              child: const Text('Log Time', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, bool showDone) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showDone ? Icons.checklist_rounded : Icons.rocket_launch_rounded,
            size: 64,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            showDone ? 'No completed tasks' : 'No active tasks',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            showDone
                ? 'Check off tasks as you finish them to see them here!'
                : 'Create a task, set a time limit, and turn focus into a game.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          if (!showDone) ...[
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Create your first task'),
            ),
          ],
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Task? task}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
  }

  void _startFocus(BuildContext context, Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FocusScreen(task: task)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final provider = context.read<TaskProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('Delete task?'),
        content: Text('"${task.name}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteTask(task);
    }
  }
}
