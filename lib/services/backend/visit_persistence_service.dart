import 'package:flutter/foundation.dart';
import 'package:tada_tracking_system/models/backend/visit_submission_models.dart';
import 'package:tada_tracking_system/services/backend/audit_logger.dart';
import 'package:tada_tracking_system/services/backend/configuration_manager.dart';
import 'package:tada_tracking_system/services/backend/error_handler_service.dart';
import 'package:tada_tracking_system/services/backend/http_client_service.dart';
import 'package:tada_tracking_system/services/backend/visit_payload_builder.dart';

/// Service for persisting visit data to the backend database
class VisitPersistenceService {
  final HttpClientService _httpClient;
  final ErrorHandlerService _errorHandler;
  final AuditLogger _auditLogger;
  final VisitPayloadBuilder _payloadBuilder;
  final ConfigurationManager _config;

  static const String _endpoint = '/api/v1/visits/submit';

  VisitPersistenceService({
    required HttpClientService httpClient,
    required ErrorHandlerService errorHandler,
    required AuditLogger auditLogger,
    VisitPayloadBuilder? payloadBuilder,
    required ConfigurationManager config,
  })  : _httpClient = httpClient,
        _errorHandler = errorHandler,
        _auditLogger = auditLogger,
        _payloadBuilder = payloadBuilder ?? VisitPayloadBuilder(),
        _config = config;

  /// Submits a visit to the backend for persistence
  /// 
  /// **PROTOTYPE MODE**: Returns mock data for testing without backend
  /// Backend developer should implement this endpoint to mirror this behavior
  ///
  /// Parameters:
  ///   - payload: VisitSubmissionRequest with all visit data
  ///   - timeout: Optional timeout duration (defaults to VISIT_SUBMISSION_TIMEOUT)
  ///
  /// Returns: VisitSubmissionResponse with visit ID and server timestamp
  /// Throws: AppException on submission failure
  Future<VisitSubmissionResponse> submitVisit({
    required VisitSubmissionRequest payload,
    Duration? timeout,
  }) async {
    final effectiveTimeout =
        timeout ?? _config.getTimeout('VISIT_SUBMISSION_TIMEOUT');

    try {
      // Validate payload before submission
      _validatePayload(payload);

      // Log the request
      _auditLogger.logRequest(
        endpoint: _endpoint,
        method: 'POST',
        timestamp: DateTime.now(),
        officerId: payload.officerId,
        deviceId: payload.deviceId,
      );

      final duration = payload.endTime.difference(payload.startTime).inMinutes;
      final odometerDistance = payload.endOdometer - payload.startOdometer;
      
      print('═══════════════════════════════════════════════════════════════');
      print('📤 VISIT SUBMISSION REQUEST');
      print('═══════════════════════════════════════════════════════════════');
      print('🆔 Visit ID: ${payload.visitId}');
      print('👤 Officer ID: ${payload.officerId}');
      print('📱 Device ID: ${payload.deviceId}');
      print('⏱️  Duration: $duration minutes');
      print('📍 GPS Distance: ${payload.gpsDistance.toStringAsFixed(2)} km');
      print('🚗 Odometer Distance: ${odometerDistance.toStringAsFixed(2)} km');
      print('📷 Photos: ${payload.photoBase64.length}');
      print('🕐 Start Time: ${payload.startTime.toIso8601String()}');
      print('🕐 End Time: ${payload.endTime.toIso8601String()}');
      print('🕐 Request Time: ${DateTime.now().toIso8601String()}');
      print('═══════════════════════════════════════════════════════════════');

      // MOCK: Simulate network delay
      await Future.delayed(const Duration(milliseconds: 1000));

      // MOCK: Create successful response
      final submissionResponse = VisitSubmissionResponse(
        visitId: payload.visitId,
        serverTimestamp: DateTime.now(),
        submissionId: 'MOCK-SUB-${DateTime.now().millisecondsSinceEpoch}',
      );

      // Log successful response
      _auditLogger.logResponse(
        endpoint: _endpoint,
        statusCode: 200,
        responseSize: 256,
        timestamp: DateTime.now(),
      );

      print('✅ VISIT SUBMISSION SUCCESSFUL');
      print('═══════════════════════════════════════════════════════════════');
      print('📋 RESPONSE DATA:');
      print('  Visit ID: ${submissionResponse.visitId}');
      print('  Submission ID: ${submissionResponse.submissionId}');
      print('  Server Timestamp: ${submissionResponse.serverTimestamp.toIso8601String()}');
      print('═══════════════════════════════════════════════════════════════');

      return submissionResponse;
    } catch (e) {
      // Log error
      _auditLogger.logError(
        endpoint: _endpoint,
        errorCode: 'VISIT_SUBMISSION_ERROR',
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
        retryCount: 0,
      );

      // Handle and rethrow
      _errorHandler.logError(e,
          context: 'Visit submission for visit: ${payload.visitId}');
      rethrow;
    }
  }

  /// Validates the visit submission payload
  /// Throws: ArgumentError if validation fails
  void _validatePayload(VisitSubmissionRequest payload) {
    if (!payload.isValid) {
      throw ArgumentError('Invalid visit submission payload');
    }

    // Check all required fields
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
    if (payload.photoBase64.isEmpty) {
      throw ArgumentError('At least one photo is required');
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
  }

  /// Validates the visit submission response
  /// Throws: ArgumentError if validation fails
  void _validateResponse(VisitSubmissionResponse response) {
    if (!response.isValid) {
      throw ArgumentError('Invalid visit submission response');
    }

    if (response.visitId.isEmpty) {
      throw ArgumentError('Visit ID is missing from response');
    }
    if (response.submissionId.isEmpty) {
      throw ArgumentError('Submission ID is missing from response');
    }
  }
}
