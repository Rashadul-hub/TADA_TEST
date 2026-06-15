import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../config/typography.dart';

/// Shared timer display widget with separate time units (Hours | Minutes | Seconds)
/// 
/// This widget provides a consistent, user-friendly timer display across all visit screens
/// with a card-based layout, gradient background, and smooth animations.
/// 
/// Example usage:
/// ```dart
/// VisitTimerDisplay(elapsedSeconds: _elapsedSeconds)
/// ```
class VisitTimerDisplay extends StatelessWidget {
  final int elapsedSeconds;

  const VisitTimerDisplay({
    Key? key,
    required this.elapsedSeconds,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hours = elapsedSeconds ~/ 3600;
    final minutes = (elapsedSeconds % 3600) ~/ 60;
    final seconds = elapsedSeconds % 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.1),
            AppTheme.primary.withOpacity(0.05)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_outlined, color: AppTheme.primary, size: 20),
              const SizedBox(width: 6),
              Text(
                'Session Duration',
                style: AppTypography.labelLarge(context, color: AppTheme.primary, weight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTimeUnit(hours, 'Hours',context),
              _buildTimeSeparator(context),
              _buildTimeUnit(minutes, 'Minutes',context),
              _buildTimeSeparator(context),
              _buildTimeUnit(seconds, 'Seconds',context),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildTimeUnit(int value, String label, BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            value.toString().padLeft(2, '0'),
            style: AppTypography.headlineSmall(context, color: AppTheme.primary, weight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption(context, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildTimeSeparator(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: AppTypography.titleMedium(context, color: AppTheme.primary.withOpacity(0.5), weight: FontWeight.bold),
      ),
    );
  }
}
