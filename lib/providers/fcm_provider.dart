import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/services/fcm_service.dart';
import 'package:tada_tracking_system/services/bill_notification_handler.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';

/// Provider for FCM service
final fcmServiceProvider = Provider<FCMService>((ref) {
  return FCMService();
});

/// Provider for FCM initialization
/// 
/// Initializes Firebase Cloud Messaging on app startup.
/// Handles foreground and background messages.
final fcmInitializationProvider = FutureProvider<void>((ref) async {
  final fcmService = ref.watch(fcmServiceProvider);
  final billNotificationHandler = BillNotificationHandler();

  // Initialize FCM with message handlers
  await fcmService.initialize(
    onMessageReceived: (RemoteMessage message) {
      // Handle foreground message
      _handleForegroundMessage(message, billNotificationHandler);
    },
    onMessageOpenedApp: (RemoteMessage message) {
      // Handle notification tap
      _handleNotificationTap(message, ref);
    },
  );
});

/// Handle foreground message
/// 
/// When the app is in the foreground and receives a message,
/// show a local notification using the BillNotificationHandler.
void _handleForegroundMessage(
  RemoteMessage message,
  BillNotificationHandler handler,
) {
  final data = message.data;

  // Extract bill information from FCM message
  final billId = data['billId'] as String?;
  final status = data['status'] as String?;

  if (billId != null && status != null) {
    // Handle the message through the notification handler
    handler.handleFcmMessage(data);
  }
}

/// Handle notification tap
/// 
/// When the user taps on a notification, navigate to the bill detail screen.
void _handleNotificationTap(RemoteMessage message, Ref ref) {
  final data = message.data;
  final billId = data['billId'] as String?;

  if (billId != null) {
    // Refresh bill status in the provider
    ref.read(billProvider.notifier).refreshBillStatus(billId);

    // Navigation will be handled by the BillNotificationHandler callback
    // which is set up in the app initialization
  }
}

/// Provider for notification preferences
final notificationPreferencesProvider = StateProvider<Map<String, bool>>((ref) {
  final fcmService = ref.watch(fcmServiceProvider);
  return fcmService.getNotificationPreferences();
});

/// Provider for enabling/disabling notifications
final notificationToggleProvider = StateNotifierProvider<
    NotificationToggleNotifier,
    bool>((ref) {
  final fcmService = ref.watch(fcmServiceProvider);
  return NotificationToggleNotifier(fcmService);
});

/// State notifier for toggling notifications
class NotificationToggleNotifier extends StateNotifier<bool> {
  final FCMService _fcmService;

  NotificationToggleNotifier(this._fcmService)
      : super(_fcmService.areNotificationsEnabled());

  /// Toggle notification preference
  Future<void> toggle() async {
    if (state) {
      await _fcmService.disableNotifications();
      state = false;
    } else {
      await _fcmService.enableNotifications();
      state = true;
    }
  }

  /// Enable notifications
  Future<void> enable() async {
    await _fcmService.enableNotifications();
    state = true;
  }

  /// Disable notifications
  Future<void> disable() async {
    await _fcmService.disableNotifications();
    state = false;
  }
}
