import 'package:flutter/material.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/widgets/bill_image_viewer.dart';
/// Public-mode reimbursement breakdown for bill detail.
///
/// Requirements: 5.1–5.6
String _formatDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

class PublicBillDetailSection extends StatelessWidget {
  final Bill bill;

  const PublicBillDetailSection({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    final visit = bill.visitDetails;
    final gps = visit.totalGpsDistance ?? visit.publicGpsDistance ?? 0;
    final travelCost = bill.reimbursement.publicAmount ??
        bill.reimbursement.totalAmount;

    return _SectionCard(
      title: 'Public Mode Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _metricRow(context, 'GPS distance', '${gps.toStringAsFixed(2)} km'),
          _metricRow(
            context,
            'Travel cost entered',
            '৳${travelCost.toStringAsFixed(2)}',
          ),
          _metricRow(
            context,
            'Reimbursement',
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
            label: 'View receipt photo',
            imagePath: visit.receiptImagePath,
            icon: Icons.receipt_long,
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
        Text(label, style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary)),
        Text(
          value,
          style: emphasized
              ? AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.primary)
              : AppTypography.bodyMedium(context, weight: FontWeight.w600),
        ),
      ],
    ),
  );
}
