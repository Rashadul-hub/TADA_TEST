/// Represents a validation issue or anomaly flagged during bill review
class BillException {
  /// Type of exception ('HIGH_VARIANCE', 'SHORT_VISIT', 'UNUSUAL_COST', 'MISSING_DATA')
  final String exceptionType;
  
  /// Human-readable reason explaining why the exception was flagged
  final String reason;
  
  /// Additional details specific to the exception type
  final Map<String, dynamic> details;
  
  /// Notes from the BI team reviewer (if applicable)
  final String? reviewerNotes;

  BillException({
    required this.exceptionType,
    required this.reason,
    required this.details,
    this.reviewerNotes,
  });

  /// Create from JSON
  factory BillException.fromJson(Map<String, dynamic> json) {
    return BillException(
      exceptionType: json['exceptionType'] as String,
      reason: json['reason'] as String,
      details: json['details'] as Map<String, dynamic>,
      reviewerNotes: json['reviewerNotes'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'exceptionType': exceptionType,
      'reason': reason,
      'details': details,
      'reviewerNotes': reviewerNotes,
    };
  }
}
