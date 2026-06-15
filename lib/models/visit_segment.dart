import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/public_segment_cost.dart';

class VisitSegment {
  final String id;
  final VisitType segmentType;
  final DateTime startTime;
  final DateTime? endTime;
  final double? odometerStart;
  final double? odometerEnd;
  final double? gpsDistance;
  final double? odometerDistance;
  final double? publicTransportCost;
  final String? startOdometerImage;
  final String? endOdometerImage;
  final bool isActive;
  final bool isVerified;
  
  // Mode switch tracking fields
  final double? switchOdometer;
  final double? switchLatitude;
  final double? switchLongitude;
  final DateTime? switchTimestamp;
  
  // Multiple cost entries for public segments
  final List<PublicSegmentCost> publicCosts;

  VisitSegment({
    required this.id,
    required this.segmentType,
    required this.startTime,
    this.endTime,
    this.odometerStart,
    this.odometerEnd,
    this.gpsDistance = 0.0,
    this.odometerDistance = 0.0,
    this.publicTransportCost = 0.0,
    this.startOdometerImage,
    this.endOdometerImage,
    this.isActive = true,
    this.isVerified = false,
    this.switchOdometer,
    this.switchLatitude,
    this.switchLongitude,
    this.switchTimestamp,
    this.publicCosts = const [],
  });
  
  /// Computed property: total cost from all cost entries
  double get totalPublicCost => publicCosts.fold(0.0, (sum, cost) => sum + cost.amount);

  VisitSegment copyWith({
    String? id,
    VisitType? segmentType,
    DateTime? startTime,
    DateTime? endTime,
    double? odometerStart,
    double? odometerEnd,
    double? gpsDistance,
    double? odometerDistance,
    double? publicTransportCost,
    String? startOdometerImage,
    String? endOdometerImage,
    bool? isActive,
    bool? isVerified,
    double? switchOdometer,
    double? switchLatitude,
    double? switchLongitude,
    DateTime? switchTimestamp,
    List<PublicSegmentCost>? publicCosts,
  }) {
    return VisitSegment(
      id: id ?? this.id,
      segmentType: segmentType ?? this.segmentType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      odometerStart: odometerStart ?? this.odometerStart,
      odometerEnd: odometerEnd ?? this.odometerEnd,
      gpsDistance: gpsDistance ?? this.gpsDistance,
      odometerDistance: odometerDistance ?? this.odometerDistance,
      publicTransportCost: publicTransportCost ?? this.publicTransportCost,
      startOdometerImage: startOdometerImage ?? this.startOdometerImage,
      endOdometerImage: endOdometerImage ?? this.endOdometerImage,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      switchOdometer: switchOdometer ?? this.switchOdometer,
      switchLatitude: switchLatitude ?? this.switchLatitude,
      switchLongitude: switchLongitude ?? this.switchLongitude,
      switchTimestamp: switchTimestamp ?? this.switchTimestamp,
      publicCosts: publicCosts ?? this.publicCosts,
    );
  }

  /// Convert to JSON for backend submission
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'segmentType': segmentType.toString().split('.').last,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'odometerStart': odometerStart,
      'odometerEnd': odometerEnd,
      'gpsDistance': gpsDistance,
      'odometerDistance': odometerDistance,
      'publicTransportCost': publicTransportCost,
      'startOdometerImage': startOdometerImage,
      'endOdometerImage': endOdometerImage,
      'isActive': isActive,
      'isVerified': isVerified,
      'switchOdometer': switchOdometer,
      'switchLatitude': switchLatitude,
      'switchLongitude': switchLongitude,
      'switchTimestamp': switchTimestamp?.toIso8601String(),
      'publicCosts': publicCosts.map((cost) => cost.toJson()).toList(),
      'totalPublicCost': totalPublicCost,
    };
  }

  /// Create from JSON
  factory VisitSegment.fromJson(Map<String, dynamic> json) {
    return VisitSegment(
      id: json['id'] as String,
      segmentType: VisitType.values.firstWhere(
        (e) => e.toString().split('.').last == json['segmentType'],
      ),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime'] as String) : null,
      odometerStart: json['odometerStart'] != null ? (json['odometerStart'] as num).toDouble() : null,
      odometerEnd: json['odometerEnd'] != null ? (json['odometerEnd'] as num).toDouble() : null,
      gpsDistance: json['gpsDistance'] != null ? (json['gpsDistance'] as num).toDouble() : 0.0,
      odometerDistance: json['odometerDistance'] != null ? (json['odometerDistance'] as num).toDouble() : 0.0,
      publicTransportCost: json['publicTransportCost'] != null ? (json['publicTransportCost'] as num).toDouble() : 0.0,
      startOdometerImage: json['startOdometerImage'] as String?,
      endOdometerImage: json['endOdometerImage'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isVerified: json['isVerified'] as bool? ?? false,
      switchOdometer: json['switchOdometer'] != null ? (json['switchOdometer'] as num).toDouble() : null,
      switchLatitude: json['switchLatitude'] != null ? (json['switchLatitude'] as num).toDouble() : null,
      switchLongitude: json['switchLongitude'] != null ? (json['switchLongitude'] as num).toDouble() : null,
      switchTimestamp: json['switchTimestamp'] != null ? DateTime.parse(json['switchTimestamp'] as String) : null,
      publicCosts: (json['publicCosts'] as List<dynamic>?)
          ?.map((e) => PublicSegmentCost.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  double get variance {
    if (odometerDistance == null || gpsDistance == null || gpsDistance == 0) return 0;
    return ((odometerDistance! - gpsDistance!).abs() / gpsDistance!) * 100;
  }
}
