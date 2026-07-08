import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/stats_provider.dart';
import '../providers/timer_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/timer_ring.dart';
import 'break_screen.dart';

/// Full-screen countdown for a single focus session.
class FocusScreen extends StatefulWidget {
  final Task task;

  const FocusScreen({super.key, required this.task});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  late final TimerProvider _timer;
  bool _handledCompletion = false;

  @override
  void initState() {
    super.initState();
    _timer = TimerProvider()..addListener(_onTick);
    _timer.start(widget.task);
  }

  void _onTick() {
    if (_timer.status == TimerStatus.completed && !_handledCompletion) {
      _handledCompletion = true;
      _completeSession();
    }
  }

  Future<void> _completeSession() async {
    final stats = context.read<StatsProvider>();
    final earned =
        await stats.recordCompleted(widget.task, widget.task.durationMinutes);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BreakScreen(
          task: widget.task,
          pointsEarned: earned,
          focusedMinutes: widget.task.durationMinutes,
        ),
      ),
    );
  }

  Future<bool> _confirmGiveUp() async {
    _timer.pause();
    final giveUp = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('Give up?'),
        content: const Text(
          "You'll lose this session's reward. The clock is still ticking on your streak!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Give up', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (giveUp == true) {
      if (!mounted) return true;
      final stats = context.read<StatsProvider>();
      await stats.recordAbandoned(widget.task, _timer.elapsedMinutes);
      _timer.abandon();
      return true;
    } else {
      _timer.resume();
      return false;
    }
  }

  @override
  void dispose() {
    _timer.removeListener(_onTick);
    _timer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_timer.status == TimerStatus.completed) return;
        final navigator = Navigator.of(context);
        final shouldPop = await _confirmGiveUp();
        if (shouldPop && mounted) navigator.pop();
      },
      child: Scaffold(
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _timer,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        color: AppColors.textMuted,
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          final shouldPop = await _confirmGiveUp();
                          if (shouldPop && mounted) navigator.pop();
                        },
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.task.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    TimerRing(
                      progress: _timer.progress,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatClock(_timer.remainingSeconds),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            _timer.isPaused ? 'paused' : 'focus',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textMuted,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _controls(),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _controls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _circleButton(
          icon: Icons.flag_outlined,
          color: AppColors.danger,
          onTap: () async {
            final navigator = Navigator.of(context);
            final shouldPop = await _confirmGiveUp();
            if (shouldPop && mounted) navigator.pop();
          },
        ),
        const SizedBox(width: AppSpacing.xl),
        _circleButton(
          icon: _timer.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          color: AppColors.primary,
          large: true,
          onTap: () => _timer.isPaused ? _timer.resume() : _timer.pause(),
        ),
      ],
    );
  }

  Widget _circleButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool large = false,
  }) {
    final size = large ? 72.0 : 56.0;
    return Material(
      color: large ? color : AppColors.surfaceHigh,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon,
              color: large ? Colors.white : color, size: large ? 36 : 26),
        ),
      ),
    );
  }
}
