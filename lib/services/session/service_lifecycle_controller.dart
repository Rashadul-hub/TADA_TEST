import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tada_tracking_system/models/app_state.dart';

/// Represents the current state of the background service.
enum ServiceStatus {
  idle,      // No session active
  starting,  // Service startup in progress
  running,   // Service actively collecting GPS
  stopping,  // Shutdown in progress
  stopped,   // Service stopped cleanly
  error,     // Service encountered error
}

/// Manages explicit start/stop of background service with proper state transitions.
///
/// Coordinates service lifecycle with permission checks and error handling.
/// Ensures clean startup and shutdown without orphaned processes.
abstract class ServiceLifecycleController {
  /// Start background service for active visit.
  ///
  /// Verifies location permissions are granted before starting.
  /// Transitions service to running state.
  ///
  /// Throws [PermissionDeniedException] if location permissions not granted.
  /// Throws [Exception] if service startup fails.
  Future<void> startTracking(String visitId, VisitType visitType);

  /// Stop background service and finalize tracking.
  ///
  /// Signals service to stop and waits for clean shutdown.
  /// Transitions service to stopped state.
  ///
  /// Throws [Exception] if service stop fails.
  Future<void> stopTracking();

  /// Check if service is currently running.
  ///
  /// Returns true if service is actively collecting GPS, false otherwise.
  Future<bool> isServiceRunning();

  /// Get current service status.
  ///
  /// Returns current [ServiceStatus] enum value.
  Future<ServiceStatus> getServiceStatus();
}

/// Default implementation of ServiceLifecycleController.
class FlutterBackgroundServiceLifecycleController implements ServiceLifecycleController {
  ServiceStatus _status = ServiceStatus.idle;

  @override
  Future<void> startTracking(String visitId, VisitType visitType) async {
    try {
      _status = ServiceStatus.starting;

      // Check location permissions
      final permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        print('⚠️  [ServiceLifecycleController] Location permission denied, requesting...');
        final result = await Geolocator.requestPermission();

        if (result == LocationPermission.denied || result == LocationPermission.deniedForever) {
          _status = ServiceStatus.error;
          throw PermissionDeniedException('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _status = ServiceStatus.error;
        throw PermissionDeniedException('Location permission denied forever');
      }

      print('✓ [ServiceLifecycleController] Location permissions verified');

      // Start background service
      final service = FlutterBackgroundService();

      if (!(await service.isRunning())) {
        print('🔄 [ServiceLifecycleController] Starting background service...');
        service.startService();

        // Give service time to start
        await Future.delayed(const Duration(milliseconds: 500));
      } else {
        print('✅ [ServiceLifecycleController] Background service already running');
      }

      _status = ServiceStatus.running;
      print('✓ [ServiceLifecycleController] Service started successfully');
    } catch (e) {
      _status = ServiceStatus.error;
      print('❌ [ServiceLifecycleController] Error starting service: $e');
      rethrow;
    }
  }

  @override
  Future<void> stopTracking() async {
    try {
      _status = ServiceStatus.stopping;

      final service = FlutterBackgroundService();

      if (await service.isRunning()) {
        print('🛑 [ServiceLifecycleController] Stopping background service...');
        service.invoke('stopService');

        // Give service time to stop
        await Future.delayed(const Duration(milliseconds: 500));
      }

      _status = ServiceStatus.stopped;
      print('✓ [ServiceLifecycleController] Service stopped successfully');
    } catch (e) {
      _status = ServiceStatus.error;
      print('❌ [ServiceLifecycleController] Error stopping service: $e');
      rethrow;
    }
  }

  @override
  Future<bool> isServiceRunning() async {
    try {
      final service = FlutterBackgroundService();
      final running = await service.isRunning();
      return running;
    } catch (e) {
      print('⚠️  [ServiceLifecycleController] Error checking service status: $e');
      return false;
    }
  }

  @override
  Future<ServiceStatus> getServiceStatus() async {
    return _status;
  }
}

/// Exception thrown when location permissions are denied.
class PermissionDeniedException implements Exception {
  final String message;

  PermissionDeniedException(this.message);

  @override
  String toString() => 'PermissionDeniedException: $message';
}
