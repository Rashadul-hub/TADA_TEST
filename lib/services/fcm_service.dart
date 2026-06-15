import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tada_tracking_system/services/bill_notification_handler.dart';

/// Service for Firebase Cloud Messaging (FCM) setup and management
/// 
/// Handles:
/// - Firebase initialization
/// - FCM token management
/// - Notification permission requests
/// - Notification preference storage
/// - FCM message handling
/// 
/// Requirements: 15.5, 15.6, 15.7
class FCMService {
  static final FCMService _instance = FCMService._();

  factory FCMService() => _instance;

  FCMService._();

  late FirebaseMessaging _firebaseMessaging;
  late SharedPreferences _prefs;
  bool _initialized = false;

  // Preference keys
  static const String _notificationPermissionKey = 'notification_permission_granted';
  static const String _notificationPreferencesKey = 'notification_preferences_enabled';
  static const String _fcmTokenKey = 'fcm_token';

  /// Initialize Firebase and FCM
  /// 
  /// Must be called before using any FCM functionality.
  /// Sets up Firebase, requests permissions, and configures message handlers.
  /// 
  /// [onMessageReceived] - Callback for handling foreground messages
  /// [onMessageOpenedApp] - Callback for handling notification taps
  /// 
  /// Requirements: 15.5, 15.6, 15.7
  Future<void> initialize({
    required Function(RemoteMessage message) onMessageReceived,
    required Function(RemoteMessage message) onMessageOpenedApp,
  }) async {
    if (_initialized) {
      if (kDebugMode) {
        print('✓ [FCMService] Already initialized');
      }
      return;
    }

    try {
      // Initialize Firebase
      await Firebase.initializeApp();
      _firebaseMessaging = FirebaseMessaging.instance;
      _prefs = await SharedPreferences.getInstance();

      if (kDebugMode) {
        print('✓ [FCMService] Firebase initialized');
      }

      // Request notification permissions
      await _requestNotificationPermissions();

      // Get and store FCM token
      await _updateFCMToken();

      // Set up message handlers
      _setupMessageHandlers(onMessageReceived, onMessageOpenedApp);

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        _storeFCMToken(newToken);
        if (kDebugMode) {
          print('🔄 [FCMService] FCM token refreshed: $newToken');
        }
      });

      _initialized = true;

