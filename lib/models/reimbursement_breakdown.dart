/// Represents the breakdown of reimbursement amounts for a bill
class ReimbursementBreakdown {
  /// Reimbursement amount for private segments (if applicable)
  final double? privateAmount;
  
  /// Reimbursement amount for public segments (if applicable)
  final double? publicAmount;
  
  /// Total calculated reimbursement before adjustments
  final double totalAmount;
  
  /// List of adjustments applied to the reimbursement
  final List<ReimbursementAdjustment> adjustments;
  
  /// Final reimbursement amount after adjustments
  final double finalAmount;

  ReimbursementBreakdown({
    this.privateAmount,
    this.publicAmount,
    required this.totalAmount,
    this.adjustments = const [],
    required this.finalAmount,
  });

  /// Create from JSON
  factory ReimbursementBreakdown.fromJson(Map<String, dynamic> json) {
    return ReimbursementBreakdown(
      privateAmount: json['privateAmount'] != null 
          ? (json['privateAmount'] as num).toDouble() 
          : null,
      publicAmount: json['publicAmount'] != null 
          ? (json['publicAmount'] as num).toDouble() 
          : null,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      adjustments: (json['adjustments'] as List<dynamic>?)
          ?.map((e) => ReimbursementAdjustment.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      finalAmount: (json['finalAmount'] as num).toDouble(),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'privateAmount': privateAmount,
      'publicAmount': publicAmount,
      'totalAmount': totalAmount,
      'adjustments': adjustments.map((e) => e.toJson()).toList(),
      'finalAmount': finalAmount,
    };
  }
}

/// Represents an adjustment applied to the reimbursement amount
class ReimbursementAdjustment {
  /// Reason for the adjustment
  final String reason;
  
  /// Amount of the adjustment
  final double amount;
  
  /// Whether this is a deduction (true) or addition (false)
  final bool isDeduction;

  ReimbursementAdjustment({
    required this.reason,
    required this.amount,
    required this.isDeduction,
  });

  /// Create from JSON
  factory ReimbursementAdjustment.fromJson(Map<String, dynamic> json) {
    return ReimbursementAdjustment(
      reason: json['reason'] as String,
      amount: (json['amount'] as num).toDouble(),
      isDeduction: json['isDeduction'] as bool,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
      'amount': amount,
      'isDeduction': isDeduction,
    };
  }
}
