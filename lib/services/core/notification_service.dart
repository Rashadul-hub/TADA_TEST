import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static final _localNotifications = FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Initialize local notifications for System Tray support
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('ic_bg_service_small');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _localNotifications.initialize(settings);
  }

  /// Show success notification
  Future<void> showSuccess(String message, {Duration duration = const Duration(seconds: 2)}) async {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: duration.inSeconds,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show error notification
  Future<void> showError(String message, {Duration duration = const Duration(seconds: 3)}) async {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: duration.inSeconds,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show info notification
  Future<void> showInfo(String message, {Duration duration = const Duration(seconds: 2)}) async {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: duration.inSeconds,
      backgroundColor: Colors.blue,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show warning notification
  Future<void> showWarning(String message, {Duration duration = const Duration(seconds: 2)}) async {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: duration.inSeconds,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show submission status notification
  Future<void> notifySubmissionStatus(String status, String message) async {
    final color = status == 'approved' ? Colors.green : 
                  status == 'rejected' ? Colors.red : Colors.blue;
    
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show exception alert
  Future<void> notifyException(String exceptionType, String details) async {
    await Fluttertoast.showToast(
      msg: 'Exception: $exceptionType\n$details',
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red.shade700,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// Show loading notification
  Future<void> showLoading(String message) async {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.grey,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  /// FEATURE: High-Fidelity Submission Feedback
  /// Triggers medium haptics, a success toast, and a persistent system tray notification.
  Future<void> showPersistentSubmissionNotification({
    required String submissionId,
    required String distance,
    required String type,
  }) async {
    // 1. Tactile Feedback (The "Physical Receipt")
    await HapticFeedback.mediumImpact();

    // 2. Immediate Toast
    await showSuccess("Visit Data Synced Successfully");

    // 3. System Tray Notification (The "Audit Receipt")
    const androidDetails = AndroidNotificationDetails(
      'visit_submissions_channel',
      'Visit Submissions',
      channelDescription: 'Persistent records for KFL visit synchronizations',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: 'ic_bg_service_small',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      submissionId.hashCode, // Unique ID per submission
      'Visit Sync Confirmed',
      'ID: $submissionId | Mode: $type | Trail: $distance km',
      details,
    );
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await Fluttertoast.cancel();
    await _localNotifications.cancelAll();
  }

  /// Get the FlutterLocalNotificationsPlugin instance
  FlutterLocalNotificationsPlugin getNotificationsPlugin() {
    return _localNotifications;
  }

  /// Show destination reached notification
  /// Triggers haptic feedback, success toast, and system tray notification
  Future<void> showDestinationReached(String destinationName) async {
    // 1. Tactile Feedback
    await HapticFeedback.mediumImpact();

    // 2. Immediate Toast
    await showSuccess('Destination reached: $destinationName');

    // 3. System Tray Notification
    const androidDetails = AndroidNotificationDetails(
      'destination_verification_channel',
      'Destination Verification',
      channelDescription: 'Notifications for destination arrival',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: 'ic_bg_service_small',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID based on timestamp
      'Destination Reached',
      'You have arrived at $destinationName',
      details,
    );

    print('✓ [NotificationService] Destination reached notification sent: $destinationName');
  }
}
