import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

@pragma('vm:entry-point')
class BackgroundLocationService {
  static const String notificationChannelId = 'visit_tracking_channel';
  static const int notificationId = 888;
  static SharedPreferences? _cachedPrefs;

  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      notificationChannelId,
      'Visit Tracking Service',
      description: 'Maintains GPS tracking during active visits.',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: notificationChannelId,
        initialNotificationTitle: 'Visit Tracking Active',
        initialNotificationContent: 'Tracking your GEO location...',
        foregroundServiceNotificationId: notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    service.on('stopService').listen((event) {
      service.stopSelf();
    });

    // Device Info Logic (Requirement 3.4)
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? deviceId;
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor;
    }

    print('🔄 [BackgroundLocationService] Starting location tracking loop...');
    int updateCount = 0;
    Position? lastPosition; // Track last position for movement detection
    _cachedPrefs ??= await SharedPreferences.getInstance();

    // Collect GPS every 1 second for real-time tracking (like Google Maps)
    // CRITICAL: Use async loop instead of Timer.periodic to ensure sequential execution
    while (true) {
      if (service is AndroidServiceInstance) {
        if (await service.isForegroundService()) {
          await _collectLocationWithRetry(
            service,
            flutterLocalNotificationsPlugin,
            deviceId,
            updateCount,
            (count) => updateCount = count,
            lastPosition,
            (pos) => lastPosition = pos,
            _cachedPrefs!,
          );
        }
      }
      
      // CRITICAL FIX: Adaptive interval based on movement state
      final movementState = _cachedPrefs!.getString('movement_state') ?? 'moving';
      final interval = movementState == 'moving' 
        ? const Duration(seconds: 1)  // CHANGED: 1 second for real-time tracking
        : const Duration(seconds: 15);
      
      // Wait before next collection
      await Future.delayed(interval);
    }
  }

  static Future<void> _collectLocationWithRetry(
    ServiceInstance service,
    FlutterLocalNotificationsPlugin notificationsPlugin,
    String? deviceId,
    int updateCount,
    Function(int) onUpdateCountChange,
    Position? lastPosition,
    Function(Position) onPositionUpdate,
    SharedPreferences prefs,
  ) async {
    const int maxRetries = 2; // Reduced from 4 to 2 for faster response
    const int timeoutSeconds = 5; // Reduced from 15 to 5 seconds
    const List<int> backoffDelays = [0, 1]; // Reduced delays: 0s, 1s

    int retryCount = 0;
    Position? position;
    String? lastError;

    while (retryCount < maxRetries) {
      try {
        // Attempt to get current position with 5-second timeout
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: timeoutSeconds),
        );

        // Success - log and break
        updateCount++;
        
        // CRITICAL FIX: Movement detection based on speed and distance
        double distanceChange = 0.0;
        if (lastPosition != null) {
          distanceChange = Geolocator.distanceBetween(
            lastPosition.latitude,
            lastPosition.longitude,
            position.latitude,
            position.longitude,
          );
        }
        
        final speed = position.speed;
        
        // IMPROVED: More robust movement detection to handle GPS drift
        // Consider moving if EITHER:
        // 1. Speed is high (> 1.0 m/s = 3.6 km/h = walking speed)
        // 2. Distance change is significant (> 20m to account for GPS drift and filter noise)
        // This prevents GPS drift from triggering "moving" state when stationary
        final isMoving = speed > 1.0 || distanceChange > 20.0;
        
        // Store movement state for adaptive interval
        await prefs.setString('movement_state', isMoving ? 'moving' : 'stationary');
        
        // Log movement state transitions
        if (isMoving) {
          print('🏃 [BackgroundLocationService] Moving detected (speed: ${speed.toStringAsFixed(1)} m/s, distance: ${distanceChange.toStringAsFixed(1)} m) - using 2s interval');
        } else {
          print('🛑 [BackgroundLocationService] Stationary detected (speed: ${speed.toStringAsFixed(1)} m/s, distance: ${distanceChange.toStringAsFixed(1)} m) - using 15s interval');
        }
        
        print('✅ [BackgroundLocationService] Location collected successfully on attempt ${retryCount + 1}');
        print('📍 [BackgroundLocationService] Update #$updateCount: Lat=${position.latitude.toStringAsFixed(4)}, Lon=${position.longitude.toStringAsFixed(4)}, Accuracy=${position.accuracy.toStringAsFixed(1)}m');

        // Update last position for next movement detection
        onPositionUpdate(position);

        // Send update to main app
        service.invoke('update', {
          "latitude": position.latitude,
          "longitude": position.longitude,
          "accuracy": position.accuracy,
          "altitude": position.altitude,
          "speed": position.speed,
          "heading": position.heading, // Direction user is facing
          "deviceId": deviceId,
          "timestamp": DateTime.now().toIso8601String(),
        });

        // Update notification
        notificationsPlugin.show(
          notificationId,
          'Visit Tracking Active',
          'Location: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              notificationChannelId,
              'Visit Tracking Service',
              icon: 'ic_bg_service_small',
              ongoing: true,
            ),
          ),
        );

        onUpdateCountChange(updateCount);
        return; // Exit on success
      } catch (e) {
        lastError = e.toString();
        retryCount++;

        if (retryCount < maxRetries) {
          final backoffDelay = backoffDelays[retryCount - 1];
          print('⚠️  [BackgroundLocationService] Attempt $retryCount failed: $e');
          if (backoffDelay > 0) {
            print('🔄 [BackgroundLocationService] Retrying in ${backoffDelay}s (attempt ${retryCount + 1}/$maxRetries)');
            await Future.delayed(Duration(seconds: backoffDelay));
          } else {
            print('🔄 [BackgroundLocationService] Retrying immediately (attempt ${retryCount + 1}/$maxRetries)');
          }
        } else {
          print('❌ [BackgroundLocationService] All $maxRetries retry attempts failed');
          print('❌ [BackgroundLocationService] Last error: $lastError');
        }
      }
    }

    // All retries exhausted - log but continue service
    print('⚠️  [BackgroundLocationService] Location collection cycle failed after $maxRetries attempts');
    print('⚠️  [BackgroundLocationService] Service will continue running and retry in next cycle');
  }

  static void dispose() {
    _cachedPrefs = null;
    print('🛑 [BackgroundLocationService] Disposed cached preferences');
  }
}
