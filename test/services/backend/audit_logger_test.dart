import 'package:flutter_test/flutter_test.dart';
import 'package:tada_tracking_system/services/backend/audit_logger.dart';

void main() {
  group('AuditLogger', () {
    late AuditLogger logger;

    setUp(() {
      logger = AuditLogger();
      logger.clearLogs(); // Start with clean state
    });

    group('Request Logging', () {
      test('logRequest includes all required fields', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test',
          method: 'POST',
          timestamp: timestamp,
          officerId: 'officer123',
          deviceId: 'device456',
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.type, 'REQUEST');
        expect(log.endpoint, '/api/v1/test');
        expect(log.method, 'POST');
        expect(log.timestamp, timestamp);
        expect(log.officerId, 'officer123');
        expect(log.deviceId, 'device456');
        expect(log.details['endpoint'], '/api/v1/test');
        expect(log.details['method'], 'POST');
      });

      test('logRequest works without optional fields', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test',
          method: 'GET',
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.officerId, isNull);
        expect(log.deviceId, isNull);
      });

      test('logRequest stores multiple requests', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test1',
          method: 'POST',
          timestamp: timestamp,
        );
        
        logger.logRequest(
          endpoint: '/api/v1/test2',
          method: 'GET',
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 2);
        expect(logs[0].endpoint, '/api/v1/test1');
        expect(logs[1].endpoint, '/api/v1/test2');
      });
    });

    group('Response Logging', () {
      test('logResponse includes all required fields', () {
        final timestamp = DateTime.now();
        
        logger.logResponse(
          endpoint: '/api/v1/test',
          statusCode: 200,
          responseSize: 1024,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.type, 'RESPONSE');
        expect(log.endpoint, '/api/v1/test');
        expect(log.statusCode, 200);
        expect(log.timestamp, timestamp);
        expect(log.details['statusCode'], 200);
        expect(log.details['responseSize'], 1024);
      });

      test('logResponse handles different status codes', () {
        final timestamp = DateTime.now();
        
        logger.logResponse(
          endpoint: '/api/v1/test',
          statusCode: 404,
          responseSize: 512,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        final log = logs.first;
        expect(log.statusCode, 404);
      });
    });

    group('Error Logging', () {
      test('logError includes all required fields', () {
        final timestamp = DateTime.now();
        
        logger.logError(
          endpoint: '/api/v1/test',
          errorCode: 'NETWORK_ERROR',
          errorMessage: 'Connection timeout',
          timestamp: timestamp,
          statusCode: 500,
          retryCount: 2,
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.type, 'ERROR');
        expect(log.endpoint, '/api/v1/test');
        expect(log.statusCode, 500);
        expect(log.timestamp, timestamp);
        expect(log.details['errorCode'], 'NETWORK_ERROR');
        expect(log.details['errorMessage'], 'Connection timeout');
        expect(log.details['retryCount'], 2);
      });

      test('logError works without optional status code', () {
        final timestamp = DateTime.now();
        
        logger.logError(
          endpoint: '/api/v1/test',
          errorCode: 'VALIDATION_ERROR',
          errorMessage: 'Invalid input',
          timestamp: timestamp,
          retryCount: 0,
        );

        final logs = logger.getLogs();
        final log = logs.first;
        expect(log.statusCode, isNull);
      });
    });

    group('Queue Processing Logging', () {
      test('logQueueProcessing includes all required fields', () {
        final timestamp = DateTime.now();
        
        logger.logQueueProcessing(
          queueSize: 10,
          processedCount: 5,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.type, 'QUEUE_PROCESSING');
        expect(log.timestamp, timestamp);
        expect(log.details['queueSize'], 10);
        expect(log.details['processedCount'], 5);
      });
    });

    group('Session Logging', () {
      test('logSession includes all required fields', () {
        final timestamp = DateTime.now();
        
        logger.logSession(
          sessionId: 'session123',
          action: 'save',
          dataSize: 2048,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 1);
        
        final log = logs.first;
        expect(log.type, 'SESSION');
        expect(log.timestamp, timestamp);
        expect(log.details['sessionId'], 'session123');
        expect(log.details['action'], 'save');
        expect(log.details['dataSize'], 2048);
      });

      test('logSession handles different actions', () {
        final timestamp = DateTime.now();
        
        logger.logSession(
          sessionId: 'session123',
          action: 'restore',
          dataSize: 1024,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        final log = logs.first;
        expect(log.details['action'], 'restore');
      });
    });

    group('Log Management', () {
      test('getLogs returns all logs', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test1',
          method: 'POST',
          timestamp: timestamp,
        );
        
        logger.logResponse(
          endpoint: '/api/v1/test1',
          statusCode: 200,
          responseSize: 1024,
          timestamp: timestamp,
        );

        final logs = logger.getLogs();
        expect(logs.length, 2);
      });

      test('getLogsByType filters by type', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test1',
          method: 'POST',
          timestamp: timestamp,
        );
        
        logger.logResponse(
          endpoint: '/api/v1/test1',
          statusCode: 200,
          responseSize: 1024,
          timestamp: timestamp,
        );
        
        logger.logError(
          endpoint: '/api/v1/test2',
          errorCode: 'ERROR',
          errorMessage: 'Failed',
          timestamp: timestamp,
          retryCount: 0,
        );

        final requestLogs = logger.getLogsByType('REQUEST');
        final responseLogs = logger.getLogsByType('RESPONSE');
        final errorLogs = logger.getLogsByType('ERROR');

        expect(requestLogs.length, 1);
        expect(responseLogs.length, 1);
        expect(errorLogs.length, 1);
      });

      test('getLogsByEndpoint filters by endpoint', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test1',
          method: 'POST',
          timestamp: timestamp,
        );
        
        logger.logRequest(
          endpoint: '/api/v1/test2',
          method: 'GET',
          timestamp: timestamp,
        );
        
        logger.logResponse(
          endpoint: '/api/v1/test1',
          statusCode: 200,
          responseSize: 1024,
          timestamp: timestamp,
        );

        final test1Logs = logger.getLogsByEndpoint('/api/v1/test1');
        final test2Logs = logger.getLogsByEndpoint('/api/v1/test2');

        expect(test1Logs.length, 2);
        expect(test2Logs.length, 1);
      });

      test('clearLogs removes all logs', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test',
          method: 'POST',
          timestamp: timestamp,
        );
        
        logger.logResponse(
          endpoint: '/api/v1/test',
          statusCode: 200,
          responseSize: 1024,
          timestamp: timestamp,
        );

        expect(logger.getLogs().length, 2);
        
        logger.clearLogs();
        
        expect(logger.getLogs().length, 0);
      });

      test('maintains max log entries limit', () {
        final timestamp = DateTime.now();
        
        // Add more than 1000 logs (max limit)
        for (int i = 0; i < 1100; i++) {
          logger.logRequest(
            endpoint: '/api/v1/test$i',
            method: 'POST',
            timestamp: timestamp,
          );
        }

        final logs = logger.getLogs();
        expect(logs.length, 1000);
        
        // Verify oldest logs were removed (FIFO)
        expect(logs.first.endpoint, '/api/v1/test100');
        expect(logs.last.endpoint, '/api/v1/test1099');
      });
    });

    group('Export Logs', () {
      test('exportLogs returns JSON-compatible list', () {
        final timestamp = DateTime.now();
        
        logger.logRequest(
          endpoint: '/api/v1/test',
          method: 'POST',
          timestamp: timestamp,
          officerId: 'officer123',
          deviceId: 'device456',
        );

        final exported = logger.exportLogs();
        expect(exported, isList);
        expect(exported.length, 1);
        
        final exportedLog = exported.first;
        expect(exportedLog, isA<Map<String, dynamic>>());
        expect(exportedLog['type'], 'REQUEST');
        expect(exportedLog['endpoint'], '/api/v1/test');
        expect(exportedLog['method'], 'POST');
        expect(exportedLog['officerId'], 'officer123');
        expect(exportedLog['deviceId'], 'device456');
      });
    });
  });
}
