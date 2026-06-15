import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'bill_status.dart';
import 'status_history_entry.dart';
import 'visit_details.dart';
import 'reimbursement_breakdown.dart';
import 'bill_exception.dart';

/// Represents a reimbursement bill generated from a completed visit submission
class Bill {
  /// Unique identifier for the bill
  final String billId;
  
  /// ID of the visit this bill is for
  final String visitId;
  
  /// ID of the officer who submitted the visit
  final String officerId;
  
  /// Type of visit (PRIVATE, PUBLIC, or MIXED)
  final VisitType visitType;
  
  /// Date when the bill was submitted
  final DateTime submissionDate;
  
  /// Current status of the bill
  final BillStatus status;
  
  /// Complete history of status changes
  final List<StatusHistoryEntry> statusHistory;
  
  /// Visit-specific details and calculations
  final VisitDetails visitDetails;
  
  /// Reimbursement breakdown and amounts
  final ReimbursementBreakdown reimbursement;
  
  /// Whether this bill has any exceptions
  final bool hasExceptions;
  
  /// List of exceptions flagged on this bill
  final List<BillException> exceptions;
  
  /// Last time this bill was synced from the ERP system
  final DateTime? lastSyncTime;

  Bill({
    required this.billId,
    required this.visitId,
    required this.officerId,
    required this.visitType,
    required this.submissionDate,
    required this.status,
    required this.statusHistory,
    required this.visitDetails,
    required this.reimbursement,
    this.hasExceptions = false,
    this.exceptions = const [],
    this.lastSyncTime,
  });

  /// Create from JSON
  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      billId: json['billId'] as String,
      visitId: json['visitId'] as String,
      officerId: json['officerId'] as String,
      visitType: BillJsonParser.parseVisitType(json['visitType']),
      submissionDate: DateTime.parse(json['submissionDate'] as String),
      status: BillJsonParser.parseBillStatus(json['status']),
      statusHistory: (json['statusHistory'] as List<dynamic>)
          .map((e) => StatusHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      visitDetails: VisitDetails.fromJson(json['visitDetails'] as Map<String, dynamic>),
      reimbursement: ReimbursementBreakdown.fromJson(json['reimbursement'] as Map<String, dynamic>),
      hasExceptions: json['hasExceptions'] as bool? ?? false,
      exceptions: (json['exceptions'] as List<dynamic>?)
          ?.map((e) => BillException.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      lastSyncTime: json['lastSyncTime'] != null 
          ? DateTime.parse(json['lastSyncTime'] as String) 
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'visitId': visitId,
      'officerId': officerId,
      'visitType': visitType.toString().split('.').last,
      'submissionDate': submissionDate.toIso8601String(),
      'status': status.toString().split('.').last,
      'statusHistory': statusHistory.map((e) => e.toJson()).toList(),
      'visitDetails': visitDetails.toJson(),
      'reimbursement': reimbursement.toJson(),
      'hasExceptions': hasExceptions,
      'exceptions': exceptions.map((e) => e.toJson()).toList(),
      'lastSyncTime': lastSyncTime?.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  Bill copyWith({
    String? billId,
    String? visitId,
    String? officerId,
    VisitType? visitType,
    DateTime? submissionDate,
    BillStatus? status,
    List<StatusHistoryEntry>? statusHistory,
    VisitDetails? visitDetails,
    ReimbursementBreakdown? reimbursement,
    bool? hasExceptions,
    List<BillException>? exceptions,
    DateTime? lastSyncTime,
  }) {
    return Bill(
      billId: billId ?? this.billId,
      visitId: visitId ?? this.visitId,
      officerId: officerId ?? this.officerId,
      visitType: visitType ?? this.visitType,
      submissionDate: submissionDate ?? this.submissionDate,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      visitDetails: visitDetails ?? this.visitDetails,
      reimbursement: reimbursement ?? this.reimbursement,
      hasExceptions: hasExceptions ?? this.hasExceptions,
      exceptions: exceptions ?? this.exceptions,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
    );
  }

  /// Check if bill is pending (SUBMITTED or PENDING_REVIEW)
  bool get isPending => status == BillStatus.submitted || status == BillStatus.pendingReview;
  
  /// Check if bill is completed (APPROVED, PAID, or REJECTED)
  bool get isCompleted => status == BillStatus.approved || status == BillStatus.paid || status == BillStatus.rejected;
  
  /// Check if bill is approved (APPROVED or PAID)
  bool get isApproved => status == BillStatus.approved || status == BillStatus.paid;
  
  /// Check if bill is paid
  bool get isPaid => status == BillStatus.paid;
  
  /// Check if bill is rejected
  bool get isRejected => status == BillStatus.rejected;
}