      if (kDebugMode) {
        print('✓ [FCMService] Initialization complete');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [FCMService] Initialization failed: $e');
      }
      rethrow;
    }
  }

  /// Request notification permissions from the user
  /// 
  /// Requests permissions on first launch and stores the user's choice.
  /// Handles permission denial gracefully by continuing without notifications.
  /// 
  /// Requirements: 15.5, 15.6
  Future<void> _requestNotificationPermissions() async {
    try {
      // Check if we've already asked for permissions
      final hasAskedBefore = _prefs.containsKey(_notificationPermissionKey);

      if (hasAskedBefore) {
        if (kDebugMode) {
          print('ℹ️  [FCMService] Permission already requested before');
        }
        return;
      }

      // Request notification permissions
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // Store the permission result
      final granted = settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      await _prefs.setBool(_notificationPermissionKey, granted);
      await _prefs.setBool(_notificationPreferencesKey, granted);

      if (kDebugMode) {
        print('📱 [FCMService] Notification permission: ${granted ? 'GRANTED' : 'DENIED'}');
        print('   Authorization status: ${settings.authorizationStatus}');
      }

      if (!granted) {
        if (kDebugMode) {
          print('ℹ️  [FCMService] User denied notification permission - app will continue without notifications');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️  [FCMService] Error requesting permissions: $e');
      }
      // Continue without notifications if permission request fails
    }
  }

  /// Update and store FCM token
  /// 
  /// Retrieves the current FCM token and stores it for later use.
  /// The token is needed to send targeted notifications to this device.
  Future<void> _updateFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();

      if (token != null) {
        await _storeFCMToken(token);
        if (kDebugMode) {
          print('✓ [FCMService] FCM token obtained: ${token.substring(0, 20)}...');
        }
      } else {
        if (kDebugMode) {
          print('⚠️  [FCMService] Failed to get FCM token');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [FCMService] Error getting FCM token: $e');
      }
    }
  }

  /// Store FCM token in preferences
  /// 
  /// [token] - The FCM token to store
  Future<void> _storeFCMToken(String token) async {
    try {
      await _prefs.setString(_fcmTokenKey, token);
      if (kDebugMode) {
        print('💾 [FCMService] FCM token stored');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [FCMService] Error storing FCM token: $e');
      }
    }
  }

  /// Set up message handlers for different scenarios
  /// 
  /// Configures handlers for:
  /// - Foreground messages (app is open)
  /// - Background messages (app is in background)
  /// - Notification taps (user opens notification)
  /// 
  /// [onMessageReceived] - Callback for foreground messages
  /// [onMessageOpenedApp] - Callback for notification taps
  void _setupMessageHandlers(
    Function(RemoteMessage message) onMessageReceived,
    Function(RemoteMessage message) onMessageOpenedApp,
  ) {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('📬 [FCMService] Foreground message received');
        print('   Title: ${message.notification?.title}');
        print('   Body: ${message.notification?.body}');
      }

      onMessageReceived(message);
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

    // Handle notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('👆 [FCMService] Notification opened from background');
      }

      onMessageOpenedApp(message);
    });

    // Handle notification tap when app is terminated
    _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        if (kDebugMode) {
          print('👆 [FCMService] Notification opened from terminated state');
        }

        onMessageOpenedApp(message);
      }
    });

    if (kDebugMode) {
      print('✓ [FCMService] Message handlers configured');
    }
  }

  /// Handle background messages
  /// 
  /// This is a top-level function that handles messages when the app
  /// is in the background or terminated.
  /// 
  /// [message] - The FCM message
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    if (kDebugMode) {
      print('📬 [FCMService] Background message received');
      print('   Title: ${message.notification?.title}');
      print('   Body: ${message.notification?.body}');
    }

    // Handle the message (e.g., show notification)
    // This is called by FCM plugin automatically
  }

  /// Get stored FCM token
  /// 
  /// Returns the FCM token stored in preferences, or null if not available.
  String? getFCMToken() {
    return _prefs.getString(_fcmTokenKey);
  }

  /// Check if notification permissions are granted
  /// 
  /// Returns true if the user has granted notification permissions.
  bool areNotificationsEnabled() {
    return _prefs.getBool(_notificationPreferencesKey) ?? false;
  }

  /// Enable notifications
  /// 
  /// Updates the notification preference to enabled.
  /// 
  /// Requirements: 15.7
  Future<void> enableNotifications() async {
    try {
      await _prefs.setBool(_notificationPreferencesKey, true);
      if (kDebugMode) {
        print('✓ [FCMService] Notifications enabled');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [FCMService] Error enabling notifications: $e');
      }
    }
  }

  /// Disable notifications
  /// 
  /// Updates the notification preference to disabled.
  /// 
  /// Requirements: 15.7
  Future<void> disableNotifications() async {
    try {
      await _prefs.setBool(_notificationPreferencesKey, false);
      if (kDebugMode) {
        print('✓ [FCMService] Notifications disabled');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [FCMService] Error disabling notifications: $e');
      }
    }
  }

  /// Get notification preferences
  /// 
  /// Returns a map containing the current notification preferences.
  Map<String, bool> getNotificationPreferences() {
    return {
      'enabled': areNotificationsEnabled(),
      'permissionGranted': _prefs.getBool(_notificationPermissionKey) ?? false,
    };
  }

  /// Dispose the service
  void dispose() {
    if (kDebugMode) {
      print('🗑️  [FCMService] Disposing');
    }
  }
}
