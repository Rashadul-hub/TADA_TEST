import 'package:tada_tracking_system/models/app_state.dart';
import 'location_data.dart';
import 'visit_segment.dart';

enum VisitStatus { active, completed, submitted, pendingReview, approved, rejected }

class Visit {
  final String id;
  final String officerId;
  final VisitType visitType;
  final VisitStatus status;
  final DateTime startTime;
  final DateTime? endTime;
  final LocationData? startLocation;
  final LocationData? endLocation;
  final List<VisitSegment> segments;
  final double? totalGpsDistance;
  final double? totalOdometerDistance;
  final double? totalPublicTransportCost;
  final double? variancePercentage;
  final bool isVarianceAcceptable;
  final double? reimbursementAmount;
  final String? exceptionReason;
  final String? notes;

  Visit({
    required this.id,
    required this.officerId,
    required this.visitType,
    required this.status,
    required this.startTime,
    this.endTime,
    this.startLocation,
    this.endLocation,
    this.segments = const [],
    this.totalGpsDistance,
    this.totalOdometerDistance,
    this.totalPublicTransportCost,
    this.variancePercentage,
    this.isVarianceAcceptable = true,
    this.reimbursementAmount,
    this.exceptionReason,
    this.notes,
  });

  Visit copyWith({
    String? id,
    String? officerId,
    VisitType? visitType,
    VisitStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    LocationData? startLocation,
    LocationData? endLocation,
    List<VisitSegment>? segments,
    double? totalGpsDistance,
    double? totalOdometerDistance,
    double? totalPublicTransportCost,
    double? variancePercentage,
    bool? isVarianceAcceptable,
    double? reimbursementAmount,
    String? exceptionReason,
    String? notes,
  }) {
    return Visit(
      id: id ?? this.id,
      officerId: officerId ?? this.officerId,
      visitType: visitType ?? this.visitType,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startLocation: startLocation ?? this.startLocation,
      endLocation: endLocation ?? this.endLocation,
      segments: segments ?? this.segments,
      totalGpsDistance: totalGpsDistance ?? this.totalGpsDistance,
      totalOdometerDistance: totalOdometerDistance ?? this.totalOdometerDistance,
      totalPublicTransportCost: totalPublicTransportCost ?? this.totalPublicTransportCost,
      variancePercentage: variancePercentage ?? this.variancePercentage,
      isVarianceAcceptable: isVarianceAcceptable ?? this.isVarianceAcceptable,
      reimbursementAmount: reimbursementAmount ?? this.reimbursementAmount,
      exceptionReason: exceptionReason ?? this.exceptionReason,
      notes: notes ?? this.notes,
    );
  }

  Duration get totalDuration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }

  double get averageSpeed {
    if (totalGpsDistance == null || totalGpsDistance == 0) return 0;
    final durationInHours = totalDuration.inSeconds / 3600;
    if (durationInHours == 0) return 0;
    return totalGpsDistance! / durationInHours;
  }
  
  /// Computed property for total public transport cost
  /// For Public Mode: uses the single totalPublicTransportCost field
  /// For Mixed Mode: sums all public segment costs from cost entries
  double get computedPublicTransportCost {
    if (visitType == VisitType.public) {
      // For public mode, use the stored field value
      return totalPublicTransportCost ?? 0.0;
    } else if (visitType == VisitType.mixed) {
      final fromSegments = segments
          .where((segment) => segment.segmentType == VisitType.public)
          .fold(0.0, (sum, segment) {
        if (segment.totalPublicCost > 0) return sum + segment.totalPublicCost;
        return sum + (segment.publicTransportCost ?? 0);
      });
      if (fromSegments > 0) return fromSegments;
      return totalPublicTransportCost ?? 0.0;
    }
    return 0.0;
  }

  // Additional properties for compatibility
  double get totalDistance => totalGpsDistance ?? 0.0;
  String get mode => visitType.toString().split('.').last;
  int get duration => totalDuration.inSeconds;
}
