import 'dart:math' show sin, cos, sqrt, asin;
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../models/backend/gps_verification_models.dart';
import '../../models/location_data.dart';
import 'http_client_service.dart';
import 'error_handler_service.dart';
import 'audit_logger.dart';

/// Service for verifying GPS trails with the backend
class GpsVerificationService {
  static final GpsVerificationService _instance = GpsVerificationService._();

  factory GpsVerificationService() => _instance;

  GpsVerificationService._();

  late HttpClientService _httpClient;
  late ErrorHandlerService _errorHandler;
  late AuditLogger _auditLogger;

  // Configuration
  static const String _endpoint = '/api/v1/visits/verify-gps';
  static const Duration _defaultTimeout = Duration(seconds: 10);

  /// Initialize the GPS verification service
  void initialize({
    required HttpClientService httpClient,
    required ErrorHandlerService errorHandler,
    required AuditLogger auditLogger,
  }) {
    _httpClient = httpClient;
    _errorHandler = errorHandler;
    _auditLogger = auditLogger;

    if (kDebugMode) {
      print('[GpsVerificationService] Initialized');
    }
  }

  /// Verify GPS trail with the backend
  ///
  /// **PROTOTYPE MODE**: Returns mock data for testing without backend
  /// Backend developer should implement this endpoint to mirror this behavior
  ///
  /// Sends collected location points to the backend for verification and
  /// receives the accepted distance for the visit.
  ///
  /// Throws [AppException] on errors with proper classification.
  Future<GeoVerifyOutcome> verifyGpsTrail({
    required List<LocationData> points,
    required String visitId,
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? _defaultTimeout;

    try {
      // Validate inputs
      if (points.isEmpty) {
        throw AppException(
          message: 'Location points list cannot be empty',
          type: ErrorType.validationError,
        );
      }

      if (visitId.isEmpty) {
        throw AppException(
          message: 'Visit ID cannot be empty',
          type: ErrorType.validationError,
        );
      }

      // Log request
      _auditLogger.logRequest(
        endpoint: _endpoint,
        method: 'POST',
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[GpsVerificationService] MOCK: Simulating GPS verification');
        print('  Visit ID: $visitId');
        print('  Points: ${points.length}');
      }

      // MOCK: Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));

      // MOCK: Calculate distance from points
      double totalDistance = 0.0;
      for (int i = 0; i < points.length - 1; i++) {
        totalDistance += _calculateDistance(points[i], points[i + 1]);
      }

      // MOCK: Create successful outcome
      final outcome = GeoVerifyOutcome(
        acceptedDistanceKm: totalDistance,
        pointCount: points.length,
        verificationId: 'MOCK-${DateTime.now().millisecondsSinceEpoch}',
        verifiedAt: DateTime.now(),
      );

      // Log successful response
      _auditLogger.logResponse(
        endpoint: _endpoint,
        statusCode: 200,
        responseSize: 256,
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[GpsVerificationService] MOCK: GPS verification successful');
        print('  Accepted distance: ${outcome.acceptedDistanceKm} km');
        print('  Points verified: ${outcome.pointCount}');
        print('  Verification ID: ${outcome.verificationId}');
      }

      return outcome;
    } on AppException {
      rethrow;
    } catch (e, stackTrace) {
      final appException = AppException(
        message: 'Unexpected error during GPS verification: ${e.toString()}',
        type: ErrorType.unknownError,
        originalError: e,
        stackTrace: stackTrace,
      );

      _errorHandler.logError(
        appException,
        context: 'GPS verification',
        endpoint: _endpoint,
      );

      throw appException;
    }
  }

  /// Calculate distance between two points using Haversine formula
  double _calculateDistance(LocationData point1, LocationData point2) {
    const double earthRadius = 6371; // km
    const double pi = 3.14159265359;

    final lat1 = point1.latitude * (pi / 180);
    final lat2 = point2.latitude * (pi / 180);
    final dLat = (point2.latitude - point1.latitude) * (pi / 180);
    final dLon = (point2.longitude - point1.longitude) * (pi / 180);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * asin(sqrt(a));

    return earthRadius * c;
  }

  /// Parse GPS verification response from backend
  GeoVerifyOutcome _parseGeoVerifyResponse(Map<String, dynamic> json) {
    try {
      return GeoVerifyOutcome.fromJson(json);
    } catch (e) {
      throw AppException(
        message: 'Failed to parse GPS verification response: ${e.toString()}',
        type: ErrorType.validationError,
        originalError: e,
      );
    }
  }

  /// Validate GPS verification response
  void _validateGeoVerifyResponse(GeoVerifyOutcome outcome) {
    if (!outcome.isValid) {
      throw AppException(
        message: 'GPS verification response validation failed',
        type: ErrorType.validationError,
        originalError: outcome,
      );
    }
  }

  /// Handle DioException and convert to AppException
  Future<GeoVerifyOutcome> _handleDioException(
    DioException error,
    String visitId,
  ) {
    final errorType = _errorHandler.classifyError(error);
    final userMessage = _errorHandler.getUserMessage(error);

    // Log error
    _errorHandler.logError(
      error,
      context: 'GPS verification for visit $visitId',
      endpoint: _endpoint,
    );

    final appException = AppException(
      message: userMessage,
      type: errorType,
      originalError: error,
      stackTrace: error.stackTrace,
    );

    throw appException;
  }
}
