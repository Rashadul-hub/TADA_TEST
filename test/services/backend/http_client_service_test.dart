import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/http_client_service.dart';
import 'package:tada_tracking_system/services/backend/audit_logger.dart';

void main() {
  group('HttpClientService', () {
    test('singleton instance returns same object', () {
      final instance1 = HttpClientService();
      final instance2 = HttpClientService();
      expect(identical(instance1, instance2), true);
    });

    test('initialize sets base URL correctly', () async {
      final service = HttpClientService();
      await service.initialize(
        sessionToken: 'test-token',
        deviceId: 'test-device',
      );

      expect(HttpClientService.baseUrl, 'https://api.tada-tracking.local');
    });

    test('default timeout is 30 seconds', () {
      expect(HttpClientService.defaultTimeout, Duration(seconds: 30));
    });

    test('initialize creates Dio instance with correct headers', () async {
      final service = HttpClientService();
      await service.initialize(
        sessionToken: 'test-token',
        deviceId: 'test-device',
      );

      final dio = service.dio;
      expect(dio.options.baseUrl, HttpClientService.baseUrl);
      expect(dio.options.headers['Authorization'], 'Bearer test-token');
      expect(dio.options.headers['X-Device-ID'], 'test-device');
      expect(dio.options.headers['Content-Type'], 'application/json');
    });

    test('initialize sets correct timeout values', () async {
      final service = HttpClientService();
      await service.initialize(
        sessionToken: 'test-token',
        deviceId: 'test-device',
      );

      final dio = service.dio;
      expect(dio.options.connectTimeout, HttpClientService.defaultTimeout);
      expect(dio.options.receiveTimeout, HttpClientService.defaultTimeout);
      expect(dio.options.sendTimeout, HttpClientService.defaultTimeout);
    });

    test('dispose closes Dio connection', () async {
      final service = HttpClientService();
      await service.initialize(
        sessionToken: 'test-token',
        deviceId: 'test-device',
      );

      expect(() => service.dispose(), returnsNormally);
    });
  });

  group('AuditLogger', () {
    test('singleton instance returns same object', () {
      final instance1 = AuditLogger();
      final instance2 = AuditLogger();
      expect(identical(instance1, instance2), true);
    });

    test('logRequest creates audit entry', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logRequest(
        endpoint: '/api/test',
        method: 'GET',
        timestamp: DateTime.now(),
      );

      final logs = logger.getLogs();
      expect(logs.length, 1);
      expect(logs[0].type, 'REQUEST');
      expect(logs[0].endpoint, '/api/test');
      expect(logs[0].method, 'GET');
    });

    test('logResponse creates audit entry', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logResponse(
        endpoint: '/api/test',
        statusCode: 200,
        responseSize: 1024,
        timestamp: DateTime.now(),
      );

      final logs = logger.getLogs();
      expect(logs.length, 1);
      expect(logs[0].type, 'RESPONSE');
      expect(logs[0].statusCode, 200);
    });

    test('logError creates audit entry', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logError(
        endpoint: '/api/test',
        errorCode: 'TIMEOUT',
        errorMessage: 'Request timed out',
        timestamp: DateTime.now(),
      );

      final logs = logger.getLogs();
      expect(logs.length, 1);
      expect(logs[0].type, 'ERROR');
      expect(logs[0].details['errorCode'], 'TIMEOUT');
    });

    test('getLogsByType filters logs correctly', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logRequest(
        endpoint: '/api/test1',
        method: 'GET',
        timestamp: DateTime.now(),
      );
      logger.logResponse(
        endpoint: '/api/test2',
        statusCode: 200,
        responseSize: 1024,
        timestamp: DateTime.now(),
      );
      logger.logRequest(
        endpoint: '/api/test3',
        method: 'POST',
        timestamp: DateTime.now(),
      );

      final requestLogs = logger.getLogsByType('REQUEST');
      expect(requestLogs.length, 2);
      expect(requestLogs.every((log) => log.type == 'REQUEST'), true);
    });

    test('getLogsByEndpoint filters logs correctly', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logRequest(
        endpoint: '/api/test',
        method: 'GET',
        timestamp: DateTime.now(),
      );
      logger.logResponse(
        endpoint: '/api/test',
        statusCode: 200,
        responseSize: 1024,
        timestamp: DateTime.now(),
      );
      logger.logRequest(
        endpoint: '/api/other',
        method: 'POST',
        timestamp: DateTime.now(),
      );

      final testLogs = logger.getLogsByEndpoint('/api/test');
      expect(testLogs.length, 2);
      expect(testLogs.every((log) => log.endpoint == '/api/test'), true);
    });

    test('clearLogs removes all entries', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logRequest(
        endpoint: '/api/test',
        method: 'GET',
        timestamp: DateTime.now(),
      );
      expect(logger.getLogs().length, 1);

      logger.clearLogs();
      expect(logger.getLogs().length, 0);
    });

    test('exportLogs returns JSON-compatible format', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logRequest(
        endpoint: '/api/test',
        method: 'GET',
        timestamp: DateTime.now(),
      );

      final exported = logger.exportLogs();
      expect(exported.length, 1);
      expect(exported[0]['type'], 'REQUEST');
      expect(exported[0]['endpoint'], '/api/test');
      expect(exported[0]['method'], 'GET');
      expect(exported[0].containsKey('timestamp'), true);
    });

    test('maintains max log entries limit', () {
      final logger = AuditLogger();
      logger.clearLogs();

      // Add more than max entries (1000)
      for (int i = 0; i < 1100; i++) {
        logger.logRequest(
          endpoint: '/api/test$i',
          method: 'GET',
          timestamp: DateTime.now(),
        );
      }

      final logs = logger.getLogs();
      expect(logs.length, 1000);
    });

    test('logQueueProcessing creates audit entry', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logQueueProcessing(
        queueSize: 10,
        processedCount: 5,
        timestamp: DateTime.now(),
      );

      final logs = logger.getLogs();
      expect(logs.length, 1);
      expect(logs[0].type, 'QUEUE_PROCESSING');
      expect(logs[0].details['queueSize'], 10);
      expect(logs[0].details['processedCount'], 5);
    });

    test('logSession creates audit entry', () {
      final logger = AuditLogger();
      logger.clearLogs();

      logger.logSession(
        sessionId: 'session-123',
        action: 'save',
        dataSize: 2048,
        timestamp: DateTime.now(),
      );

      final logs = logger.getLogs();
      expect(logs.length, 1);
      expect(logs[0].type, 'SESSION');
      expect(logs[0].details['sessionId'], 'session-123');
      expect(logs[0].details['action'], 'save');
    });
  });

  group('AuditLogEntry', () {
    test('toMap converts entry to JSON-compatible format', () {
      final entry = AuditLogEntry(
        timestamp: DateTime(2024, 1, 1, 12, 0, 0),
        type: 'REQUEST',
        endpoint: '/api/test',
        method: 'GET',
        details: {'key': 'value'},
      );

      final map = entry.toMap();
      expect(map['type'], 'REQUEST');
      expect(map['endpoint'], '/api/test');
      expect(map['method'], 'GET');
      expect(map['details']['key'], 'value');
      expect(map.containsKey('timestamp'), true);
    });

    test('toString returns readable format', () {
      final entry = AuditLogEntry(
        timestamp: DateTime.now(),
        type: 'REQUEST',
        endpoint: '/api/test',
        statusCode: 200,
        details: {},
      );

      final str = entry.toString();
      expect(str.contains('REQUEST'), true);
      expect(str.contains('/api/test'), true);
      expect(str.contains('200'), true);
    });
  });
}
