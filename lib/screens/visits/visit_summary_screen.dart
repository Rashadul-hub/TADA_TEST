import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/app_state.dart';
import '../../models/visit.dart';
import '../../providers/app_state_provider.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';

/// Screen for displaying visit summary information
class VisitSummaryScreen extends ConsumerWidget {
  final Visit? visit;

  const VisitSummaryScreen({
    Key? key,
    this.visit,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final horizontalPadding = isMobile ? screenWidth * 0.04 : screenWidth * 0.06;

    // Get visit from parameter or from app state
    final appState = ref.watch(appStateProvider);
    final visitData = visit ?? appState.currentVisit;

    if (visitData == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Visit Summary'),
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text(
            'No visit data available',
            style: AppUtils.bodyMedium(color: AppUtils.textSecondary),
          ),
        ),
      );
    }

    final totalDistance = visitData.totalGpsDistance ?? 0.0;
    final totalDuration = visitData.totalDuration;
    final averageSpeed = visitData.averageSpeed;
    final visitMode = visitData.visitType.toString().split('.').last;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Summary'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visit Mode Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: visitMode == 'public'
                    ? AppUtils.blueBg
                    : visitMode == 'private'
                        ? AppUtils.purpleBg
                        : AppUtils.orangeBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Mode: ${visitMode.toUpperCase()}',
                style: AppUtils.labelSmall(
                  color: visitMode == 'public'
                      ? AppUtils.primary
                      : visitMode == 'private'
                          ? const Color(0xFF7C3AED)
                          : AppUtils.warning,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.04),

            // Summary Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary',
                    style: AppUtils.titleMedium(color: AppUtils.textPrimary).copyWith(
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),

                  // Total Distance
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Distance',
                        style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                        ),
                      ),
                      Text(
                        '${totalDistance.toStringAsFixed(2)} km',
                        style: AppUtils.bodyMedium(color: AppUtils.textPrimary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Total Duration
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Duration',
                        style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                        ),
                      ),
                      Text(
                        _formatDuration(totalDuration),
                        style: AppUtils.bodyMedium(color: AppUtils.textPrimary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Average Speed
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Average Speed',
                        style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                        ),
                      ),
                      Text(
                        '${averageSpeed.toStringAsFixed(2)} km/h',
                        style: AppUtils.bodyMedium(color: AppUtils.textPrimary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Start Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Start Time',
                        style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                          fontSize: isMobile ? 12 : 13,
                        ),
                      ),
                      Text(
                        AppUtils.formatDateTime(visitData.startTime),
                        style: AppUtils.bodySmall(color: AppUtils.textPrimary).copyWith(
                          fontSize: isMobile ? 11 : 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // End Time
                  if (visitData.endTime != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'End Time',
                          style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                            fontSize: isMobile ? 12 : 13,
                          ),
                        ),
                        Text(
                          AppUtils.formatDateTime(visitData.endTime!),
                          style: AppUtils.bodySmall(color: AppUtils.textPrimary).copyWith(
                            fontSize: isMobile ? 11 : 12,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.06),

            // Reimbursement Card (if applicable)
            if (visitData.reimbursementAmount != null)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reimbursement',
                      style: AppUtils.titleMedium(color: AppUtils.textPrimary).copyWith(
                        fontSize: isMobile ? 14 : 16,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.03),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Amount',
                          style: AppUtils.bodyMedium(color: AppUtils.textSecondary).copyWith(
                            fontSize: isMobile ? 12 : 13,
                          ),
                        ),
                        Text(
                          AppUtils.formatCurrency(visitData.reimbursementAmount!),
                          style: AppUtils.bodyMedium(
                            color: AppUtils.success,
                          ).copyWith(
                            fontSize: isMobile ? 12 : 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            SizedBox(height: screenHeight * 0.06),

            // Action Buttons
            AppButton(
              label: 'Submit',
              onPressed: () {
                // Route to appropriate submission screen based on visit type
                context.go('/submission-review', extra: visitData);
              },
              backgroundColor: AppTheme.primary,
            ),
            SizedBox(height: screenHeight * 0.03),
            AppButton(
              label: 'View Map',
              onPressed: () {
                // Route to appropriate map screen based on visit type
                switch (visitData.visitType) {
                  case VisitType.public:
                    context.go('/live-map-public', extra: {
                      'totalDistance': totalDistance,
                    });
                    break;
                  case VisitType.private:
                    context.go('/live-map-private', extra: {
                      'totalDistance': totalDistance,
                    });
                    break;
                  case VisitType.mixed:
                    context.go('/live-map-mixed', extra: {
                      'totalDistance': totalDistance,
                    });
                    break;
                }
              },
              backgroundColor: AppUtils.secondary,
            ),
            SizedBox(height: screenHeight * 0.03),
            AppButton(
              label: 'Back to Active Visit',
              onPressed: () {
                context.go('/active-visit');
              },
              backgroundColor: AppUtils.warning,
            ),
          ],
        ),
      ),
    );
  }
}
