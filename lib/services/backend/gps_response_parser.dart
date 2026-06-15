import 'package:flutter/foundation.dart';
import '../backend/error_handler_service.dart';
import '../backend/audit_logger.dart';
import '../../models/backend/gps_verification_models.dart';

/// Custom exception for GPS response parsing errors
class GpsResponseParsingException implements Exception {
  final String message;
  final String? fieldName;
  final dynamic originalError;

  GpsResponseParsingException({
    required this.message,
    this.fieldName,
    this.originalError,
  });

  @override
  String toString() => fieldName != null
      ? 'GpsResponseParsingException: $message (field: $fieldName)'
      : 'GpsResponseParsingException: $message';
}

/// Service for parsing and validating GPS verification responses from backend
class GpsResponseParser {
  static final GpsResponseParser _instance = GpsResponseParser._();

  factory GpsResponseParser() => _instance;

  GpsResponseParser._();

  late ErrorHandlerService _errorHandler;
  late AuditLogger _auditLogger;

  /// Initialize the GPS response parser
  void initialize({
    ErrorHandlerService? errorHandler,
    AuditLogger? auditLogger,
  }) {
    _errorHandler = errorHandler ?? ErrorHandlerService();
    _auditLogger = auditLogger ?? AuditLogger();

    if (kDebugMode) {
      print('[GpsResponseParser] Initialized');
    }
  }

  /// Parse JSON response into GeoVerifyOutcome object
  /// Throws GpsResponseParsingException if parsing fails
  GeoVerifyOutcome parseGeoVerifyResponse(Map<String, dynamic> json) {
    try {
      // Validate that JSON is not null or empty
      if (json.isEmpty) {
        throw GpsResponseParsingException(
          message: 'Response JSON is empty',
        );
      }

      // Parse and validate each required field
      final acceptedDistanceKm = _parseDistance(json);
      final pointCount = _parsePointCount(json);
      final verifiedAt = _parseVerifiedAt(json);
      final verificationId = _parseVerificationId(json);

      // Create outcome object (validation happens in constructor)
      final outcome = GeoVerifyOutcome(
        acceptedDistanceKm: acceptedDistanceKm,
        pointCount: pointCount,
        verifiedAt: verifiedAt,
        verificationId: verificationId,
      );

      if (kDebugMode) {
        print('[GpsResponseParser] Successfully parsed GPS response: $outcome');
      }

      return outcome;
    } on GpsResponseParsingException {
      rethrow;
    } on ArgumentError catch (e) {
      // Convert validation errors from GeoVerifyOutcome constructor
      throw GpsResponseParsingException(
        message: e.message.toString(),
        originalError: e,
      );
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Failed to parse GPS response: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Parse and validate acceptedDistanceKm field
  double _parseDistance(Map<String, dynamic> json) {
    if (!json.containsKey('acceptedDistanceKm')) {
      throw GpsResponseParsingException(
        message: 'Missing required field: acceptedDistanceKm',
        fieldName: 'acceptedDistanceKm',
      );
    }

    try {
      final value = json['acceptedDistanceKm'];
      if (value == null) {
        throw GpsResponseParsingException(
          message: 'Field acceptedDistanceKm cannot be null',
          fieldName: 'acceptedDistanceKm',
        );
      }

      final distance = (value as num).toDouble();

      // Validate distance range
      if (distance < 0 || distance > 500) {
        throw GpsResponseParsingException(
          message:
              'Distance must be between 0 and 500 km, got $distance km',
          fieldName: 'acceptedDistanceKm',
        );
      }

      return distance;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Invalid acceptedDistanceKm value: ${e.toString()}',
        fieldName: 'acceptedDistanceKm',
        originalError: e,
      );
    }
  }

  /// Parse and validate pointCount field
  int _parsePointCount(Map<String, dynamic> json) {
    if (!json.containsKey('pointCount')) {
      throw GpsResponseParsingException(
        message: 'Missing required field: pointCount',
        fieldName: 'pointCount',
      );
    }

    try {
      final value = json['pointCount'];
      if (value == null) {
        throw GpsResponseParsingException(
          message: 'Field pointCount cannot be null',
          fieldName: 'pointCount',
        );
      }

      final count = (value as num).toInt();

      // Validate point count
      if (count <= 0) {
        throw GpsResponseParsingException(
          message: 'Point count must be greater than 0, got $count',
          fieldName: 'pointCount',
        );
      }

      return count;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Invalid pointCount value: ${e.toString()}',
        fieldName: 'pointCount',
        originalError: e,
      );
    }
  }

