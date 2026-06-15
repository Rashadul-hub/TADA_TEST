import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tada_tracking_system/services/bill_sync_service.dart';

/// Handler for bill status change notifications
/// 
/// Integrates with Firebase Cloud Messaging (FCM) to receive push notifications
/// when bill status changes (APPROVED, PAID, REJECTED) and displays local
/// notifications to the officer. When tapped, notifications navigate to the
/// bill detail screen.
/// 
/// Features:
/// - Initialize local notifications with proper channels
/// - Handle FCM messages and extract bill information
/// - Show appropriate notification messages based on bill status
/// - Navigate to bill detail screen when notification is tapped
/// - Request and handle notification permissions
/// 
/// Requirements: 15.1, 15.2, 15.3, 15.4, 15.5
class BillNotificationHandler {
  // Singleton instance
  static final BillNotificationHandler _instance = BillNotificationHandler._();

  factory BillNotificationHandler() => _instance;

  BillNotificationHandler._();

  late FlutterLocalNotificationsPlugin _notificationsPlugin;
  // late BillSyncService _syncService;
  BillSyncService? _syncService;

  bool _initialized = false;

  // Callback for notification tap - will be set by the app
  Function(String billId)? _onNotificationTapped;

  /// Initialize the notification handler
  /// 
  /// Sets up local notifications with Android and iOS configurations.
  /// Must be called before handling any FCM messages.
  /// 
  /// [notificationsPlugin] - The FlutterLocalNotificationsPlugin instance
  /// [syncService] - The BillSyncService for syncing bill status (can be null initially)
  /// [onNotificationTapped] - Callback when notification is tapped with billId
  Future<void> initialize({
    required FlutterLocalNotificationsPlugin notificationsPlugin,
    BillSyncService? syncService,
    Function(String billId)? onNotificationTapped,
  }) async {
    if (_initialized) {
      if (kDebugMode) {
        print('BillNotificationHandler already initialized');
      }
      return;
    }

    _notificationsPlugin = notificationsPlugin;
    _syncService = syncService;
    _onNotificationTapped = onNotificationTapped;

    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
    );

    _initialized = true;

