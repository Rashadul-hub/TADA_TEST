import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:tada_tracking_system/services/location/location_service.dart';
import 'package:tada_tracking_system/services/fcm_service.dart';
import 'package:tada_tracking_system/services/bill_notification_handler.dart';
import 'dart:io';
import 'models/app_state.dart';
import 'services/core/local_database_service.dart';
import 'services/core/notification_service.dart';
import 'services/session/auto_resume_manager.dart';
import 'services/session/session_state_manager.dart';
import 'services/session/service_lifecycle_controller.dart';
import 'app.dart';
import 'services/location/background_location_service.dart';

/// Handles app lifecycle events for cleanup
class AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      // App is being terminated
      LocationService.disposeOSRM();
      print('🛑 [AppLifecycleObserver] App terminated, OSRM disposed');
    }
  }
}

void main() async {
  // Ensure Flutter engine is ready for platform channel calls
  WidgetsFlutterBinding.ensureInitialized();

  // Register app lifecycle observer for cleanup
  WidgetsBinding.instance.addObserver(AppLifecycleObserver());

  /// TESTING WITH PUBLIC OSRM
  LocationService.initializeOSRM('https://router.project-osrm.org');

  // Initialize Local Persistence (Requirement: Rehydration)
  final prefs = await SharedPreferences.getInstance();
  final String? activeVisitId = prefs.getString('active_visit_id');
  
  //  Restore login state from SharedPreferences
  final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final String? sessionId = prefs.getString('session_id');
  final String? userId = prefs.getString('user_id');
  final String? userName = prefs.getString('user_name');
  final String? userRole = prefs.getString('user_role');
  final String? userEmail = prefs.getString('user_email');
  final String? userPhone = prefs.getString('user_phone');
  final String? userBranch = prefs.getString('user_branch');
  
  // Restore attendance state from SharedPreferences
  final bool isPunchedIn = prefs.getBool('is_punched_in') ?? false;

  // 2. Requirement 3.4: Hardware Identity (Device ID)
  final deviceInfo = DeviceInfoPlugin();
  String deviceId = "UNKNOWN";
  try {
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor ?? "UNKNOWN_IOS";
    }
  } catch (e) {
    debugPrint("Failed to get device info: $e");
  }

  // 3. Initialize local database (Hive)
  await LocalDatabaseService.initializeDatabase();

  // 4. Initialize User-Friendly Notifications (Requirement for Submissions)
  await NotificationService().initialize();

  // // 4.5 Initialize Firebase Cloud Messaging (Requirement 15.5, 15.6, 15.7)
  // final fcmService = FCMService();
  // final billNotificationHandler = BillNotificationHandler();
  //
  // try {
  //   await fcmService.initialize(
  //     onMessageReceived: (message) {
  //       // Handle foreground FCM messages
  //       if (message != null) {
  //         billNotificationHandler.handleFcmMessage(message.data);
  //       }
  //     },
  //     onMessageOpenedApp: (message) {
  //       // Handle notification tap - will be handled by BillNotificationHandler callback
  //       if (message != null && kDebugMode) {
  //         print('📬 [main] Notification opened: ${message.data}');
  //       }
  //     },
  //   );
  //
  //   // Initialize local notifications for displaying bill status notifications
  //   // Note: BillSyncService will be injected later when it's available
  //   await billNotificationHandler.initialize(
  //     notificationsPlugin: NotificationService().getNotificationsPlugin(),
  //     syncService: null, // Will be set later via setNavigationCallback
  //     onNotificationTapped: (billId) {
  //       // Navigation will be handled by the app router
  //       if (kDebugMode) {
  //         print('👆 [main] Bill notification tapped: $billId');
  //       }
  //     },
  //   );
  //
  //   if (kDebugMode) {
  //     print('✓ [main] Firebase Cloud Messaging initialized');
  //   }
  // } catch (e) {
  //   if (kDebugMode) {
  //     print('⚠️  [main] FCM initialization failed: $e');
  //   }
  // }

  // 5. Initialize Production Background Tracking (Requirement 5.2/7.1)
  // This maintains GPS trail independently of the UI lifecycle
  await BackgroundLocationService.initializeService();

  // 6. Attempt auto-resume of active session (Requirement 3.1-3.8)
  // This detects and resumes tracking if app was force-killed during an active visit
  final sessionManager = SharedPreferencesSessionManager();
  final serviceController = FlutterBackgroundServiceLifecycleController();
  final autoResumeManager = DefaultAutoResumeManager(
    sessionManager: sessionManager,
    serviceController: serviceController,
  );
  
  bool autoResumed = false;
  String? autoResumedVisitId;
  VisitType? autoResumedVisitType;
  int autoResumedPointsCount = 0;
  
  try {
    autoResumed = await autoResumeManager.attemptAutoResume();
    if (autoResumed) {
      // FEATURE FIX: Retrieve restored session data to pass to app
      final session = await sessionManager.getActiveSession();
      if (session != null) {
        autoResumedVisitId = session.visitId;
        autoResumedVisitType = session.visitType;
        autoResumedPointsCount = session.pointsCollected;
        print('✅ [main] Auto-resumed active session on app startup');
        print('✅ [main] Restored session: visitId=$autoResumedVisitId, type=$autoResumedVisitType, points=$autoResumedPointsCount');
      }
    }
  } catch (e) {
    print('⚠️  [main] Auto-resume failed: $e');
  }

  runApp(
    ProviderScope(
      child: OfficerPanelApp(
        initialVisitId: activeVisitId,
        deviceId: deviceId,
        isLoggedIn: isLoggedIn,
        sessionId: sessionId,
        userId: userId,
        userName: userName,
        userRole: userRole,
        userEmail: userEmail,
        userPhone: userPhone,
        userBranch: userBranch,
        isPunchedIn: isPunchedIn,
        autoResumed: autoResumed,
        autoResumedVisitId: autoResumedVisitId,
        autoResumedVisitType: autoResumedVisitType,
        autoResumedPointsCount: autoResumedPointsCount,
      ),
    ),
  );
}
