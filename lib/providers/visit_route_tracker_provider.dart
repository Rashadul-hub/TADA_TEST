import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_data.dart';
import '../models/app_state.dart';
import '../services/location/location_service.dart';
import '../services/core/local_database_service.dart';
import '../services/session/session_state_manager.dart';
import '../services/session/graceful_shutdown_handler.dart';
import '../services/session/service_lifecycle_controller.dart';
import '../utils/debug_logger.dart';

/// Buffers GPS samples during an active visit (prototype for uploaded trail to server).
class VisitRouteState {
  final List<LocationData> points;
  static const int maxPointsInMemory = 500;
  const VisitRouteState({this.points = const []});

  double get totalKm => LocationService.calculateTotalDistance(points);
}

class VisitRouteTrackerNotifier extends StateNotifier<VisitRouteState> {
  late SessionStateManager _sessionManager;
  late GracefulShutdownHandler _shutdownHandler;
  late ServiceLifecycleController _serviceController;
  StreamSubscription? _serviceSubscription;

  VisitRouteTrackerNotifier() : super(const VisitRouteState()) {
    _initializeManagers();
    _initialize();
  }

  /// Initialize session management components
  void _initializeManagers() {
    _sessionManager = SharedPreferencesSessionManager();
    _serviceController = FlutterBackgroundServiceLifecycleController();
    _shutdownHandler = DefaultGracefulShutdownHandler(
      serviceController: _serviceController,
      sessionManager: _sessionManager,
    );
  }

  /// Initializes rehydration and background synchronization.
  void _initialize() {
    _loadStoredPoints();
    _setupBackgroundServiceListener();
  }