    if (kDebugMode) {
      print('✓ [BillNotificationHandler] Initialized successfully');
    }
  }

  /// Ensure the handler is initialized before operations
  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'BillNotificationHandler not initialized. Call initialize() first.',
      );
    }
  }

  /// Handle FCM message
  /// 
  /// Processes incoming FCM messages containing bill status updates.
  /// Extracts bill information, syncs the bill status, and shows a
  /// local notification to the user.
  /// 
  /// Expected FCM message data format:
  /// ```json
  /// {
  ///   "billId": "bill_123",
  ///   "status": "approved|paid|rejected",
  ///   "paymentReference": "PAY_REF_123" (optional, for paid status),
  ///   "rejectionReason": "Reason text" (optional, for rejected status)
  /// }
  /// ```
  /// 
  /// [message] - The FCM message data as a Map
  /// 
  /// Requirements: 15.1, 15.2, 15.3
  Future<void> handleFcmMessage(Map<String, dynamic> message) async {
    _ensureInitialized();

    try {
      final billId = message['billId'] as String?;
      final status = message['status'] as String?;

      if (billId == null || status == null) {
        if (kDebugMode) {
          print('⚠️  [BillNotificationHandler] Invalid FCM message: missing billId or status');
        }
        return;
      }

      if (kDebugMode) {
        print('📬 [BillNotificationHandler] Received FCM message for bill: $billId, status: $status');
      }

      // Sync bill status to update local cache (if syncService is available)
      if (_syncService != null) {
        final syncSuccess = await _syncService!.syncBillStatus(billId);

        if (kDebugMode) {
          if (syncSuccess) {
            print('✓ [BillNotificationHandler] Bill status synced successfully');
          } else {
            print('⚠️  [BillNotificationHandler] Failed to sync bill status');
          }
        }
      } else {
        if (kDebugMode) {
          print('ℹ️  [BillNotificationHandler] SyncService not available, skipping sync');
        }
      }

      // Show local notification
      await _showNotification(
        billId: billId,
        status: status,
        paymentReference: message['paymentReference'] as String?,
        rejectionReason: message['rejectionReason'] as String?,
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ [BillNotificationHandler] Error handling FCM message: $e');
      }
    }
  }

  /// Show local notification
  /// 
  /// Displays a local notification with appropriate title and body based
  /// on the bill status. Different messages are shown for APPROVED, PAID,
  /// and REJECTED statuses.
  /// 
  /// [billId] - The ID of the bill
  /// [status] - The bill status (approved, paid, rejected)
  /// [paymentReference] - Optional payment reference for paid status
  /// [rejectionReason] - Optional rejection reason for rejected status
  /// 
  /// Requirements: 15.2, 15.3
  Future<void> _showNotification({
    required String billId,
    required String status,
    String? paymentReference,
    String? rejectionReason,
  }) async {
    String title;
    String body;

    // Determine notification content based on status
    switch (status.toLowerCase()) {
      case 'approved':
        title = 'Bill Approved ✓';
        body = 'Your bill has been approved and is being processed for payment.';
        break;

      case 'paid':
        title = 'Payment Processed 💰';
        if (paymentReference != null && paymentReference.isNotEmpty) {
          body = 'Payment processed successfully.\nReference: $paymentReference';
        } else {
          body = 'Your payment has been processed successfully.';
        }
        break;

      case 'rejected':
        title = 'Bill Rejected ✗';
        if (rejectionReason != null && rejectionReason.isNotEmpty) {
          body = 'Your bill has been rejected.\nReason: $rejectionReason';
        } else {
          body = 'Your bill has been rejected. Please review the details.';
        }
        break;

      default:
        if (kDebugMode) {
          print('⚠️  [BillNotificationHandler] Unknown status: $status');
        }
        return;
    }

    // Configure Android notification details
    const androidDetails = AndroidNotificationDetails(
      'bill_status_channel',
      'Bill Status Updates',
      channelDescription: 'Notifications for bill status changes (approved, paid, rejected)',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
    );

    // Configure iOS notification details
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show notification with billId as payload for navigation
    await _notificationsPlugin.show(
      billId.hashCode, // Unique ID per bill
      title,
      body,
      notificationDetails,
      payload: billId,
    );

    if (kDebugMode) {
      print('✓ [BillNotificationHandler] Notification shown: $title');
    }
  }

  /// Handle notification tap
  /// 
  /// Called when the user taps on a notification. Extracts the billId
  /// from the payload and invokes the navigation callback to open the
  /// bill detail screen.
  /// 
  /// [response] - The notification response containing the payload
  /// 
  /// Requirements: 15.4
  void _handleNotificationResponse(NotificationResponse response) {
    final billId = response.payload;

    if (billId != null && billId.isNotEmpty) {
      if (kDebugMode) {
        print('👆 [BillNotificationHandler] Notification tapped for bill: $billId');
      }

      // Invoke navigation callback if set
      if (_onNotificationTapped != null) {
        _onNotificationTapped!(billId);
      } else {
        if (kDebugMode) {
          print('⚠️  [BillNotificationHandler] No navigation callback set');
        }
      }
    }
  }

  /// Request notification permissions
  /// 
  /// Requests notification permissions from the user. Should be called
  /// on first app launch or when the user wants to enable notifications.
  /// 
  /// Returns true if permissions are granted, false otherwise.
  /// 
  /// Requirements: 15.5
  Future<bool> requestPermissions() async {
    _ensureInitialized();

    try {
      // Request permissions for Android 13+ and iOS
      final androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      final iosImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      bool granted = true;

      // Request Android permissions (Android 13+)
      if (androidImplementation != null) {
        final androidGranted = await androidImplementation.requestNotificationsPermission();
        granted = androidGranted ?? false;

        if (kDebugMode) {
          print('📱 [BillNotificationHandler] Android notification permission: $granted');
        }
      }

      // Request iOS permissions
      if (iosImplementation != null) {
        final iosGranted = await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        granted = iosGranted ?? false;

        if (kDebugMode) {
          print('📱 [BillNotificationHandler] iOS notification permission: $granted');
        }
      }

      return granted;
    } catch (e) {
      if (kDebugMode) {
        print('❌ [BillNotificationHandler] Error requesting permissions: $e');
      }
      return false;
    }
  }

  /// Check if notification permissions are granted
  /// 
  /// Returns true if notification permissions are granted, false otherwise.
  Future<bool> arePermissionsGranted() async {
    _ensureInitialized();

    try {
      // Check Android permissions
      final androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        final granted = await androidImplementation.areNotificationsEnabled();
        return granted ?? false;
      }

      // For iOS, we assume permissions are granted if we reach here
      // (iOS doesn't provide a direct way to check permission status)
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ [BillNotificationHandler] Error checking permissions: $e');
      }
      return false;
    }
  }

  /// Set the navigation callback
  /// 
  /// Updates the callback function that will be invoked when a notification
  /// is tapped. This allows the app to navigate to the bill detail screen.
  /// 
  /// [callback] - Function that takes a billId and handles navigation
  void setNavigationCallback(Function(String billId) callback) {
    _onNotificationTapped = callback;

    if (kDebugMode) {
      print('✓ [BillNotificationHandler] Navigation callback set');
    }
  }

  /// Set the sync service
  /// 
  /// Updates the sync service reference after initialization.
  /// This is useful when the sync service becomes available after
  /// the notification handler is initialized.
  /// 
  /// [syncService] - The BillSyncService instance
  void setSyncService(BillSyncService syncService) {
    _syncService = syncService;

    if (kDebugMode) {
      print('✓ [BillNotificationHandler] Sync service set');
    }
  }

  /// Dispose the handler and clean up resources
  void dispose() {
    if (kDebugMode) {
      print('🗑️  [BillNotificationHandler] Disposing');
    }

    _onNotificationTapped = null;
    _initialized = false;
  }
}
