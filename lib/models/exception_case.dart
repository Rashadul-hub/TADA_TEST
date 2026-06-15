enum ExceptionType {
  distanceMismatch,
  odometerInvalid,
  suspiciousRoute,
  locationAnomaly,
  photoValidationFailed,
  missingRequiredData,
  odometerContinuityError,
  speedAnomaly,
}

enum ExceptionStatus { pending, underReview, approved, rejected, resolved }

extension ExceptionStatusExtension on ExceptionStatus {
  String toUpperCase() {
    switch (this) {
      case ExceptionStatus.pending:
        return 'PENDING';
      case ExceptionStatus.underReview:
        return 'UNDER REVIEW';
      case ExceptionStatus.approved:
        return 'APPROVED';
      case ExceptionStatus.rejected:
        return 'REJECTED';
      case ExceptionStatus.resolved:
        return 'RESOLVED';
    }
  }
}

class ExceptionCase {
  final String id;
  final String visitId;
  final String officerId;
  final ExceptionType exceptionType;
  final ExceptionStatus status;
  final String description;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? reviewerNotes;
  final String? reviewerId;
  final Map<String, dynamic>? additionalData;

  ExceptionCase({
    required this.id,
    required this.visitId,
    required this.officerId,
    required this.exceptionType,
    required this.status,
    required this.description,
    required this.createdAt,
    this.resolvedAt,
    this.reviewerNotes,
    this.reviewerId,
    this.additionalData,
  });

  ExceptionCase copyWith({
    String? id,
    String? visitId,
    String? officerId,
    ExceptionType? exceptionType,
    ExceptionStatus? status,
    String? description,
    DateTime? createdAt,
    DateTime? resolvedAt,
    String? reviewerNotes,
    String? reviewerId,
    Map<String, dynamic>? additionalData,
  }) {
    return ExceptionCase(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      officerId: officerId ?? this.officerId,
      exceptionType: exceptionType ?? this.exceptionType,
      status: status ?? this.status,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      reviewerNotes: reviewerNotes ?? this.reviewerNotes,
      reviewerId: reviewerId ?? this.reviewerId,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  String get exceptionTypeLabel {
    switch (exceptionType) {
      case ExceptionType.distanceMismatch:
        return 'Distance Mismatch';
      case ExceptionType.odometerInvalid:
        return 'Invalid Odometer Reading';
      case ExceptionType.suspiciousRoute:
        return 'Suspicious Route';
      case ExceptionType.locationAnomaly:
        return 'Location Anomaly';
      case ExceptionType.photoValidationFailed:
        return 'Photo Validation Failed';
      case ExceptionType.missingRequiredData:
        return 'Missing Required Data';
      case ExceptionType.odometerContinuityError:
        return 'Odometer Continuity Error';
      case ExceptionType.speedAnomaly:
        return 'Speed Anomaly';
    }
  }

  String get statusLabel {
    switch (status) {
      case ExceptionStatus.pending:
        return 'Pending';
      case ExceptionStatus.underReview:
        return 'Under Review';
      case ExceptionStatus.approved:
        return 'Approved';
      case ExceptionStatus.rejected:
        return 'Rejected';
      case ExceptionStatus.resolved:
        return 'Resolved';
    }
  }

  // Additional properties for compatibility
  String get type => exceptionTypeLabel;
  double get claimedAmount => additionalData?['claimedAmount'] ?? 0.0;
  double get approvedAmount => additionalData?['approvedAmount'] ?? 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'visitId': visitId,
      'officerId': officerId,
      'exceptionType': exceptionType.toString(),
      'status': status.toString(),
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'reviewerNotes': reviewerNotes,
      'reviewerId': reviewerId,
      'additionalData': additionalData,
    };
  }

  factory ExceptionCase.fromMap(Map<String, dynamic> map) {
    return ExceptionCase(
      id: map['id'] ?? '',
      visitId: map['visitId'] ?? '',
      officerId: map['officerId'] ?? '',
      exceptionType: _parseExceptionType(map['exceptionType']),
      status: _parseExceptionStatus(map['status']),
      description: map['description'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      resolvedAt: map['resolvedAt'] != null ? DateTime.parse(map['resolvedAt']) : null,
      reviewerNotes: map['reviewerNotes'],
      reviewerId: map['reviewerId'],
      additionalData: map['additionalData'],
    );
  }

  static ExceptionType _parseExceptionType(String? value) {
    if (value == null) return ExceptionType.distanceMismatch;
    if (value.contains('distanceMismatch')) return ExceptionType.distanceMismatch;
    if (value.contains('odometerInvalid')) return ExceptionType.odometerInvalid;
    if (value.contains('suspiciousRoute')) return ExceptionType.suspiciousRoute;
    if (value.contains('locationAnomaly')) return ExceptionType.locationAnomaly;
    if (value.contains('photoValidationFailed')) return ExceptionType.photoValidationFailed;
    if (value.contains('missingRequiredData')) return ExceptionType.missingRequiredData;
    if (value.contains('odometerContinuityError')) return ExceptionType.odometerContinuityError;
    if (value.contains('speedAnomaly')) return ExceptionType.speedAnomaly;
    return ExceptionType.distanceMismatch;
  }

  static ExceptionStatus _parseExceptionStatus(String? value) {
    if (value == null) return ExceptionStatus.pending;
    if (value.contains('pending')) return ExceptionStatus.pending;
    if (value.contains('underReview')) return ExceptionStatus.underReview;
    if (value.contains('approved')) return ExceptionStatus.approved;
    if (value.contains('rejected')) return ExceptionStatus.rejected;
    if (value.contains('resolved')) return ExceptionStatus.resolved;
    return ExceptionStatus.pending;
  }
}
