/// Data models for BI verification API requests and responses

/// Request model for submitting a visit for BI verification
class BiVerificationRequest {
  final String visitId;
  final double variance;
  final double gpsDistance;
  final double odometerDistance;
  final DateTime submittedAt;

  BiVerificationRequest({
    required this.visitId,
    required this.variance,
    required this.gpsDistance,
    required this.odometerDistance,
    required this.submittedAt,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'variance': variance,
      'gpsDistance': gpsDistance,
      'odometerDistance': odometerDistance,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }

  /// Create from JSON response
  factory BiVerificationRequest.fromJson(Map<String, dynamic> json) {
    return BiVerificationRequest(
      visitId: json['visitId'] as String,
      variance: (json['variance'] as num).toDouble(),
      gpsDistance: (json['gpsDistance'] as num).toDouble(),
      odometerDistance: (json['odometerDistance'] as num).toDouble(),
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BiVerificationRequest &&
        other.visitId == visitId &&
        other.variance == variance &&
        other.gpsDistance == gpsDistance &&
        other.odometerDistance == odometerDistance &&
        other.submittedAt == submittedAt;
  }

  @override
  int get hashCode {
    return visitId.hashCode ^
        variance.hashCode ^
        gpsDistance.hashCode ^
        odometerDistance.hashCode ^
        submittedAt.hashCode;
  }
}

/// Response model for BI verification submission
class BiVerificationOutcome {
  final String visitId;
  final bool autoApproved;
  final double? reimbursementAmount;
  final String status; // 'approved', 'rejected', 'pending_review'
  final String? rejectionReason;
  final DateTime verifiedAt;

  BiVerificationOutcome({
    required this.visitId,
    required this.autoApproved,
    this.reimbursementAmount,
    required this.status,
    this.rejectionReason,
    required this.verifiedAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'autoApproved': autoApproved,
      'reimbursementAmount': reimbursementAmount,
      'status': status,
      'rejectionReason': rejectionReason,
      'verifiedAt': verifiedAt.toIso8601String(),
    };
  }

  /// Create from JSON response
  factory BiVerificationOutcome.fromJson(Map<String, dynamic> json) {
    return BiVerificationOutcome(
      visitId: json['visitId'] as String,
      autoApproved: json['autoApproved'] as bool,
      reimbursementAmount: json['reimbursementAmount'] != null
          ? (json['reimbursementAmount'] as num).toDouble()
          : null,
      status: json['status'] as String,
      rejectionReason: json['rejectionReason'] as String?,
      verifiedAt: DateTime.parse(json['verifiedAt'] as String),
    );
  }

  /// Validate the outcome data
  bool get isValid {
    // Status must be one of the valid values
    if (!['approved', 'rejected', 'pending_review'].contains(status)) {
      return false;
    }

    // Visit ID must not be empty
    if (visitId.isEmpty) {
      return false;
    }

    // Reimbursement amount must be non-negative if present
    if (reimbursementAmount != null && reimbursementAmount! < 0) {
      return false;
    }

    // Verified at must not be in the future (allow 5 second tolerance)
    if (verifiedAt.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      return false;
    }

    return true;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BiVerificationOutcome &&
        other.visitId == visitId &&
        other.autoApproved == autoApproved &&
        other.reimbursementAmount == reimbursementAmount &&
        other.status == status &&
        other.rejectionReason == rejectionReason &&
        other.verifiedAt == verifiedAt;
  }

  @override
  int get hashCode {
    return visitId.hashCode ^
        autoApproved.hashCode ^
        reimbursementAmount.hashCode ^
        status.hashCode ^
        rejectionReason.hashCode ^
        verifiedAt.hashCode;
  }
}

/// Response model for verification status query
class VerificationStatus {
  final String visitId;
  final String status; // 'approved', 'rejected', 'pending_review', 'not_found'
  final double? reimbursementAmount;
  final String? rejectionReason;
  final DateTime? verifiedAt;
  final DateTime queriedAt;

  VerificationStatus({
    required this.visitId,
    required this.status,
    this.reimbursementAmount,
    this.rejectionReason,
    this.verifiedAt,
    required this.queriedAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'status': status,
      'reimbursementAmount': reimbursementAmount,
      'rejectionReason': rejectionReason,
      'verifiedAt': verifiedAt?.toIso8601String(),
      'queriedAt': queriedAt.toIso8601String(),
    };
  }

  /// Create from JSON response
  factory VerificationStatus.fromJson(Map<String, dynamic> json) {
    return VerificationStatus(
      visitId: json['visitId'] as String,
      status: json['status'] as String,
      reimbursementAmount: json['reimbursementAmount'] != null
          ? (json['reimbursementAmount'] as num).toDouble()
          : null,
      rejectionReason: json['rejectionReason'] as String?,
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'] as String)
          : null,
      queriedAt: DateTime.parse(json['queriedAt'] as String),
    );
  }

  /// Validate the status data
  bool get isValid {
    // Status must be one of the valid values
    if (!['approved', 'rejected', 'pending_review', 'not_found']
        .contains(status)) {
      return false;
    }

    // Visit ID must not be empty
    if (visitId.isEmpty) {
      return false;
    }

    // Reimbursement amount must be non-negative if present
    if (reimbursementAmount != null && reimbursementAmount! < 0) {
      return false;
    }

    // Queried at must not be in the future (allow 5 second tolerance)
    if (queriedAt.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      return false;
    }

    // Verified at must not be in the future if present
    if (verifiedAt != null &&
        verifiedAt!.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      return false;
    }

    return true;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VerificationStatus &&
        other.visitId == visitId &&
        other.status == status &&
        other.reimbursementAmount == reimbursementAmount &&
        other.rejectionReason == rejectionReason &&
        other.verifiedAt == verifiedAt &&
        other.queriedAt == queriedAt;
  }

  @override
  int get hashCode {
    return visitId.hashCode ^
        status.hashCode ^
        reimbursementAmount.hashCode ^
        rejectionReason.hashCode ^
        verifiedAt.hashCode ^
        queriedAt.hashCode;
  }
}
