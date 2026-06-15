import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/odometer_history_entry.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/widgets/bill_image_viewer.dart';

/// Mixed-mode reimbursement breakdown for bill detail.
///
/// Requirements: 6.1–6.13
class MixedBillDetailSection extends StatelessWidget {
  final Bill bill;

  const MixedBillDetailSection({super.key, required this.bill});

  static const double _privateRate = 5.0;
  static final _timeFormat = DateFormat('hh:mm a');

  @override
  Widget build(BuildContext context) {
    final visit = bill.visitDetails;
    final privateKm = visit.privateGpsDistance ?? 0;
    final publicKm = visit.publicGpsDistance ?? 0;
    final totalGps = visit.totalGpsDistance ?? (privateKm + publicKm);
    final odo = visit.odometerDistance ?? 0;
    final variance = visit.variance ??
        BillValidator.calculateVariancePercent(odo, privateKm) ??
        0;
    final acceptable = variance <= BillValidator.varianceThresholdPercent;

    return Column(
      children: [
        _card(
          context,
          title: 'Mixed Mode Summary',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(context, 'Total odometer', '${odo.toStringAsFixed(2)} km'),
              _row(context, 'Total GPS', '${totalGps.toStringAsFixed(2)} km'),
              _row(context, 'Private GPS', '${privateKm.toStringAsFixed(2)} km'),
              _row(context, 'Public GPS', '${publicKm.toStringAsFixed(2)} km'),
              const SizedBox(height: 8),
              _variance(context, variance, acceptable),
              const SizedBox(height: 12),
              _row(
                context,
                'Private calc',
                '${privateKm.toStringAsFixed(2)} km × ৳$_privateRate/km = ৳${(bill.reimbursement.privateAmount ?? privateKm * _privateRate).toStringAsFixed(2)}',
              ),
              _row(
                context,
                'Public transport costs',
                '৳${(bill.reimbursement.publicAmount ?? 0).toStringAsFixed(2)}',
              ),
              _row(
                context,
                'Public reimbursement',
                '৳${(bill.reimbursement.publicAmount ?? 0).toStringAsFixed(2)}',
              ),
              _row(
                context,
                'Total reimbursement',
                '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
                bold: true,
              ),
              _row(
                context,
                'Segments',
                '${visit.privateSegments ?? 0} private • ${visit.publicSegments ?? 0} public',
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
        ),
        if (visit.odometerHistory != null && visit.odometerHistory!.isNotEmpty)
          _OdometerHistoryExpansion(history: visit.odometerHistory!),
      ],
    );
  }

  Widget _card(BuildContext context, {required String title, required Widget child}) {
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
            style: AppTypography.titleSmall(context, weight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: bold
                  ? AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.primary)
                  : AppTypography.bodyMedium(context, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _variance(BuildContext context, double variance, bool acceptable) {
    final color = acceptable ? AppTheme.success : AppTheme.danger;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: acceptable ? AppTheme.emeraldBg : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        acceptable
            ? 'Private variance ${variance.toStringAsFixed(1)}% — acceptable'
            : 'Private variance ${variance.toStringAsFixed(1)}% — high',
        style: AppTypography.bodySmall(context, color: color, weight: FontWeight.w600),
      ),
    );
  }
}

class _OdometerHistoryExpansion extends StatelessWidget {
  final List<OdometerHistoryEntry> history;

  const _OdometerHistoryExpansion({required this.history});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: ExpansionTile(
        title: Text(
          'Odometer history (${history.length})',
          style: AppTypography.titleSmall(context, weight: FontWeight.w600),
        ),
        children: history
            .map(
              (e) => ListTile(
                dense: true,
                title: Text(
                  '${e.eventType} • ${e.mode}',
                  style: AppTypography.bodyMedium(context, weight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${e.odometer.toStringAsFixed(2)} km • ${MixedBillDetailSection._timeFormat.format(e.timestamp)}',
                  style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
