 import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/models/status_history_entry.dart';

/// Card displaying a bill summary in list views.
///
/// Requirements: 1.2, 1.4, 1.5, 2.2, 2.4, 2.5, 2.6, 10.1
class BillCardWidget extends StatelessWidget {
  final Bill bill;
  final VoidCallback onTap;
  /// When set (e.g. demo paid preview), overrides [bill.status] for the badge.
  final BillStatus? displayStatus;
  final StatusHistoryEntry? paidEntryOverride;

  const BillCardWidget({
    super.key,
    required this.bill,
    required this.onTap,
    this.displayStatus,
    this.paidEntryOverride,
  });

  static final _dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

  @override
  Widget build(BuildContext context) {
    final status = displayStatus ?? bill.status;
    final paymentEntry = paidEntryOverride ?? _paymentEntry(status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _VisitTypeBadge(visitType: bill.visitType),
                  _StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Bill ${_truncateId(bill.billId)}',
                style: AppTypography.titleSmall(
                  context,
                  weight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _dateFormat.format(bill.submissionDate),
                style: AppTypography.bodySmall(
                  context,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (paymentEntry != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Paid ${_dateFormat.format(paymentEntry.timestamp)}',
                  style: AppTypography.bodySmall(
                    context,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reimbursement',
                    style: AppTypography.bodyMedium(
                      context,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
                    style: AppTypography.titleMedium(
                      context,
                      weight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              if (status == BillStatus.paid &&
                  paymentEntry?.paymentReference != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Ref: ${paymentEntry!.paymentReference}',
                  style: AppTypography.caption(
                    context,
                    color: AppTheme.primary,
                    weight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (bill.hasExceptions) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${bill.exceptions.length} exception(s)',
                      style: AppTypography.bodySmall(
                        context,
                        color: AppTheme.warning,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  StatusHistoryEntry? _paymentEntry(BillStatus status) {
    for (final entry in bill.statusHistory.reversed) {
      if (entry.status == BillStatus.paid) return entry;
    }
    if (status == BillStatus.paid) {
      return StatusHistoryEntry(
        status: BillStatus.paid,
        timestamp: bill.submissionDate,
        source: 'mobile_app',
        notes: null,
      );
    }
    return null;
  }

  static String _truncateId(String id) {
    if (id.length <= 12) return id;
    return '${id.substring(0, 8)}…';
  }
}

class _VisitTypeBadge extends StatelessWidget {
  final VisitType visitType;

  const _VisitTypeBadge({required this.visitType});

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (visitType) {
      VisitType.private => (
          Icons.directions_bike,
          AppTheme.primary,
          'PRIVATE',
        ),
      VisitType.public => (
          Icons.directions_bus,
          AppTheme.success,
          'PUBLIC',
        ),
      VisitType.mixed => (
          Icons.swap_horiz,
          const Color(0xFF7C3AED),
          'MIXED',
        ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.caption(
            context,
            color: color,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final BillStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.badgeColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.paymentPhaseLabel,
        style: AppTypography.caption(
          context,
          color: color,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}
