import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/screens/bills/bill_list_body.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';

/// Lists bills with status SUBMITTED or PENDING_REVIEW.
class PendingBillsScreen extends ConsumerStatefulWidget {
  const PendingBillsScreen({super.key});

  @override
  ConsumerState<PendingBillsScreen> createState() => _PendingBillsScreenState();
}

class _PendingBillsScreenState extends ConsumerState<PendingBillsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    await ref.read(billBootstrapProvider.future);
    await ref.read(billProvider.notifier).fetchPendingBills();
  }

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billProvider);
    final demoExcludeId = BillUiStatus.demoExcludeBillId(billState.bills);
    final pending = billState.bills
        .where(
          (b) =>
              b.isPending &&
              (demoExcludeId == null || b.billId != demoExcludeId),
        )
        .toList()
      ..sort((a, b) => b.submissionDate.compareTo(a.submissionDate));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Pending Bills'),
      ),
      body: BillListBody(
        bills: pending,
        emptyMessage: 'No pending bills',
        onRefresh: _load,
        onRetry: _load,
      ),
    );
  }
}
