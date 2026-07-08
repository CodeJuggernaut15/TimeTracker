import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../theme/app_theme.dart';

/// A large circular progress ring with arbitrary [center] content.
class TimerRing extends StatelessWidget {
  final double progress; // 0.0 - 1.0
  final Widget center;
  final double radius;
  final Color progressColor;

  const TimerRing({
    super.key,
    required this.progress,
    required this.center,
    this.radius = 130,
    this.progressColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: radius,
      lineWidth: 14,
      percent: progress.clamp(0.0, 1.0),
      animation: true,
      animateFromLastPercent: true,
      animationDuration: 300,
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: AppColors.trackInactive,
      linearGradient: LinearGradient(
        colors: [progressColor, progressColor.withValues(alpha: 0.6)],
      ),
      center: center,
    );
  }
}
