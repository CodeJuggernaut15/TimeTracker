import 'package:flutter/material.dart';

import '../models/task.dart';
import '../providers/timer_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/timer_ring.dart';

/// Shown after a focus session completes: celebrate the reward, then let the
/// user cash in a break or a longer nap (or skip straight back home).
class BreakScreen extends StatefulWidget {
  final Task task;
  final int pointsEarned;
  final int focusedMinutes;

  const BreakScreen({
    super.key,
    required this.task,
    required this.pointsEarned,
    required this.focusedMinutes,
  });

  @override
  State<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends State<BreakScreen> {
  TimerProvider? _break;

  void _startBreak(String label, int minutes) {
    final timer = TimerProvider()..addListener(_onBreakTick);
    timer.start(Task(
      id: 'break',
      name: label,
      durationMinutes: minutes,
      createdAt: 0,
    ));
    setState(() => _break = timer);
  }

  void _onBreakTick() {
    if (_break?.status == TimerStatus.completed) {
      _goHome();
    }
  }

  void _goHome() {
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _break?.removeListener(_onBreakTick);
    _break?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _break == null ? _reward() : _breakRunning(),
        ),
      ),
    );
  }

  Widget _reward() {
    final isSpecial = widget.task.isSpecial;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Icon(
          isSpecial ? Icons.card_giftcard_rounded : Icons.emoji_events_rounded,
          size: 96,
          color: isSpecial ? AppColors.primary : AppColors.reward,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isSpecial ? 'Special Reward Unlocked!' : 'Session complete!',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          isSpecial 
              ? 'Amazing job completing this special task! You earned your reward:' 
              : 'You focused for ${formatMinutes(widget.focusedMinutes)} on "${widget.task.name}".',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (isSpecial) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.surfaceHigh],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5),
            ),
            child: Column(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.reward, size: 28),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.task.rewardText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '+${widget.pointsEarned} points',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.reward),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '+${widget.pointsEarned} points',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const Spacer(),
        Text(
          isSpecial ? 'Claim and take a break' : 'Claim your reward',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _rewardButton(
                icon: Icons.coffee_rounded,
                title: 'Break',
                subtitle: '5 min',
                onTap: () => _startBreak('Break', 5),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _rewardButton(
                icon: Icons.bedtime_rounded,
                title: 'Nap',
                subtitle: '20 min',
                onTap: () => _startBreak('Nap', 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _goHome,
          child: Text(isSpecial ? 'Claim reward & go home' : 'Skip, back to tasks',
              style: const TextStyle(color: AppColors.textMuted)),
        ),
      ],
    );
  }

  Widget _rewardButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            children: [
              Icon(icon, color: AppColors.reward, size: 32),
              const SizedBox(height: AppSpacing.sm),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _breakRunning() {
    final timer = _break!;
    return AnimatedBuilder(
      animation: timer,
      builder: (context, _) {
        return Column(
          children: [
            const Spacer(),
            Text(
              timer.task?.name ?? 'Break',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text('Recharge. You earned it.',
                style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: AppSpacing.xl),
            TimerRing(
              progress: timer.progress,
              progressColor: AppColors.reward,
              center: Text(
                formatClock(timer.remainingSeconds),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goHome,
                child: const Text('End break'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        );
      },
    );
  }
}
