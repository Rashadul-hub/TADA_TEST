import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../models/backend/bi_verification_models.dart';
import 'http_client_service.dart';
import 'error_handler_service.dart';
import 'audit_logger.dart';

/// Service for BI (Business Intelligence) verification workflow
///
/// Handles variance calculation, automatic approval decisions, and
/// communication with the backend BI verification system.
class BiVerificationService {
  static final BiVerificationService _instance = BiVerificationService._();

  factory BiVerificationService() => _instance;

  BiVerificationService._();

  late HttpClientService _httpClient;
  late ErrorHandlerService _errorHandler;
  late AuditLogger _auditLogger;

  // Configuration
  static const String _verifyEndpoint = '/api/v1/visits/{id}/verify';
  static const String _statusEndpoint = '/api/v1/visits/{id}/verification-status';
  static const Duration _defaultTimeout = Duration(seconds: 30);
  static const double _defaultVarianceThreshold = 15.0; // 15%

  /// Initialize the BI verification service
  void initialize({
    required HttpClientService httpClient,
    required ErrorHandlerService errorHandler,
    required AuditLogger auditLogger,
  }) {
    _httpClient = httpClient;
    _errorHandler = errorHandler;
    _auditLogger = auditLogger;

    if (kDebugMode) {
      print('[BiVerificationService] Initialized');
    }
  }

  /// Calculate variance between GPS distance and odometer distance
  ///
  /// Formula: variance = |gpsDistance - odometerDistance| / odometerDistance * 100
  ///
  /// Returns variance as a percentage (0-100+).
  /// Handles division by zero gracefully by returning 100% variance (unless both are zero).
  double calculateVariance({
    required double gpsDistance,
    required double odometerDistance,
  }) {
    // Validate inputs
    if (gpsDistance < 0 || odometerDistance < 0) {
      throw AppException(
        message: 'Distance values cannot be negative',
        type: ErrorType.validationError,
      );
    }

    // Handle division by zero - if both are zero, variance is 0% (they're equal)
    if (odometerDistance == 0 && gpsDistance == 0) {
      if (kDebugMode) {
        print('[BiVerificationService] Both distances are zero, returning 0% variance');
      }
      return 0.0;
    }

    // If only odometer distance is zero (but GPS is not), variance is 100%
    if (odometerDistance == 0) {
      if (kDebugMode) {
        print('[BiVerificationService] Odometer distance is zero, returning 100% variance');
      }
      return 100.0;
    }

    // Calculate variance
    final variance = ((gpsDistance - odometerDistance).abs() / odometerDistance) * 100;

    if (kDebugMode) {
      print('[BiVerificationService] Variance calculated:');
      print('  GPS Distance: $gpsDistance km');
      print('  Odometer Distance: $odometerDistance km');
      print('  Variance: ${variance.toStringAsFixed(2)}%');
    }

    // Log variance calculation for audit
    _auditLogger.logRequest(
      endpoint: 'variance-calculation',
      method: 'CALCULATE',
      timestamp: DateTime.now(),
    );

    return variance;
  }

  /// Determine if variance is acceptable based on threshold
  ///
  /// Default threshold is 15%. Visits with variance <= threshold are
  /// automatically approved. Visits exceeding threshold require manual review.
  bool isVarianceAcceptable({
    required double variance,
    double threshold = _defaultVarianceThreshold,
  }) {
    // Validate inputs
    if (variance < 0) {
      throw AppException(
        message: 'Variance cannot be negative',
        type: ErrorType.validationError,
      );
    }

    if (threshold < 0 || threshold > 100) {
      throw AppException(
        message: 'Threshold must be between 0 and 100',
        type: ErrorType.validationError,
      );
    }

    final acceptable = variance <= threshold;

    if (kDebugMode) {
      print('[BiVerificationService] Variance acceptability check:');
      print('  Variance: ${variance.toStringAsFixed(2)}%');
      print('  Threshold: ${threshold.toStringAsFixed(2)}%');
      print('  Acceptable: $acceptable');
    }

    return acceptable;
  }

