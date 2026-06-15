import 'package:flutter/foundation.dart';

/// Service for logging all backend interactions for compliance and debugging
class AuditLogger {
  static final AuditLogger _instance = AuditLogger._();

  factory AuditLogger() => _instance;

  AuditLogger._();

  final List<AuditLogEntry> _logs = [];
  static const int _maxLogEntries = 1000;

  /// Log a backend request
  void logRequest({
    required String endpoint,
    required String method,
    required DateTime timestamp,
    String? officerId,
    String? deviceId,
  }) {
    final entry = AuditLogEntry(
      timestamp: timestamp,
      type: 'REQUEST',
      endpoint: endpoint,
      method: method,
      officerId: officerId,
      deviceId: deviceId,
      details: {
        'endpoint': endpoint,
        'method': method,
      },
    );

    _addLogEntry(entry);

    if (kDebugMode) {
      print('[AUDIT] Request: $method $endpoint at $timestamp');
    }
  }

  /// Log a backend response
  void logResponse({
    required String endpoint,
    required int statusCode,
    required int responseSize,
    required DateTime timestamp,
  }) {
    final entry = AuditLogEntry(
      timestamp: timestamp,
      type: 'RESPONSE',
      endpoint: endpoint,
      statusCode: statusCode,
      details: {
        'endpoint': endpoint,
        'statusCode': statusCode,
        'responseSize': responseSize,
      },
    );

    _addLogEntry(entry);

    if (kDebugMode) {
      print('[AUDIT] Response: $statusCode from $endpoint (${responseSize} bytes)');
    }
  }

  /// Log an error
  void logError({
    required String endpoint,
    required String errorCode,
    required String errorMessage,
    required DateTime timestamp,
    int? statusCode,
    int retryCount = 0,
  }) {
    final entry = AuditLogEntry(
      timestamp: timestamp,
      type: 'ERROR',
      endpoint: endpoint,
      statusCode: statusCode,
      details: {
        'endpoint': endpoint,
        'errorCode': errorCode,
        'errorMessage': errorMessage,
        'retryCount': retryCount,
      },
    );

    _addLogEntry(entry);

    if (kDebugMode) {
      print('[AUDIT] Error: $errorCode on $endpoint - $errorMessage (retry: $retryCount)');
    }
  }

  /// Log offline queue processing
  void logQueueProcessing({
    required int queueSize,
    required int processedCount,
    required DateTime timestamp,
  }) {
    final entry = AuditLogEntry(
      timestamp: timestamp,
      type: 'QUEUE_PROCESSING',
      details: {
        'queueSize': queueSize,
        'processedCount': processedCount,
      },
    );

    _addLogEntry(entry);

    if (kDebugMode) {
      print('[AUDIT] Queue Processing: $processedCount/$queueSize processed');
    }
  }

  /// Log session operation
  void logSession({
    required String sessionId,
    required String action,
    required int dataSize,
    required DateTime timestamp,
  }) {
    final entry = AuditLogEntry(
      timestamp: timestamp,
      type: 'SESSION',
      details: {
        'sessionId': sessionId,
        'action': action,
        'dataSize': dataSize,
      },
    );

    _addLogEntry(entry);

    if (kDebugMode) {
      print('[AUDIT] Session: $action for $sessionId ($dataSize bytes)');
    }
  }

  /// Add log entry and maintain max size
  void _addLogEntry(AuditLogEntry entry) {
    _logs.add(entry);

    // Keep only the most recent entries
    if (_logs.length > _maxLogEntries) {
      _logs.removeRange(0, _logs.length - _maxLogEntries);
    }
  }

  /// Get all log entries
  List<AuditLogEntry> getLogs() => List.unmodifiable(_logs);

  /// Get logs filtered by type
  List<AuditLogEntry> getLogsByType(String type) {
    return _logs.where((log) => log.type == type).toList();
  }

  /// Get logs filtered by endpoint
  List<AuditLogEntry> getLogsByEndpoint(String endpoint) {
    return _logs.where((log) => log.endpoint == endpoint).toList();
  }

  /// Clear all logs
  void clearLogs() {
    _logs.clear();
    if (kDebugMode) {
      print('[AUDIT] All logs cleared');
    }
  }

  /// Export logs as JSON-compatible list
  List<Map<String, dynamic>> exportLogs() {
    return _logs.map((log) => log.toMap()).toList();
  }
}

/// Represents a single audit log entry
class AuditLogEntry {
  final DateTime timestamp;
  final String type; // REQUEST, RESPONSE, ERROR, QUEUE_PROCESSING, SESSION
  final String? endpoint;
  final String? method;
  final String? officerId;
  final String? deviceId;
  final int? statusCode;
  final Map<String, dynamic> details;

  AuditLogEntry({
    required this.timestamp,
    required this.type,
    this.endpoint,
    this.method,
    this.officerId,
    this.deviceId,
    this.statusCode,
    required this.details,
  });

  /// Convert to map for serialization
  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'type': type,
      'endpoint': endpoint,
      'method': method,
      'officerId': officerId,
      'deviceId': deviceId,
      'statusCode': statusCode,
      'details': details,
    };
  }

  @override
  String toString() {
    return 'AuditLogEntry(timestamp: $timestamp, type: $type, endpoint: $endpoint, statusCode: $statusCode)';
  }
}
