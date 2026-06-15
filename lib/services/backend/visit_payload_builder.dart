import 'dart:convert';
import 'dart:io';
import 'package:tada_tracking_system/models/backend/visit_submission_models.dart';

/// Builds and validates visit submission payloads
class VisitPayloadBuilder {
  static const int maxPayloadSizeBytes = 50 * 1024 * 1024; // 50 MB

  /// Builds a visit submission payload from visit data and photo paths
  /// 
  /// Parameters:
  ///   - visitId: Unique visit identifier
  ///   - officerId: Officer who conducted the visit
  ///   - startTime: Visit start time
  ///   - endTime: Visit end time
  ///   - startOdometer: Odometer reading at start
  ///   - endOdometer: Odometer reading at end
  ///   - gpsDistance: Distance calculated from GPS trail
  ///   - photoPaths: List of file paths to photos
  ///   - deviceId: Device identifier
  ///   - appVersion: Application version
  ///   - notes: Optional visit notes
  ///   - exceptionReason: Optional exception reason
  ///
  /// Returns: VisitSubmissionRequest with all fields populated
  /// Throws: ArgumentError if validation fails
  Future<VisitSubmissionRequest> buildPayload({
    required String visitId,
    required String officerId,
    required DateTime startTime,
    required DateTime endTime,
    required double startOdometer,
    required double endOdometer,
    required double gpsDistance,
    required List<String> photoPaths,
    required String deviceId,
    required String appVersion,
    String? notes,
    String? exceptionReason,
  }) async {
    // Encode photos to base64
    final photoBase64 = await _encodePhotos(photoPaths);

    // Create payload
    final payload = VisitSubmissionRequest(
      visitId: visitId,
      officerId: officerId,
      startTime: startTime,
      endTime: endTime,
      startOdometer: startOdometer,
      endOdometer: endOdometer,
      gpsDistance: gpsDistance,
      photoBase64: photoBase64,
      deviceId: deviceId,
      appVersion: appVersion,
      timestamp: DateTime.now(),
      notes: notes,
      exceptionReason: exceptionReason,
    );

    // Validate payload
    _validatePayload(payload);

    // Check payload size
    _checkPayloadSize(payload);

    return payload;
  }

  /// Encodes photo files to base64 strings
  Future<List<String>> _encodePhotos(List<String> photoPaths) async {
    final encodedPhotos = <String>[];

    for (final path in photoPaths) {
      final file = File(path);
      if (!file.existsSync()) {
        throw ArgumentError('Photo file not found: $path');
      }

      final bytes = await file.readAsBytes();
      final base64 = base64Encode(bytes);
      encodedPhotos.add(base64);
    }

    return encodedPhotos;
  }

  /// Validates the visit submission payload
  /// Throws: ArgumentError if validation fails
  void _validatePayload(VisitSubmissionRequest payload) {
    // Check all required fields are present
    if (payload.visitId.isEmpty) {
      throw ArgumentError('Visit ID is required');
    }
    if (payload.officerId.isEmpty) {
      throw ArgumentError('Officer ID is required');
    }
    if (payload.deviceId.isEmpty) {
      throw ArgumentError('Device ID is required');
    }
    if (payload.appVersion.isEmpty) {
      throw ArgumentError('App version is required');
    }

    // Check time validity
    if (payload.startTime.isAfter(payload.endTime)) {
      throw ArgumentError('Start time cannot be after end time');
    }

    // Check distance values
    if (payload.startOdometer < 0) {
      throw ArgumentError('Start odometer cannot be negative');
    }
    if (payload.endOdometer < 0) {
      throw ArgumentError('End odometer cannot be negative');
    }
    if (payload.gpsDistance < 0) {
      throw ArgumentError('GPS distance cannot be negative');
    }

    // Check photos are present
    if (payload.photoBase64.isEmpty) {
      throw ArgumentError('At least one photo is required');
    }
  }

  /// Checks if payload size is within limits
  /// Throws: ArgumentError if payload exceeds size limit
  void _checkPayloadSize(VisitSubmissionRequest payload) {
    final json = payload.toJson();
    final jsonString = jsonEncode(json);
    final sizeBytes = utf8.encode(jsonString).length;

    if (sizeBytes > maxPayloadSizeBytes) {
      throw ArgumentError(
          'Payload size (${(sizeBytes / 1024 / 1024).toStringAsFixed(2)} MB) exceeds limit (50 MB)');
    }
  }

