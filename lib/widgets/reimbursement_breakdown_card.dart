import 'package:flutter/material.dart';
import '../utils/app_utils.dart';

/// Data class representing a single row in the reimbursement breakdown
class ReimbursementRow {
  final String label;
  final String value;
  final Color? valueColor;

  const ReimbursementRow({
    required this.label,
    required this.value,
    this.valueColor,
  });
}

/// Reusable widget that displays reimbursement breakdown for any visit mode
/// 
/// This widget ensures visual consistency across Private, Public, and Mixed modes
/// by providing a single source of truth for reimbursement display styling.
class ReimbursementBreakdownCard extends StatelessWidget {
  final List<ReimbursementRow> rows;
  final double totalAmount;

  const ReimbursementBreakdownCard({
    Key? key,
    required this.rows,
    required this.totalAmount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppUtils.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reimbursement Breakdown',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...rows.map((row) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.label,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppUtils.textSecondary,
                            ),
                      ),
                      Text(
                        row.value,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: row.valueColor,
                            ),
                      ),
                    ],
                  ),
                )),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Reimbursement',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '৳ ${totalAmount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppUtils.primary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