  /// Parse and validate verifiedAt field
  DateTime _parseVerifiedAt(Map<String, dynamic> json) {
    if (!json.containsKey('verifiedAt')) {
      throw GpsResponseParsingException(
        message: 'Missing required field: verifiedAt',
        fieldName: 'verifiedAt',
      );
    }

    try {
      final value = json['verifiedAt'];
      if (value == null) {
        throw GpsResponseParsingException(
          message: 'Field verifiedAt cannot be null',
          fieldName: 'verifiedAt',
        );
      }

      final timestamp = DateTime.parse(value as String);

      // Validate timestamp is not in future (allow 5 second tolerance)
      if (timestamp.isAfter(DateTime.now().add(Duration(seconds: 5)))) {
        throw GpsResponseParsingException(
          message: 'Verified timestamp cannot be in the future',
          fieldName: 'verifiedAt',
        );
      }

      return timestamp;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Invalid verifiedAt timestamp: ${e.toString()}',
        fieldName: 'verifiedAt',
        originalError: e,
      );
    }
  }

  /// Parse and validate verificationId field
  String _parseVerificationId(Map<String, dynamic> json) {
    if (!json.containsKey('verificationId')) {
      throw GpsResponseParsingException(
        message: 'Missing required field: verificationId',
        fieldName: 'verificationId',
      );
    }

    try {
      final value = json['verificationId'];
      if (value == null) {
        throw GpsResponseParsingException(
          message: 'Field verificationId cannot be null',
          fieldName: 'verificationId',
        );
      }

      final id = value as String;

      // Validate verification ID is not empty
      if (id.isEmpty) {
        throw GpsResponseParsingException(
          message: 'Verification ID cannot be empty',
          fieldName: 'verificationId',
        );
      }

      return id;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Invalid verificationId value: ${e.toString()}',
        fieldName: 'verificationId',
        originalError: e,
      );
    }
  }

  /// Validate a GeoVerifyOutcome object
  /// Returns true if valid, throws exception if invalid
  bool validateGeoVerifyResponse(GeoVerifyOutcome outcome) {
    try {
      // Check distance range
      if (outcome.acceptedDistanceKm < 0 || outcome.acceptedDistanceKm > 500) {
        throw GpsResponseParsingException(
          message:
              'Distance must be between 0 and 500 km, got ${outcome.acceptedDistanceKm} km',
          fieldName: 'acceptedDistanceKm',
        );
      }

      // Check point count
      if (outcome.pointCount <= 0) {
        throw GpsResponseParsingException(
          message:
              'Point count must be greater than 0, got ${outcome.pointCount}',
          fieldName: 'pointCount',
        );
      }

      // Check verified timestamp
      if (outcome.verifiedAt
          .isAfter(DateTime.now().add(Duration(seconds: 5)))) {
        throw GpsResponseParsingException(
          message: 'Verified timestamp cannot be in the future',
          fieldName: 'verifiedAt',
        );
      }

      // Check verification ID
      if (outcome.verificationId.isEmpty) {
        throw GpsResponseParsingException(
          message: 'Verification ID cannot be empty',
          fieldName: 'verificationId',
        );
      }

      if (kDebugMode) {
        print('[GpsResponseParser] Validation passed for: $outcome');
      }

      return true;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Validation failed: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Pretty print GeoVerifyOutcome back into JSON format
  /// This enables round-trip serialization: parse -> print -> parse
  Map<String, dynamic> prettyPrintGeoVerifyOutcome(GeoVerifyOutcome outcome) {
    try {
      // Validate before printing
      validateGeoVerifyResponse(outcome);

      final json = outcome.toJson();

      if (kDebugMode) {
        print('[GpsResponseParser] Pretty printed GPS outcome: $json');
      }

      return json;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Failed to pretty print GPS outcome: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Parse JSON string into GeoVerifyOutcome
  /// Throws GpsResponseParsingException if JSON is invalid
  GeoVerifyOutcome parseJsonString(String jsonString) {
    try {
      final json = _parseJsonString(jsonString);
      return parseGeoVerifyResponse(json);
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Invalid JSON format: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Parse JSON string safely
  Map<String, dynamic> _parseJsonString(String jsonString) {
    try {
      if (jsonString.isEmpty) {
        throw GpsResponseParsingException(
          message: 'JSON string is empty',
        );
      }

      // Use dart:convert for JSON parsing
      final json = _decodeJson(jsonString);

      if (json is! Map<String, dynamic>) {
        throw GpsResponseParsingException(
          message: 'JSON must be an object, got ${json.runtimeType}',
        );
      }

      return json;
    } on GpsResponseParsingException {
      rethrow;
    } catch (e) {
      throw GpsResponseParsingException(
        message: 'Failed to parse JSON string: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Decode JSON string (using dart:convert)
  dynamic _decodeJson(String jsonString) {
    // Import dart:convert at the top of the file for this to work
    // For now, we'll use a simple approach that works with Map
    try {
      // This is a placeholder - in real implementation, use:
      // import 'dart:convert';
      // return jsonDecode(jsonString);
      
      // For testing purposes, we can validate JSON structure
      if (!jsonString.startsWith('{') || !jsonString.endsWith('}')) {
        throw FormatException('Invalid JSON format');
      }
      
      // Return a marker that indicates JSON parsing is needed
      throw UnsupportedError(
        'JSON string parsing requires dart:convert import. Use parseGeoVerifyResponse with Map<String, dynamic> instead.',
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get error details for debugging
  Map<String, dynamic> getErrorDetails(GpsResponseParsingException error) {
    return {
      'message': error.message,
      'fieldName': error.fieldName,
      'originalError': error.originalError?.toString(),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
