import 'package:intl/intl.dart';

/// Represents a single GPS location point collected during a visit
class LocationPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.accuracy,
  }) {
    _validate();
  }

  /// Validates the location point data
  void _validate() {
    if (latitude < -90 || latitude > 90) {
      throw ArgumentError('Latitude must be between -90 and 90, got $latitude');
    }
    if (longitude < -180 || longitude > 180) {
      throw ArgumentError('Longitude must be between -180 and 180, got $longitude');
    }
    if (accuracy < 0) {
      throw ArgumentError('Accuracy must be non-negative, got $accuracy');
    }
  }

  /// Converts LocationPoint to JSON
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'accuracy': accuracy,
    };
  }

  /// Creates LocationPoint from JSON
  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      accuracy: (json['accuracy'] as num).toDouble(),
    );
  }

  @override
  String toString() =>
      'LocationPoint(lat: $latitude, lng: $longitude, time: ${DateFormat('HH:mm:ss').format(timestamp)}, accuracy: ${accuracy.toStringAsFixed(2)}m)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationPoint &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          timestamp == other.timestamp &&
          accuracy == other.accuracy;

  @override
  int get hashCode =>
      latitude.hashCode ^ longitude.hashCode ^ timestamp.hashCode ^ accuracy.hashCode;
}

/// Represents a GPS verification request sent to the backend
class GpsVerificationRequest {
  final List<LocationPoint> points;
  final String visitId;
  final DateTime submittedAt;

  GpsVerificationRequest({
    required this.points,
    required this.visitId,
    required this.submittedAt,
  }) {
    _validate();
  }

  /// Validates the GPS verification request
  void _validate() {
    if (points.isEmpty) {
      throw ArgumentError('Location points list cannot be empty');
    }
    if (visitId.isEmpty) {
      throw ArgumentError('Visit ID cannot be empty');
    }
  }

  /// Converts GpsVerificationRequest to JSON
  Map<String, dynamic> toJson() {
    return {
      'points': points.map((p) => p.toJson()).toList(),
      'visitId': visitId,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }

  /// Creates GpsVerificationRequest from JSON
  factory GpsVerificationRequest.fromJson(Map<String, dynamic> json) {
    final pointsList = (json['points'] as List<dynamic>)
        .map((p) => LocationPoint.fromJson(p as Map<String, dynamic>))
        .toList();

    return GpsVerificationRequest(
      points: pointsList,
      visitId: json['visitId'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }

  @override
  String toString() =>
      'GpsVerificationRequest(visitId: $visitId, points: ${points.length}, submittedAt: ${DateFormat('HH:mm:ss').format(submittedAt)})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GpsVerificationRequest &&
          runtimeType == other.runtimeType &&
          points == other.points &&
          visitId == other.visitId &&
          submittedAt == other.submittedAt;

  @override
  int get hashCode => points.hashCode ^ visitId.hashCode ^ submittedAt.hashCode;
}

/// Represents the outcome of GPS verification from the backend
class GeoVerifyOutcome {
  final double acceptedDistanceKm;
  final int pointCount;
  final DateTime verifiedAt;
  final String verificationId;

  GeoVerifyOutcome({
    required this.acceptedDistanceKm,
    required this.pointCount,
    required this.verifiedAt,
    required this.verificationId,
  }) {
    _validate();
  }

  /// Validates the GPS verification outcome
  void _validate() {
    if (acceptedDistanceKm < 0 || acceptedDistanceKm > 500) {
      throw ArgumentError(
          'Accepted distance must be between 0 and 500 km, got $acceptedDistanceKm');
    }
    if (pointCount <= 0) {
      throw ArgumentError('Point count must be greater than 0, got $pointCount');
    }
    if (verifiedAt.isAfter(DateTime.now().add(Duration(seconds: 5)))) {
      throw ArgumentError('Verified timestamp cannot be in the future');
    }
    if (verificationId.isEmpty) {
      throw ArgumentError('Verification ID cannot be empty');
    }
  }

  /// Checks if the outcome is valid
  bool get isValid =>
      acceptedDistanceKm >= 0 &&
      acceptedDistanceKm <= 500 &&
      pointCount > 0 &&
      verifiedAt.isBefore(DateTime.now().add(Duration(seconds: 5))) &&
      verificationId.isNotEmpty;

  /// Converts GeoVerifyOutcome to JSON
  Map<String, dynamic> toJson() {
    return {
      'acceptedDistanceKm': acceptedDistanceKm,
      'pointCount': pointCount,
      'verifiedAt': verifiedAt.toIso8601String(),
      'verificationId': verificationId,
    };
  }

  /// Creates GeoVerifyOutcome from JSON
  factory GeoVerifyOutcome.fromJson(Map<String, dynamic> json) {
    return GeoVerifyOutcome(
      acceptedDistanceKm: (json['acceptedDistanceKm'] as num).toDouble(),
      pointCount: json['pointCount'] as int,
      verifiedAt: DateTime.parse(json['verifiedAt'] as String),
      verificationId: json['verificationId'] as String,
    );
  }

  @override
  String toString() =>
      'GeoVerifyOutcome(distance: ${acceptedDistanceKm.toStringAsFixed(2)} km, points: $pointCount, verifiedAt: ${DateFormat('HH:mm:ss').format(verifiedAt)}, id: $verificationId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoVerifyOutcome &&
          runtimeType == other.runtimeType &&
          acceptedDistanceKm == other.acceptedDistanceKm &&
          pointCount == other.pointCount &&
          verifiedAt == other.verifiedAt &&
          verificationId == other.verificationId;

  @override
  int get hashCode =>
      acceptedDistanceKm.hashCode ^
      pointCount.hashCode ^
      verifiedAt.hashCode ^
      verificationId.hashCode;
}
