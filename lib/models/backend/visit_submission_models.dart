import 'package:intl/intl.dart';

/// Represents a visit submission request sent to the backend
class VisitSubmissionRequest {
  final String visitId;
  final String officerId;
  final DateTime startTime;
  final DateTime endTime;
  final double startOdometer;
  final double endOdometer;
  final double gpsDistance;
  final List<String> photoBase64;
  final String deviceId;
  final String appVersion;
  final DateTime timestamp;
  final String? notes;
  final String? exceptionReason;
  final List<Map<String, dynamic>>? odometerHistory; // Task 20: Odometer history for mixed mode

  VisitSubmissionRequest({
    required this.visitId,
    required this.officerId,
    required this.startTime,
    required this.endTime,
    required this.startOdometer,
    required this.endOdometer,
    required this.gpsDistance,
    required this.photoBase64,
    required this.deviceId,
    required this.appVersion,
    required this.timestamp,
    this.notes,
    this.exceptionReason,
    this.odometerHistory,
  }) {
    _validate();
  }

  /// Validates the visit submission request
  void _validate() {
    if (visitId.isEmpty) {
      throw ArgumentError('Visit ID cannot be empty');
    }
    if (officerId.isEmpty) {
      throw ArgumentError('Officer ID cannot be empty');
    }
    if (startTime.isAfter(endTime)) {
      throw ArgumentError('Start time cannot be after end time');
    }
    if (startOdometer < 0) {
      throw ArgumentError('Start odometer cannot be negative');
    }
    if (endOdometer < 0) {
      throw ArgumentError('End odometer cannot be negative');
    }
    if (gpsDistance < 0) {
      throw ArgumentError('GPS distance cannot be negative');
    }
    if (deviceId.isEmpty) {
      throw ArgumentError('Device ID cannot be empty');
    }
    if (appVersion.isEmpty) {
      throw ArgumentError('App version cannot be empty');
    }
  }

  /// Checks if the request is valid
  bool get isValid =>
      visitId.isNotEmpty &&
      officerId.isNotEmpty &&
      startTime.isBefore(endTime) &&
      startOdometer >= 0 &&
      endOdometer >= 0 &&
      gpsDistance >= 0 &&
      deviceId.isNotEmpty &&
      appVersion.isNotEmpty;

  /// Converts VisitSubmissionRequest to JSON
  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'officerId': officerId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'startOdometer': startOdometer,
      'endOdometer': endOdometer,
      'gpsDistance': gpsDistance,
      'photoBase64': photoBase64,
      'deviceId': deviceId,
      'appVersion': appVersion,
      'timestamp': timestamp.toIso8601String(),
      if (notes != null) 'notes': notes,
      if (exceptionReason != null) 'exceptionReason': exceptionReason,
      if (odometerHistory != null) 'odometerHistory': odometerHistory,
    };
  }

  /// Creates VisitSubmissionRequest from JSON
  factory VisitSubmissionRequest.fromJson(Map<String, dynamic> json) {
    return VisitSubmissionRequest(
      visitId: json['visitId'] as String,
      officerId: json['officerId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      startOdometer: (json['startOdometer'] as num).toDouble(),
      endOdometer: (json['endOdometer'] as num).toDouble(),
      gpsDistance: (json['gpsDistance'] as num).toDouble(),
      photoBase64: List<String>.from(json['photoBase64'] as List<dynamic>),
      deviceId: json['deviceId'] as String,
      appVersion: json['appVersion'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String?,
      exceptionReason: json['exceptionReason'] as String?,
      odometerHistory: json['odometerHistory'] != null
          ? List<Map<String, dynamic>>.from(json['odometerHistory'] as List<dynamic>)
          : null,
    );
  }

  @override
  String toString() =>
      'VisitSubmissionRequest(visitId: $visitId, officerId: $officerId, duration: ${endTime.difference(startTime).inMinutes}min, photos: ${photoBase64.length})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitSubmissionRequest &&
          runtimeType == other.runtimeType &&
          visitId == other.visitId &&
          officerId == other.officerId &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          startOdometer == other.startOdometer &&
          endOdometer == other.endOdometer &&
          gpsDistance == other.gpsDistance &&
          photoBase64 == other.photoBase64 &&
          deviceId == other.deviceId &&
          appVersion == other.appVersion &&
          timestamp == other.timestamp &&
          notes == other.notes &&
          exceptionReason == other.exceptionReason;

  @override
  int get hashCode =>
      visitId.hashCode ^
      officerId.hashCode ^
      startTime.hashCode ^
      endTime.hashCode ^
      startOdometer.hashCode ^
      endOdometer.hashCode ^
      gpsDistance.hashCode ^
      photoBase64.hashCode ^
      deviceId.hashCode ^
      appVersion.hashCode ^
      timestamp.hashCode ^
      notes.hashCode ^
      exceptionReason.hashCode;
}

/// Represents a visit submission response from the backend
class VisitSubmissionResponse {
  final String visitId;
  final DateTime serverTimestamp;
  final String submissionId;

  VisitSubmissionResponse({
    required this.visitId,
    required this.serverTimestamp,
    required this.submissionId,
  }) {
    _validate();
  }

  /// Validates the visit submission response
  void _validate() {
    if (visitId.isEmpty) {
      throw ArgumentError('Visit ID cannot be empty');
    }
    if (submissionId.isEmpty) {
      throw ArgumentError('Submission ID cannot be empty');
    }
    if (serverTimestamp.isAfter(DateTime.now().add(Duration(seconds: 5)))) {
      throw ArgumentError('Server timestamp cannot be in the future');
    }
  }

  /// Checks if the response is valid
  bool get isValid =>
      visitId.isNotEmpty &&
      submissionId.isNotEmpty &&
      serverTimestamp.isBefore(DateTime.now().add(Duration(seconds: 5)));

  /// Converts VisitSubmissionResponse to JSON
  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'serverTimestamp': serverTimestamp.toIso8601String(),
      'submissionId': submissionId,
    };
  }

  /// Creates VisitSubmissionResponse from JSON
  factory VisitSubmissionResponse.fromJson(Map<String, dynamic> json) {
    return VisitSubmissionResponse(
      visitId: json['visitId'] as String,
      serverTimestamp: DateTime.parse(json['serverTimestamp'] as String),
      submissionId: json['submissionId'] as String,
    );
  }

  @override
  String toString() =>
      'VisitSubmissionResponse(visitId: $visitId, submissionId: $submissionId, serverTimestamp: ${DateFormat('HH:mm:ss').format(serverTimestamp)})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitSubmissionResponse &&
          runtimeType == other.runtimeType &&
          visitId == other.visitId &&
          serverTimestamp == other.serverTimestamp &&
          submissionId == other.submissionId;

  @override
  int get hashCode =>
      visitId.hashCode ^ serverTimestamp.hashCode ^ submissionId.hashCode;
}
