import 'package:flutter/material.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/widgets/bill_image_viewer.dart';

/// Private-mode reimbursement breakdown for bill detail.
///
/// Requirements: 4.1–4.9
class PrivateBillDetailSection extends StatelessWidget {
  final Bill bill;

  const PrivateBillDetailSection({super.key, required this.bill});

  static const double _ratePerKm = 5.0;

  @override
  Widget build(BuildContext context) {
    final visit = bill.visitDetails;
    final odo = visit.odometerDistance ?? 0;
    final gps = visit.totalGpsDistance ?? 0;
    final variance = visit.variance ??
        BillValidator.calculateVariancePercent(odo, gps) ??
        0;
    final acceptable = variance <= BillValidator.varianceThresholdPercent;

    return _SectionCard(
      title: 'Private Mode Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _metricRow(context, 'Odometer distance', '${odo.toStringAsFixed(2)} km'),
          _metricRow(context, 'GPS distance', '${gps.toStringAsFixed(2)} km'),
          const SizedBox(height: 8),
          _VarianceIndicator(variance: variance, acceptable: acceptable),
          const SizedBox(height: 12),
          _metricRow(
            context,
            'Calculation',
            '${odo.toStringAsFixed(2)} km × ৳$_ratePerKm/km',
          ),
          _metricRow(
            context,
            'Final reimbursement',
            '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
            emphasized: true,
          ),
          _metricRow(
            context,
            'Visit duration',
            _formatDuration(visit.duration),
          ),
          const SizedBox(height: 12),
          BillDocumentButton(
            label: 'View starting odometer photo',
            imagePath: visit.startOdometerImagePath,
            icon: Icons.speed,
          ),
          const SizedBox(height: 8),
          BillDocumentButton(
            label: 'View ending odometer photo',
            imagePath: visit.endOdometerImagePath,
            icon: Icons.speed,
          ),
        ],
      ),
    );
  }

  static String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}

class _VarianceIndicator extends StatelessWidget {
  final double variance;
  final bool acceptable;

  const _VarianceIndicator({
    required this.variance,
    required this.acceptable,
  });

  @override
  Widget build(BuildContext context) {
    final color = acceptable ? AppTheme.success : AppTheme.danger;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (acceptable ? AppTheme.emeraldBg : const Color(0xFFFEE2E2)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(
            acceptable ? Icons.check_circle_outline : Icons.error_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              acceptable
                  ? 'Variance ${variance.toStringAsFixed(1)}% — acceptable'
                  : 'High variance ${variance.toStringAsFixed(1)}% — flagged for review',
              style: AppTypography.bodySmall(
                context,
                color: color,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.titleSmall(
              context,
              weight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

Widget _metricRow(
  BuildContext context,
  String label,
  String value, {
  bool emphasized = false,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium(
            context,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: emphasized
              ? AppTypography.titleSmall(
                  context,
                  weight: FontWeight.bold,
                  color: AppTheme.primary,
                )
              : AppTypography.bodyMedium(
                  context,
                  weight: FontWeight.w600,
                ),
        ),
      ],
    ),
  );
}