  /// Setup listener for background service location updates
  // void _setupBackgroundServiceListener() {
  //   // Cancel any existing subscription
  //   _serviceSubscription?.cancel();
  //
  //   // FEATURE FIX: Listen to the Background Service Isolate
  //   _serviceSubscription = FlutterBackgroundService().on('update').listen(
  //     (event) {
  //       if (event != null) {
  //         try {
  //           final newLoc = LocationData(
  //             latitude: event['latitude'] as double,
  //             longitude: event['longitude'] as double,
  //             timestamp: DateTime.parse(event['timestamp'] as String),
  //             accuracy: (event['accuracy'] as num?)?.toDouble() ?? 0.0,
  //             altitude: (event['altitude'] as num?)?.toDouble() ?? 0.0,
  //             speed: (event['speed'] as num?)?.toDouble() ?? 0.0,
  //           );
  //
  //           // Ensure we don't duplicate the last point if state already has it
  //           if (state.points.isEmpty || state.points.last.timestamp != newLoc.timestamp) {
  //             print('📍 [VisitRouteTracker] New location point received: Lat=${newLoc.latitude}, Lon=${newLoc.longitude}');
  //
  //             // Update state with new point
  //             final updatedPoints = [...state.points, newLoc];
  //             state = VisitRouteState(points: updatedPoints);
  //
  //             // Log distance calculation (Requirement 3.6)
  //             final totalDistance = LocationService.calculateTotalDistance(updatedPoints);
  //             print('📊 [VisitRouteTracker] Total points collected: ${state.points.length}');
  //             print('📏 [VisitRouteTracker] Distance recalculated: ${totalDistance.toStringAsFixed(2)} meters (${(totalDistance / 1000).toStringAsFixed(2)} km)');
  //           }
  //         } catch (e) {
  //           print('❌ [VisitRouteTracker] Error processing location update: $e');
  //         }
  //       }
  //     },
  //     onError: (error) {
  //       print('❌ [VisitRouteTracker] Stream error: $error');
  //     },
  //     onDone: () {
  //       print('⚠️  [VisitRouteTracker] Background service stream closed');
  //     },
  //   );
  // }
  void  _setupBackgroundServiceListener() {
    // Cancel any existing subscription
    _serviceSubscription?.cancel();

    // FEATURE FIX: Listen to the Background Service Isolate
    _serviceSubscription = FlutterBackgroundService().on('update').listen(
      (event) async { // Make callback async
        if (event != null) {
          try {
            final eventReceivedTime = DateTime.now();
            final newLoc = LocationData(
              latitude: event['latitude'] as double,
              longitude: event['longitude'] as double,
              timestamp: DateTime.parse(event['timestamp'] as String),
              accuracy: (event['accuracy'] as num?)?.toDouble() ?? 0.0,
              altitude: (event['altitude'] as num?)?.toDouble() ?? 0.0,
              speed: (event['speed'] as num?)?.toDouble() ?? 0.0,
              heading: (event['heading'] as num?)?.toDouble() ?? 0.0,
            );

            // Ensure we don't duplicate the last point if state already has it
            if (state.points.isEmpty || state.points.last.timestamp != newLoc.timestamp) {
              // CRITICAL FIX: Reject outlier points that are too far from the trend
              if (state.points.isNotEmpty) {
                final lastPoint = state.points.last;
                final distanceDiff = LocationService.calculateDistance(
                  lastPoint.latitude,
                  lastPoint.longitude,
                  newLoc.latitude,
                  newLoc.longitude,
                ) * 1000; // Convert km to meters

                // Skip if exact duplicate (< 1m)
                if (distanceDiff < 1.0) {
                  print('⏸️  [VisitRouteTracker] GPS noise detected (distance: ${distanceDiff.toStringAsFixed(1)}m) - skipping duplicate point');
                  return;
                }

                // CRITICAL: Advanced outlier detection
                // Reject unrealistic jumps while allowing high-speed movement
                final timeDiffSeconds = newLoc.timestamp.difference(lastPoint.timestamp).inSeconds;
                
                // Check 1: Unrealistic speed (> 200m in 1 second)
                if (timeDiffSeconds > 0 && distanceDiff > 200.0 && timeDiffSeconds < 2) {
                  print('⚠️  [VisitRouteTracker] GPS outlier rejected: ${distanceDiff.toStringAsFixed(1)}m in ${timeDiffSeconds}s (unrealistic speed)');
                  return;
                }
                
                /// Check 2 ()NEW ADDED : Heading consistency (reject if heading changes > 90° in < 1 second)
                // This catches GPS drift that suddenly changes direction
                if (timeDiffSeconds <= 1 && lastPoint.heading >= 0 && newLoc.heading >= 0) {
                  final headingDiff = (newLoc.heading - lastPoint.heading).abs();
                  final normalizedHeadingDiff = headingDiff > 180 ? 360 - headingDiff : headingDiff;
                  
                  if (normalizedHeadingDiff > 90 && distanceDiff < 50) {
                    print('⚠️  [VisitRouteTracker] GPS drift rejected: Heading changed ${normalizedHeadingDiff.toStringAsFixed(0)}° in ${timeDiffSeconds}s (GPS drift)');
                    return;
                  }
                }
              }

              print('📍 [VisitRouteTracker] New location point received: Lat=${newLoc.latitude.toStringAsFixed(6)}, Lon=${newLoc.longitude.toStringAsFixed(6)}, Heading=${newLoc.heading.toStringAsFixed(0)}°');

              // CRITICAL FIX: Update state immediately for real-time map updates
              final stateUpdateStartTime = DateTime.now();
              var updatedPoints = [...state.points, newLoc];
              
              // LIMIT: Keep only last 500 points in memory
              if (updatedPoints.length > VisitRouteState.maxPointsInMemory) {
                final removed = updatedPoints.length - VisitRouteState.maxPointsInMemory;
                updatedPoints = updatedPoints.sublist(removed);
                print('🗑️  [VisitRouteTracker] Pruned $removed old points (keeping last ${VisitRouteState.maxPointsInMemory})');
              }
              
              state = VisitRouteState(points: updatedPoints);
              final stateUpdateDuration = DateTime.now().difference(stateUpdateStartTime).inMilliseconds;
              
              print('📊 [VisitRouteTracker] Total points collected: ${updatedPoints.length}');
              print('📏 [VisitRouteTracker] Current distance: ${(state.totalKm).toStringAsFixed(2)} km');
              print('🔄 [VisitRouteTracker] STATE UPDATED (${stateUpdateDuration}ms) - Map should rebuild now');

              // Log GPS data every 10 points
              if (updatedPoints.length % 10 == 0) {
                DebugLogger.logGpsData('GPS_POINT_ADDED', {
                  'totalPoints': updatedPoints.length,
                  'totalDistance': state.totalKm,
                  'lastPoint': newLoc.toMap(),
                  'averageSpeed': updatedPoints.length > 1 ? state.totalKm / (updatedPoints.length * 0.016) : 0,
                });
              }

              // CRITICAL FIX: Batch write every 5 points to prevent data loss on crash
              if (updatedPoints.length % 5 == 0) {
                // Extract last 5 points for batch write
                final batch = updatedPoints.sublist(updatedPoints.length - 5);
                await LocalDatabaseService.saveLocationBatch(batch);
                print('💾 [VisitRouteTracker] Batch write triggered: 5 points persisted (total: ${updatedPoints.length})');
              }
            }
          } catch (e) {
            print('❌ [VisitRouteTracker] Error processing location update: $e');
          }
        }
      },
      onError: (error) {
        print('❌ [VisitRouteTracker] Stream error: $error');
      },
      onDone: () {
        print('⚠️  [VisitRouteTracker] Background service stream closed');
      },
    );
  }

