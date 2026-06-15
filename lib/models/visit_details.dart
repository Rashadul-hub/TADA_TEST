import 'odometer_history_entry.dart';

/// Represents visit-specific information for a bill
class VisitDetails {
  /// Visit start time
  final DateTime startTime;
  
  /// Visit end time
  final DateTime endTime;
  
  /// Visit duration in seconds
  final int duration;
  
  /// Starting odometer reading (private and mixed modes)
  final double? startOdometer;
  
  /// Ending odometer reading (private and mixed modes)
  final double? endOdometer;
  
  /// Distance calculated from odometer readings (private and mixed modes)
  final double? odometerDistance;
  
  /// Total GPS distance for all segments
  final double? totalGpsDistance;
  
  /// GPS distance for private segments only (mixed mode)
  final double? privateGpsDistance;
  
  /// GPS distance for public segments only (mixed mode)
  final double? publicGpsDistance;
  
  /// Variance percentage between odometer and GPS distance
  final double? variance;
  
  /// Number of private segments (mixed mode)
  final int? privateSegments;
  
  /// Number of public segments (mixed mode)
  final int? publicSegments;
  
  /// Complete odometer history with mode switches (mixed mode)
  final List<OdometerHistoryEntry>? odometerHistory;
  
  /// Path to starting odometer photo (private and mixed modes)
  final String? startOdometerImagePath;
  
  /// Path to ending odometer photo (private and mixed modes)
  final String? endOdometerImagePath;
  
  /// Path to receipt photo (public mode)
  final String? receiptImagePath;

  VisitDetails({
    required this.startTime,
    required this.endTime,
    required this.duration,
    this.startOdometer,
    this.endOdometer,
    this.odometerDistance,
    this.totalGpsDistance,
    this.privateGpsDistance,
    this.publicGpsDistance,
    this.variance,
    this.privateSegments,
    this.publicSegments,
    this.odometerHistory,
    this.startOdometerImagePath,
    this.endOdometerImagePath,
    this.receiptImagePath,
  });

  /// Create from JSON
  factory VisitDetails.fromJson(Map<String, dynamic> json) {
    return VisitDetails(
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      duration: json['duration'] as int,
      startOdometer: json['startOdometer'] != null 
          ? (json['startOdometer'] as num).toDouble() 
          : null,
      endOdometer: json['endOdometer'] != null 
          ? (json['endOdometer'] as num).toDouble() 
          : null,
      odometerDistance: json['odometerDistance'] != null 
          ? (json['odometerDistance'] as num).toDouble() 
          : null,
      totalGpsDistance: json['totalGpsDistance'] != null 
          ? (json['totalGpsDistance'] as num).toDouble() 
          : null,
      privateGpsDistance: json['privateGpsDistance'] != null 
          ? (json['privateGpsDistance'] as num).toDouble() 
          : null,
      publicGpsDistance: json['publicGpsDistance'] != null 
          ? (json['publicGpsDistance'] as num).toDouble() 
          : null,
      variance: json['variance'] != null 
          ? (json['variance'] as num).toDouble() 
          : null,
      privateSegments: json['privateSegments'] as int?,
      publicSegments: json['publicSegments'] as int?,
      odometerHistory: (json['odometerHistory'] as List<dynamic>?)
          ?.map((e) => OdometerHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      startOdometerImagePath: json['startOdometerImagePath'] as String?,
      endOdometerImagePath: json['endOdometerImagePath'] as String?,
      receiptImagePath: json['receiptImagePath'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'duration': duration,
      'startOdometer': startOdometer,
      'endOdometer': endOdometer,
      'odometerDistance': odometerDistance,
      'totalGpsDistance': totalGpsDistance,
      'privateGpsDistance': privateGpsDistance,
      'publicGpsDistance': publicGpsDistance,
      'variance': variance,
      'privateSegments': privateSegments,
      'publicSegments': publicSegments,
      'odometerHistory': odometerHistory?.map((e) => e.toJson()).toList(),
      'startOdometerImagePath': startOdometerImagePath,
      'endOdometerImagePath': endOdometerImagePath,
      'receiptImagePath': receiptImagePath,
    };
  }

  /// Check if variance is within acceptable threshold (15%)
  bool get hasAcceptableVariance => variance != null && variance! <= 15.0;
}
