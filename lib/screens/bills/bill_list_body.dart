import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';
import 'package:tada_tracking_system/widgets/bill_card_widget.dart';

/// Shared list / loading / error / empty UI for bill screens.
class BillListBody extends ConsumerWidget {
  final List<Bill> bills;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final String emptyMessage;

  const BillListBody({
    super.key,
    required this.bills,
    required this.onRefresh,
    required this.onRetry,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billState = ref.watch(billProvider);

    if (billState.isLoading && bills.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (billState.error != null && bills.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.danger),
              const SizedBox(height: 16),
              Text(
                billState.error!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium(context),
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: AppTheme.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: AppTypography.titleMedium(context, color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ...bills.map(
            (bill) {
              final allBills = billState.bills;
              final displayStatus = BillUiStatus.badgeStatus(bill, allBills);
              return BillCardWidget(
                bill: bill,
                displayStatus: displayStatus,
                paidEntryOverride:
                    BillUiStatus.paidHistoryEntry(bill, allBills),
                onTap: () => context.push('/bills/${bill.billId}'),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
