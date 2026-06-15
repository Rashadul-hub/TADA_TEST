import 'package:flutter/material.dart';

/// Enum representing the status of a bill in the approval and payment workflow
enum BillStatus {
  /// Initial submission to BI system
  submitted,
  
  /// BI team reviewing (exceptions exist)
  pendingReview,
  
  /// BI team approved
  approved,
  
  /// ERP system processed payment
  paid,
  
  /// BI team rejected (rare)
  rejected,
}

extension BillStatusExtension on BillStatus {
  /// Workflow label (timeline, exports).
  String get displayName {
    switch (this) {
      case BillStatus.submitted:
        return 'Submitted';
      case BillStatus.pendingReview:
        return 'Pending Review';
      case BillStatus.approved:
        return 'Approved';
      case BillStatus.paid:
        return 'Paid';
      case BillStatus.rejected:
        return 'Rejected';
    }
  }

  /// Short officer-facing label for list cards and headers.
  String get paymentPhaseLabel {
    switch (this) {
      case BillStatus.submitted:
        return 'Pending';
      case BillStatus.pendingReview:
        return 'Pending Review';
      case BillStatus.approved:
        return 'Approved';
      case BillStatus.paid:
        return 'Paid';
      case BillStatus.rejected:
        return 'Rejected';
    }
  }

  /// True when reimbursement is still awaiting payout.
  bool get isAwaitingPayment =>
      this == BillStatus.submitted ||
      this == BillStatus.pendingReview ||
      this == BillStatus.approved;

  /// Get badge color for the status
  Color get badgeColor {
    switch (this) {
      case BillStatus.submitted:
        return Colors.amber;
      case BillStatus.pendingReview:
        return Colors.orange;
      case BillStatus.approved:
        return Colors.green;
      case BillStatus.paid:
        return Colors.blue;
      case BillStatus.rejected:
        return Colors.red;
    }
  }
}
