import 'package:tada_tracking_system/config/app_config.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/models/status_history_entry.dart';

/// UI helpers for bill payment state (including client-demo preview).
class BillUiStatus {
  BillUiStatus._();

  /// Oldest bill treated as paid on the dashboard when demo mode is on and none
  /// are actually paid yet.
  static Bill? demoPaidBillCandidate(List<Bill> bills) {
    if (!AppConfig.prototypeDemoShowLastPayment || bills.isEmpty) {
      return null;
    }
    if (bills.any((b) => b.isPaid)) return null;

    final sorted = [...bills]
      ..sort((a, b) => a.submissionDate.compareTo(b.submissionDate));
    return sorted.first;
  }

  static bool isDisplayedAsPaid(Bill bill, List<Bill> bills) {
    if (bill.isPaid) return true;
    final demo = demoPaidBillCandidate(bills);
    return demo?.billId == bill.billId;
  }

  /// Status badge / header should use this instead of [Bill.status] alone.
  static BillStatus badgeStatus(Bill bill, List<Bill> bills) {
    if (isDisplayedAsPaid(bill, bills)) return BillStatus.paid;
    return bill.status;
  }

  /// Bill id hidden from dashboard pending totals during demo preview.
  static String? demoExcludeBillId(List<Bill> bills) {
    final demo = demoPaidBillCandidate(bills);
    return demo?.billId;
  }

  /// Timeline + detail when demo marks a submitted bill as paid.
  static List<StatusHistoryEntry> statusHistoryForDisplay(
    Bill bill,
    List<Bill> bills,
  ) {
    if (!isDisplayedAsPaid(bill, bills) || bill.isPaid) {
      return bill.statusHistory;
    }

    return [
      StatusHistoryEntry(
        status: BillStatus.paid,
        timestamp: bill.submissionDate,
        source: 'demo_preview',
        notes: 'Payment processed (Complete)',
      ),
      ...bill.statusHistory,
    ];
  }

  static StatusHistoryEntry? paidHistoryEntry(Bill bill, List<Bill> bills) {
    for (final entry in bill.statusHistory.reversed) {
      if (entry.status == BillStatus.paid) return entry;
    }
    if (isDisplayedAsPaid(bill, bills)) {
      return StatusHistoryEntry(
        status: BillStatus.paid,
        timestamp: bill.submissionDate,
        source: 'demo_preview',
        notes: 'Client demo preview',
      );
    }
    return null;
  }
}
