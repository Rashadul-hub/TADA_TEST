import 'package:tada_tracking_system/services/bill_validator.dart';
import 'bill_status.dart';

/// Represents a single entry in the bill status history timeline
class StatusHistoryEntry {
  /// The status at this point in history
  final BillStatus status;
  
  /// When this status change occurred
  final DateTime timestamp;
  
  /// Source system that made the change ('mobile_app', 'bi_system', 'erp_system')
  final String source;
  
  /// Name or ID of the person who reviewed (if applicable)
  final String? reviewedBy;
  
  /// Additional notes or comments about this status change
  final String? notes;
  
  /// Payment reference number (only for paid status)
  final String? paymentReference;

  StatusHistoryEntry({
    required this.status,
    required this.timestamp,
    required this.source,
    this.reviewedBy,
    this.notes,
    this.paymentReference,
  });

  /// Create from JSON
  factory StatusHistoryEntry.fromJson(Map<String, dynamic> json) {
    return StatusHistoryEntry(
      status: BillJsonParser.parseBillStatus(json['status']),
      timestamp: DateTime.parse(json['timestamp'] as String),
      source: json['source'] as String,
      reviewedBy: json['reviewedBy'] as String?,
      notes: json['notes'] as String?,
      paymentReference: json['paymentReference'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'source': source,
      'reviewedBy': reviewedBy,
      'notes': notes,
      'paymentReference': paymentReference,
    };
  }
}
