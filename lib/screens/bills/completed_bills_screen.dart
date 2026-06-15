import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/screens/bills/bill_list_body.dart';

/// Lists bills with status APPROVED, PAID, or REJECTED.
class CompletedBillsScreen extends ConsumerStatefulWidget {
  const CompletedBillsScreen({super.key});

  @override
  ConsumerState<CompletedBillsScreen> createState() =>
      _CompletedBillsScreenState();
}

class _CompletedBillsScreenState extends ConsumerState<CompletedBillsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    await ref.read(billBootstrapProvider.future);
    await ref.read(billProvider.notifier).fetchCompletedBills();
  }

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billProvider);
    final completed = billState.bills.where((b) => b.isCompleted).toList()
      ..sort((a, b) {
        final ad = _paymentDate(a) ?? a.submissionDate;
        final bd = _paymentDate(b) ?? b.submissionDate;
        return bd.compareTo(ad);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Bills'),
      ),
      body: BillListBody(
        bills: completed,
        emptyMessage: 'No completed bills',
        onRefresh: _load,
        onRetry: _load,
      ),
    );
  }

  static DateTime? _paymentDate(Bill bill) {
    for (final entry in bill.statusHistory.reversed) {
      if (entry.status == BillStatus.paid) return entry.timestamp;
    }
    return null;
  }
}
