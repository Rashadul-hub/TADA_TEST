import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/models/status_history_entry.dart';

/// Chronological status history for a bill (most recent first).
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7
class StatusTimelineWidget extends StatelessWidget {
  final List<StatusHistoryEntry> statusHistory;
  final BillStatus? currentStatus;

  const StatusTimelineWidget({
    super.key,
    required this.statusHistory,
    this.currentStatus,
  });

  static final _dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

  @override
  Widget build(BuildContext context) {
    if (statusHistory.isEmpty) {
      return Text(
        'No status history available',
        style: AppTypography.bodySmall(
          context,
          color: AppTheme.textSecondary,
        ),
      );
    }

    final entries = List<StatusHistoryEntry>.from(statusHistory)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    StatusHistoryEntry? paidEntry;
    StatusHistoryEntry? rejectedEntry;
    for (final entry in entries) {
      if (paidEntry == null && entry.status == BillStatus.paid) {
        paidEntry = entry;
      }
      if (rejectedEntry == null && entry.status == BillStatus.rejected) {
        rejectedEntry = entry;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status Timeline',
          style: AppTypography.titleMedium(
            context,
            weight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        if (currentStatus == BillStatus.paid && paidEntry != null) ...[
          const SizedBox(height: 12),
          _ProminentStatusBanner(
            icon: Icons.check_circle,
            iconColor: AppTheme.success,
            backgroundColor: AppTheme.emeraldBg,
            title: 'Payment processed',
            subtitle: paidEntry.paymentReference != null
                ? 'Reference: ${paidEntry.paymentReference}'
                : _dateFormat.format(paidEntry.timestamp),
          ),
        ],
        if (currentStatus == BillStatus.rejected && rejectedEntry != null) ...[
          const SizedBox(height: 12),
          _ProminentStatusBanner(
            icon: Icons.cancel,
            iconColor: AppTheme.danger,
            backgroundColor: const Color(0xFFFEE2E2),
            title: 'Bill rejected',
            subtitle: rejectedEntry.notes ?? 'See timeline for details',
          ),
        ],
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 4),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isLast = index == entries.length - 1;

            return _TimelineRow(
              entry: entry,
              showConnector: !isLast,
            );
          },
        ),
      ],
    );
  }
}

class _ProminentStatusBanner extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String title;
  final String subtitle;

  const _ProminentStatusBanner({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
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
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall(
                    context,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final StatusHistoryEntry entry;
  final bool showConnector;

  const _TimelineRow({
    required this.entry,
    required this.showConnector,
  });

  @override
  Widget build(BuildContext context) {
    final color = entry.status.badgeColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 14,
              ),
            ),
            if (showConnector)
              Container(
                width: 2,
                height: 48,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: AppTheme.border,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: showConnector ? 16 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.status.paymentPhaseLabel,
                  style: AppTypography.titleSmall(
                    context,
                    weight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  StatusTimelineWidget._dateFormat.format(entry.timestamp),
                  style: AppTypography.bodySmall(
                    context,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatSource(entry.source),
                  style: AppTypography.caption(
                    context,
                    color: AppTheme.textSecondary,
                    weight: FontWeight.w500,
                  ),
                ),
                if (entry.reviewedBy != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Reviewed by: ${entry.reviewedBy}',
                    style: AppTypography.bodySmall(context),
                  ),
                ],
                if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.notes!,
                    style: AppTypography.bodySmall(
                      context,
                      color: AppTheme.textSecondary,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
                if (entry.paymentReference != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Payment ref: ${entry.paymentReference}',
                    style: AppTypography.bodySmall(
                      context,
                      color: AppTheme.primary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _formatSource(String source) {
    return source
        .split('_')
        .map((part) =>
            part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
