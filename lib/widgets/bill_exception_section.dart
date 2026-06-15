import 'package:flutter/material.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill_exception.dart';

/// Displays validation exceptions flagged on a bill.
///
/// Requirements: 10.2–10.8
class BillExceptionSection extends StatelessWidget {
  final List<BillException> exceptions;

  const BillExceptionSection({
    super.key,
    required this.exceptions,
  });

  @override
  Widget build(BuildContext context) {
    if (exceptions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 22),
            const SizedBox(width: 8),
            Text(
              'Exceptions',
              style: AppTypography.titleMedium(
                context,
                weight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...exceptions.map((ex) => _ExceptionCard(exception: ex)),
      ],
    );
  }
}

class _ExceptionCard extends StatelessWidget {
  final BillException exception;

  const _ExceptionCard({required this.exception});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.orangeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warning.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatType(exception.exceptionType),
            style: AppTypography.titleSmall(
              context,
              weight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            exception.reason,
            style: AppTypography.bodyMedium(context),
          ),
          ..._buildDetailLines(context),
          if (exception.reviewerNotes != null &&
              exception.reviewerNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Reviewer notes: ${exception.reviewerNotes}',
              style: AppTypography.bodySmall(
                context,
                color: AppTheme.textSecondary,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildDetailLines(BuildContext context) {
    final details = exception.details;
    final lines = <Widget>[];

    switch (exception.exceptionType.toUpperCase()) {
      case 'HIGH_VARIANCE':
        final variance = details['variance'] ?? details['actualVariance'];
        final threshold = details['threshold'] ?? 15;
        if (variance != null) {
          lines.add(_detailLine(
            context,
            'Variance: $variance% (threshold: $threshold%)',
          ));
        }
        break;
      case 'SHORT_VISIT':
        final actual = details['duration'] ?? details['actualDuration'];
        final minimum = details['minimumDuration'] ?? details['required'];
        if (actual != null || minimum != null) {
          lines.add(_detailLine(
            context,
            'Duration: $actual (minimum: $minimum)',
          ));
        }
        break;
      case 'UNUSUAL_COST':
        final entered = details['enteredCost'] ?? details['cost'];
        final expected = details['expectedRange'] ?? details['expected'];
        if (entered != null || expected != null) {
          lines.add(_detailLine(
            context,
            'Entered: $entered • Expected: $expected',
          ));
        }
        break;
      default:
        if (details.isNotEmpty) {
          lines.add(_detailLine(context, details.toString()));
        }
    }

    return lines;
  }

  Widget _detailLine(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: AppTypography.bodySmall(
          context,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  static String _formatType(String type) {
    return type
        .toLowerCase()
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