  /// Update distance and points every 10 seconds
  Future<void> _updateDistanceAndPoints(List<LocationData> points) async {
    // Calculate distance using OSRM for accuracy
    final distance = await LocationService.calculateTotalDistanceWithOSRM(points);
    print('📊 [VisitRouteTracker] Total points collected: ${points.length}');
    print('📏 [VisitRouteTracker] Distance (OSRM): ${(distance / 1000).toStringAsFixed(2)} km');
  }


  /// FEATURE FIX: Rehydration logic to survive App Process Death (LMT)
  /// Recalculates distance from restored points (Requirement 3.1, 3.2, 3.3)
  Future<void> _loadStoredPoints() async {
    final points = await LocalDatabaseService.getAllLocations();
    if (points.isNotEmpty) {
      // final distance = LocationService.calculateTotalDistance(points);
      final distance = await LocationService.calculateTotalDistanceWithOSRM(points);
      print('📊 [VisitRouteTracker] Restored ${points.length} GPS points from storage');
      print('📏 [VisitRouteTracker] Recalculated distance from restored points: ${distance.toStringAsFixed(2)} meters');
      print('📏 [VisitRouteTracker] Distance from OSRM: ${(distance / 1000).toStringAsFixed(2)} km');

      state = VisitRouteState(points: points);
    }
  }

