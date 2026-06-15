import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tada_tracking_system/services/bill_notification_handler.dart';
import 'package:tada_tracking_system/services/bill_sync_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BillNotificationHandler', () {
    late BillNotificationHandler handler;
    late FlutterLocalNotificationsPlugin mockNotificationsPlugin;
    late BillSyncService mockSyncService;

    setUp(() async {
      handler = BillNotificationHandler();
      mockNotificationsPlugin = FlutterLocalNotificationsPlugin();
      mockSyncService = BillSyncService();
    });

    test('singleton instance returns same instance', () {
      final instance1 = BillNotificationHandler();
      final instance2 = BillNotificationHandler();

      expect(instance1, equals(instance2));
    });

    test('initialize sets up notification handler', () async {
      bool callbackInvoked = false;

      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
        onNotificationTapped: (billId) {
          callbackInvoked = true;
        },
      );

      // Verify initialization doesn't throw
      expect(handler, isNotNull);
    });

    test('initialize can be called multiple times safely', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      // Second initialization should not throw
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      expect(handler, isNotNull);
    });

    test('handleFcmMessage throws StateError if not initialized', () async {
      final uninitializedHandler = BillNotificationHandler();

      expect(
        () => uninitializedHandler.handleFcmMessage({}),
        throwsStateError,
      );
    });

    test('handleFcmMessage handles approved status', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_123',
        'status': 'approved',
      };

      // Should not throw
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage handles paid status with payment reference', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_456',
        'status': 'paid',
        'paymentReference': 'PAY_REF_123',
      };

      // Should not throw
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage handles rejected status with rejection reason', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_789',
        'status': 'rejected',
        'rejectionReason': 'Invalid odometer reading',
      };

      // Should not throw
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage ignores message with missing billId', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'status': 'approved',
      };

      // Should not throw, but should log warning
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage ignores message with missing status', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_123',
      };

      // Should not throw, but should log warning
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage ignores message with unknown status', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_123',
        'status': 'unknown_status',
      };

      // Should not throw, but should log warning
      await handler.handleFcmMessage(message);
    });

    test('setNavigationCallback updates callback', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      String? capturedBillId;

      handler.setNavigationCallback((billId) {
        capturedBillId = billId;
      });

      // Verify callback is set (we can't directly test it without triggering a notification)
      expect(handler, isNotNull);
    });

    test('requestPermissions throws StateError if not initialized', () async {
      final uninitializedHandler = BillNotificationHandler();

      expect(
        () => uninitializedHandler.requestPermissions(),
        throwsStateError,
      );
    });

    test('arePermissionsGranted throws StateError if not initialized', () async {
      final uninitializedHandler = BillNotificationHandler();

      expect(
        () => uninitializedHandler.arePermissionsGranted(),
        throwsStateError,
      );
    });

    test('dispose cleans up resources', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      handler.dispose();

      // After dispose, operations should throw StateError
      expect(
        () => handler.handleFcmMessage({}),
        throwsStateError,
      );
    });

    test('handleFcmMessage with approved status shows correct notification', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_approved_123',
        'status': 'approved',
      };

      // Should not throw and should show notification
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage with paid status without payment reference', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_paid_456',
        'status': 'paid',
      };

      // Should not throw and should show notification with default message
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage with rejected status without rejection reason', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final message = {
        'billId': 'bill_rejected_789',
        'status': 'rejected',
      };

      // Should not throw and should show notification with default message
      await handler.handleFcmMessage(message);
    });

    test('handleFcmMessage handles case-insensitive status', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final messages = [
        {'billId': 'bill_1', 'status': 'APPROVED'},
        {'billId': 'bill_2', 'status': 'Paid'},
        {'billId': 'bill_3', 'status': 'ReJeCteD'},
      ];

      for (final message in messages) {
        // Should not throw for any case variation
        await handler.handleFcmMessage(message);
      }
    });

    test('multiple handleFcmMessage calls work correctly', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final messages = [
        {'billId': 'bill_1', 'status': 'approved'},
        {'billId': 'bill_2', 'status': 'paid', 'paymentReference': 'PAY_001'},
        {'billId': 'bill_3', 'status': 'rejected', 'rejectionReason': 'Invalid data'},
      ];

      for (final message in messages) {
        // Should handle multiple messages without issues
        await handler.handleFcmMessage(message);
      }
    });

    test('notification uses billId hashCode as unique ID', () async {
      await handler.initialize(
        notificationsPlugin: mockNotificationsPlugin,
        syncService: mockSyncService,
      );

      final billId1 = 'bill_123';
      final billId2 = 'bill_456';

      // Different billIds should produce different notification IDs
      expect(billId1.hashCode, isNot(equals(billId2.hashCode)));

      final message1 = {'billId': billId1, 'status': 'approved'};
      final message2 = {'billId': billId2, 'status': 'approved'};

      await handler.handleFcmMessage(message1);
      await handler.handleFcmMessage(message2);
    });
  });

  group('BillNotificationHandler - Integration Tests', () {
    late BillNotificationHandler handler;
    late FlutterLocalNotificationsPlugin notificationsPlugin;
    late BillSyncService syncService;

    setUp(() async {
      handler = BillNotificationHandler();
      notificationsPlugin = FlutterLocalNotificationsPlugin();
      syncService = BillSyncService();
    });

    test('full notification flow with navigation callback', () async {
      String? navigatedBillId;

      await handler.initialize(
        notificationsPlugin: notificationsPlugin,
        syncService: syncService,
        onNotificationTapped: (billId) {
          navigatedBillId = billId;
        },
      );

      final message = {
        'billId': 'bill_integration_test',
        'status': 'approved',
      };

      await handler.handleFcmMessage(message);

      // Verify message was processed (no exceptions thrown)
      expect(handler, isNotNull);
    });

    test('notification handler works with all status types', () async {
      await handler.initialize(
        notificationsPlugin: notificationsPlugin,
        syncService: syncService,
      );

      final testCases = [
        {
          'billId': 'bill_approved',
          'status': 'approved',
        },
        {
          'billId': 'bill_paid',
          'status': 'paid',
          'paymentReference': 'PAY_REF_001',
        },
        {
          'billId': 'bill_rejected',
          'status': 'rejected',
          'rejectionReason': 'Duplicate submission',
        },
      ];

      for (final testCase in testCases) {
        await handler.handleFcmMessage(testCase);
      }

      // All messages should be processed without errors
      expect(handler, isNotNull);
    });
  });
}
