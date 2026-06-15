import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';
class VisitEndMapSummaryScreen extends ConsumerWidget {
  final String mode; // public, private, mixed
  final double totalDistance;
  final int duration;
  final List<Map<String, dynamic>>? segments;

  const VisitEndMapSummaryScreen({
    Key? key,
    required this.mode,
    required this.totalDistance,
    required this.duration,
    this.segments,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modeColor = _getModeColor();
    final modeLabel = _getModeLabel();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Summary Map'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
      ),
      body: Stack(
        children: [
          // Map Container (Placeholder)
          Container(
            color: AppUtils.bgLight,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map,
                    size: 64,
                    color: modeColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Complete Route',
                    style: AppUtils.titleMedium(color: AppUtils.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'From start to end of visit',
                    style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Summary Panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppUtils.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppUtils.textPrimary.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag Handle
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppUtils.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Mode Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: modeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: modeColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        modeLabel,
                        style: AppUtils.labelSmall(color: modeColor).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Summary Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Distance',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${totalDistance.toStringAsFixed(2)} km',
                              style: AppUtils.titleMedium().copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Duration',
                              style: AppUtils.labelSmall(color: AppUtils.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDuration(duration),
                              style: AppUtils.titleMedium().copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Segments (if mixed mode)
                    if (mode == 'mixed' && segments != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 1),
                          const SizedBox(height: 16),
                          Text(
                            'Segments',
                            style: AppUtils.labelLarge().copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...segments!.asMap().entries.map((entry) {
                            final index = entry.key + 1;
                            final segment = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: segment['mode'] == 'public'
                                          ? AppUtils.info
                                          : AppUtils.error,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Segment $index: ${segment['mode']?.toString().toUpperCase() ?? 'Unknown'}',
                                      style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                                    ),
                                  ),
                                  Text(
                                    '${(segment['distance'] ?? 0).toStringAsFixed(2)} km',
                                    style: AppUtils.labelSmall().copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),

                    const SizedBox(height: 16),

                    // Close Button
                    AppButton(
                      label: 'Close',
                      onPressed: () => context.go('/dashboard'),
                      backgroundColor: AppUtils.primary,
                      height: 48,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getModeColor() {
    switch (mode.toLowerCase()) {
      case 'public':
        return AppUtils.info;
      case 'private':
        return AppUtils.error;
      case 'mixed':
        return AppUtils.primary;
      default:
        return AppUtils.textSecondary;
    }
  }

  String _getModeLabel() {
    switch (mode.toLowerCase()) {
      case 'public':
        return 'Public / Other Mode';
      case 'private':
        return 'Private / Motorbike Mode';
      case 'mixed':
        return 'Mixed Mode';
      default:
        return 'Unknown Mode';
    }
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }
}