  /// Pretty prints a visit submission payload to JSON
  /// Ensures round-trip serialization compatibility
  Map<String, dynamic> prettyPrint(VisitSubmissionRequest payload) {
    return payload.toJson();
  }

  /// Validates round-trip serialization
  /// Constructs payload, serializes, and deserializes to ensure equivalence
  bool validateRoundTrip(VisitSubmissionRequest originalPayload) {
    try {
      // Serialize to JSON
      final json = prettyPrint(originalPayload);

      // Deserialize from JSON
      final reconstructed = VisitSubmissionRequest.fromJson(json);

      // Compare results
      return originalPayload == reconstructed;
    } catch (e) {
      return false;
    }
  }

  /// Builds a mixed mode visit submission payload with odometer history
  /// 
  /// Parameters:
  ///   - visitId: Unique visit identifier
  ///   - officerId: Officer who conducted the visit
  ///   - startTime: Visit start time
  ///   - endTime: Visit end time
  ///   - startOdometer: Odometer reading at start
  ///   - endOdometer: Odometer reading at end
  ///   - gpsDistance: Distance calculated from GPS trail
  ///   - photoPaths: List of file paths to photos
  ///   - deviceId: Device identifier
  ///   - appVersion: Application version
  ///   - odometerHistory: List of odometer history entries
  ///   - notes: Optional visit notes
  ///   - exceptionReason: Optional exception reason
  ///
  /// Returns: VisitSubmissionRequest with odometer history
  /// Throws: ArgumentError if validation fails
  Future<VisitSubmissionRequest> buildMixedModePayload({
    required String visitId,
    required String officerId,
    required DateTime startTime,
    required DateTime endTime,
    required double startOdometer,
    required double endOdometer,
    required double gpsDistance,
    required List<String> photoPaths,
    required String deviceId,
    required String appVersion,
    required List<Map<String, dynamic>> odometerHistory,
    String? notes,
    String? exceptionReason,
  }) async {
    // Task 20.3: Validate odometer history
    if (odometerHistory.isEmpty) {
      throw ArgumentError('Odometer history cannot be empty');
    }
    
    if (odometerHistory.length < 2) {
      throw ArgumentError('Odometer history must have at least 2 entries (start and end)');
    }
    
    // Task 20.4: Log odometer history payload
    print('═══════════════════════════════════════════════════════════════');
    print('📊 BUILDING MIXED MODE PAYLOAD WITH ODOMETER HISTORY');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 Visit ID: $visitId');
    print('📍 Odometer History Entries: ${odometerHistory.length}');
    for (var i = 0; i < odometerHistory.length; i++) {
      final entry = odometerHistory[i];
      print('   ${i + 1}. ${entry['eventType']}: ${entry['odometer']} km at ${entry['timestamp']}');
    }
    print('═══════════════════════════════════════════════════════════════');
    
    // Use the existing buildPayload method and add odometer history
    final basePayload = await buildPayload(
      visitId: visitId,
      officerId: officerId,
      startTime: startTime,
      endTime: endTime,
      startOdometer: startOdometer,
      endOdometer: endOdometer,
      gpsDistance: gpsDistance,
      photoPaths: photoPaths,
      deviceId: deviceId,
      appVersion: appVersion,
      notes: notes,
      exceptionReason: exceptionReason,
    );

    // Create new payload with odometer history
    final payload = VisitSubmissionRequest(
      visitId: basePayload.visitId,
      officerId: basePayload.officerId,
      startTime: basePayload.startTime,
      endTime: basePayload.endTime,
      startOdometer: basePayload.startOdometer,
      endOdometer: basePayload.endOdometer,
      gpsDistance: basePayload.gpsDistance,
      photoBase64: basePayload.photoBase64,
      deviceId: basePayload.deviceId,
      appVersion: basePayload.appVersion,
      timestamp: basePayload.timestamp,
      notes: basePayload.notes,
      exceptionReason: basePayload.exceptionReason,
      odometerHistory: odometerHistory,
    );

    return payload;
  }
}