  /// Submit a visit for BI verification
  ///
  /// Sends variance and distance data to the backend for approval decision.
  /// The backend may automatically approve or flag for manual review.
  ///
  /// Throws [AppException] on errors with proper classification.
  Future<BiVerificationOutcome> submitForVerification({
    required String visitId,
    required double variance,
    required double gpsDistance,
    required double odometerDistance,
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? _defaultTimeout;

    try {
      // Validate inputs
      if (visitId.isEmpty) {
        throw AppException(
          message: 'Visit ID cannot be empty',
          type: ErrorType.validationError,
        );
      }

      if (variance < 0) {
        throw AppException(
          message: 'Variance cannot be negative',
          type: ErrorType.validationError,
        );
      }

      if (gpsDistance < 0 || odometerDistance < 0) {
        throw AppException(
          message: 'Distance values cannot be negative',
          type: ErrorType.validationError,
        );
      }

      // Create request
      final request = BiVerificationRequest(
        visitId: visitId,
        variance: variance,
        gpsDistance: gpsDistance,
        odometerDistance: odometerDistance,
        submittedAt: DateTime.now(),
      );

      // Build endpoint with visit ID
      final endpoint = _verifyEndpoint.replaceAll('{id}', visitId);

      // Log request
      _auditLogger.logRequest(
        endpoint: endpoint,
        method: 'POST',
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[BiVerificationService] Submitting visit for verification');
        print('  Visit ID: $visitId');
        print('  Variance: ${variance.toStringAsFixed(2)}%');
        print('  GPS Distance: $gpsDistance km');
        print('  Odometer Distance: $odometerDistance km');
        print('  Timeout: ${effectiveTimeout.inSeconds}s');
      }

      // Make HTTP request
      final response = await _httpClient.post<Map<String, dynamic>>(
        endpoint,
        data: request.toJson(),
        timeout: effectiveTimeout,
      );

      // Parse and validate response
      final outcome = _parseVerificationOutcome(response);
      _validateVerificationOutcome(outcome);

      // Log successful response
      _auditLogger.logResponse(
        endpoint: endpoint,
        statusCode: 200,
        responseSize: response.toString().length,
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[BiVerificationService] Verification submission successful');
        print('  Visit ID: ${outcome.visitId}');
        print('  Status: ${outcome.status}');
        print('  Auto-approved: ${outcome.autoApproved}');
        if (outcome.reimbursementAmount != null) {
          print('  Reimbursement: \$${outcome.reimbursementAmount!.toStringAsFixed(2)}');
        }
      }

      return outcome;
    } on DioException catch (e) {
      return _handleDioException(e, visitId, 'submitForVerification');
    } on AppException {
      rethrow;
    } catch (e, stackTrace) {
      final appException = AppException(
        message: 'Unexpected error during BI verification submission: ${e.toString()}',
        type: ErrorType.unknownError,
        originalError: e,
        stackTrace: stackTrace,
      );

      _errorHandler.logError(
        appException,
        context: 'BI verification submission',
        endpoint: _verifyEndpoint,
      );

      throw appException;
    }
  }

  /// Get verification status for a visit
  ///
  /// Queries the backend for the current verification status of a visit.
  /// Returns status information including approval state and reimbursement.
  ///
  /// Throws [AppException] on errors with proper classification.
  Future<VerificationStatus> getVerificationStatus({
    required String visitId,
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? _defaultTimeout;

    try {
      // Validate inputs
      if (visitId.isEmpty) {
        throw AppException(
          message: 'Visit ID cannot be empty',
          type: ErrorType.validationError,
        );
      }

      // Build endpoint with visit ID
      final endpoint = _statusEndpoint.replaceAll('{id}', visitId);

      // Log request
      _auditLogger.logRequest(
        endpoint: endpoint,
        method: 'GET',
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[BiVerificationService] Querying verification status');
        print('  Visit ID: $visitId');
        print('  Timeout: ${effectiveTimeout.inSeconds}s');
      }

      // Make HTTP request
      final response = await _httpClient.get<Map<String, dynamic>>(
        endpoint,
        timeout: effectiveTimeout,
      );

      // Parse and validate response
      final status = _parseVerificationStatus(response);
      _validateVerificationStatus(status);

      // Log successful response
      _auditLogger.logResponse(
        endpoint: endpoint,
        statusCode: 200,
        responseSize: response.toString().length,
        timestamp: DateTime.now(),
      );

      if (kDebugMode) {
        print('[BiVerificationService] Verification status retrieved');
        print('  Visit ID: ${status.visitId}');
        print('  Status: ${status.status}');
        if (status.reimbursementAmount != null) {
          print('  Reimbursement: \$${status.reimbursementAmount!.toStringAsFixed(2)}');
        }
      }

      return status;
    } on DioException catch (e) {
      return _handleDioException(e, visitId, 'getVerificationStatus');
    } on AppException {
      rethrow;
    } catch (e, stackTrace) {
      final appException = AppException(
        message: 'Unexpected error during verification status query: ${e.toString()}',
        type: ErrorType.unknownError,
        originalError: e,
        stackTrace: stackTrace,
      );

      _errorHandler.logError(
        appException,
        context: 'Verification status query',
        endpoint: _statusEndpoint,
      );

      throw appException;
    }
  }

  /// Parse BI verification outcome from backend response
  BiVerificationOutcome _parseVerificationOutcome(Map<String, dynamic> json) {
    try {
      return BiVerificationOutcome.fromJson(json);
    } catch (e) {
      throw AppException(
        message: 'Failed to parse BI verification response: ${e.toString()}',
        type: ErrorType.validationError,
        originalError: e,
      );
    }
  }

  /// Validate BI verification outcome
  void _validateVerificationOutcome(BiVerificationOutcome outcome) {
    if (!outcome.isValid) {
      throw AppException(
        message: 'BI verification response validation failed',
        type: ErrorType.validationError,
        originalError: outcome,
      );
    }
  }

  /// Parse verification status from backend response
  VerificationStatus _parseVerificationStatus(Map<String, dynamic> json) {
    try {
      return VerificationStatus.fromJson(json);
    } catch (e) {
      throw AppException(
        message: 'Failed to parse verification status response: ${e.toString()}',
        type: ErrorType.validationError,
        originalError: e,
      );
    }
  }

  /// Validate verification status
  void _validateVerificationStatus(VerificationStatus status) {
    if (!status.isValid) {
      throw AppException(
        message: 'Verification status response validation failed',
        type: ErrorType.validationError,
        originalError: status,
      );
    }
  }

  /// Handle DioException and convert to AppException
  Never _handleDioException(
    DioException error,
    String visitId,
    String operation,
  ) {
    final errorType = _errorHandler.classifyError(error);
    final userMessage = _errorHandler.getUserMessage(error);

    // Log error
    _errorHandler.logError(
      error,
      context: '$operation for visit $visitId',
      endpoint: error.requestOptions.path,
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