  /// FEATURE FIX: Start Native Foreground Service instead of Timer
  void startSession({String? visitId, VisitType? visitType}) async {
    print('🚀 [VisitRouteTracker] Starting visit session...');
    
    // Check if this is a NEW session or a RESUMED session
    final existingSession = await _sessionManager.getActiveSession();
    final isNewSession = visitId != null && visitType != null && existingSession == null;
    
    // Only clear trail if this is a NEW session (not a resumed one)
    if (isNewSession) {
      state = const VisitRouteState();
      
      // Reset Kalman filter for new visit
      LocationService.resetKalmanFilter();
      
      // Clear the previous trail on disk for a fresh session
      await LocalDatabaseService.clearVisitTrail();
      
      print('✓ [VisitRouteTracker] New session started - trail cleared');
    } else if (existingSession != null) {
      // RESUMED SESSION: Restore GPS points from storage
      print('🔄 [VisitRouteTracker] Resuming existing session: ${existingSession.visitId}');
      final restoredPoints = await LocalDatabaseService.getAllLocations();
      state = VisitRouteState(points: restoredPoints);
      print('✓ [VisitRouteTracker] Restored ${restoredPoints.length} GPS points from previous session');
    }
    
    // CRITICAL FIX: Request location permissions before starting background service
    await _requestLocationPermissions();
    
    // Save session state for persistence (Requirement 1.1)
    if (isNewSession && visitId != null && visitType != null) {
      try {
        await _sessionManager.saveActiveSession(visitId, visitType);
        print('✓ [VisitRouteTracker] Session state persisted');
      } catch (e) {
        print('❌ [VisitRouteTracker] Error persisting session state: $e');
      }
    }
    
    // Ensure background service listener is active
    _setupBackgroundServiceListener();
    
    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) {
      print('🔄 [VisitRouteTracker] Starting background service...');
      service.startService();
    } else {
      print('✅ [VisitRouteTracker] Background service already running');
    }
    print('✓ [VisitRouteTracker] Visit session started, listening for GPS updates...');
  }

  /// Request location permissions before starting GPS tracking
  Future<void> _requestLocationPermissions() async {
    try {
      print('🔐 [VisitRouteTracker] Checking location permissions...');
      
      final permission = await Geolocator.checkPermission();
      print('📍 [VisitRouteTracker] Current permission status: $permission');
      
      if (permission == LocationPermission.denied) {
        print('⚠️  [VisitRouteTracker] Location permission denied, requesting...');
        final result = await Geolocator.requestPermission();
        print('📍 [VisitRouteTracker] Permission request result: $result');
        
        if (result == LocationPermission.denied) {
          print('❌ [VisitRouteTracker] User denied location permission');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        print('❌ [VisitRouteTracker] Location permission denied forever - user must enable in settings');
        return;
      }
      
      print('✅ [VisitRouteTracker] Location permissions granted, ready for GPS tracking');
    } catch (e) {
      print('❌ [VisitRouteTracker] Error requesting permissions: $e');
    }
  }

  Future<void> stopSession({bool clearSession = true}) async {
    // CRITICAL FIX: Flush remaining points (< 5) before shutdown to prevent data loss
    final remaining = state.points.length % 5;
    if (remaining > 0 && state.points.isNotEmpty) {
      final batch = state.points.sublist(state.points.length - remaining);
      await LocalDatabaseService.saveLocationBatch(batch);
      print('💾 [VisitRouteTracker] Flushing $remaining remaining points before shutdown');
    }

    // Graceful shutdown with data verification (Requirement 5.1-5.8)
    try {
      // Only clear session if explicitly requested (user ended visit)
      // If app is just being closed, keep session for auto-resume
      if (clearSession) {
        await _shutdownHandler.shutdown();
        print('✓ [VisitRouteTracker] Session stopped gracefully');
      } else {
        // Just stop the service, don't clear session (for app backgrounding)
        await _serviceController.stopTracking();
        print('✓ [VisitRouteTracker] Service stopped (session preserved for auto-resume)');
      }
    } catch (e) {
      print('❌ [VisitRouteTracker] Error during shutdown: $e');
      // Fallback: force stop service
      FlutterBackgroundService().invoke('stopService');
    }
  }

  Future<void> clear() async {
    stopSession();
    await LocalDatabaseService.clearVisitTrail();
    state = const VisitRouteState();
  }

  /// FEATURE FIX: Restore session after auto-resume (synchronous)
  void restoreSession(String visitId, VisitType visitType) async {
    print('🔄 [VisitRouteTracker] Restoring session: visitId=$visitId, type=$visitType');
    
    // Load stored GPS points from Hive
    final restoredPoints = await LocalDatabaseService.getAllLocations();
    state = VisitRouteState(points: restoredPoints);
    
    print('✓ [VisitRouteTracker] Session restored with ${restoredPoints.length} GPS points');
    print('✓ [VisitRouteTracker] Total distance: ${state.totalKm.toStringAsFixed(2)} km');
    
    // Ensure background service listener is active
    _setupBackgroundServiceListener();
    
    // Start background service to continue tracking
    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) {
      print('🔄 [VisitRouteTracker] Starting background service for resumed session...');
      service.startService();
    } else {
      print('✅ [VisitRouteTracker] Background service already running');
    }
  }

  @override
  void dispose() {
    _serviceSubscription?.cancel();
    super.dispose();
  }
}

final visitRouteTrackerProvider =
    StateNotifierProvider<VisitRouteTrackerNotifier, VisitRouteState>(
  (ref) => VisitRouteTrackerNotifier(),
);
