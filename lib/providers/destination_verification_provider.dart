import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/location_data.dart';
import '../models/destination_verification.dart';
import '../services/location/location_service.dart';
import '../services/core/local_database_service.dart';
import '../services/core/notification_service.dart';
import 'visit_route_tracker_provider.dart';

/// State model for destination verification
class DestinationVerificationState {
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String? destinationName;
  final bool isReached;
  final DateTime? verificationTimestamp;
  final double? actualDistance; // meters
  final bool isMonitoring;
  final String? publicSegmentId;
  final String? visitId;
  
  // Starting location info
  final double? currentLocationLatitude;
  final double? currentLocationLongitude;
  final String? currentLocationName;
  final DateTime? segmentStartTime;

  const DestinationVerificationState({
    this.destinationLatitude,
    this.destinationLongitude,
    this.destinationName,
    this.isReached = false,
    this.verificationTimestamp,
    this.actualDistance,
    this.isMonitoring = false,
    this.publicSegmentId,
    this.visitId,
    this.currentLocationLatitude,
    this.currentLocationLongitude,
    this.currentLocationName,
    this.segmentStartTime,
  });

  /// Computed property for status text
  String get statusText => isReached ? 'REACHED' : 'IN PROGRESS';

  /// Computed property for status color
  Color get statusColor => isReached ? Colors.green : Colors.blue;

  /// Create a copy with updated fields
  DestinationVerificationState copyWith({
    double? destinationLatitude,
    double? destinationLongitude,
    String? destinationName,
    bool? isReached,
    DateTime? verificationTimestamp,
    double? actualDistance,
    bool? isMonitoring,
    String? publicSegmentId,
    String? visitId,
    double? currentLocationLatitude,
    double? currentLocationLongitude,
    String? currentLocationName,
    DateTime? segmentStartTime,
  }) {
    return DestinationVerificationState(
      destinationLatitude: destinationLatitude ?? this.destinationLatitude,
      destinationLongitude: destinationLongitude ?? this.destinationLongitude,
      destinationName: destinationName ?? this.destinationName,
      isReached: isReached ?? this.isReached,
      verificationTimestamp: verificationTimestamp ?? this.verificationTimestamp,
      actualDistance: actualDistance ?? this.actualDistance,
      isMonitoring: isMonitoring ?? this.isMonitoring,
      publicSegmentId: publicSegmentId ?? this.publicSegmentId,
      visitId: visitId ?? this.visitId,
      currentLocationLatitude: currentLocationLatitude ?? this.currentLocationLatitude,
      currentLocationLongitude: currentLocationLongitude ?? this.currentLocationLongitude,
      currentLocationName: currentLocationName ?? this.currentLocationName,
      segmentStartTime: segmentStartTime ?? this.segmentStartTime,
    );
  }
}

/// Notifier for destination verification state management
class DestinationVerificationNotifier extends StateNotifier<DestinationVerificationState> {
  final Ref ref;
  StreamSubscription? _locationSubscription;
  int _consecutiveGoodAccuracyPoints = 0;
  DateTime? _lastPoorAccuracyNotification;

  DestinationVerificationNotifier(this.ref) : super(const DestinationVerificationState());

  /// Start monitoring destination proximity
  Future<void> startMonitoring({
    required double destinationLat,
    required double destinationLng,
    required String destinationName,
    required double currentLat,
    required double currentLng,
    required String currentLocationName,
    required String visitId,
  }) async {
    print('═══════════════════════════════════════════════════════════════');
    print('🎯 DESTINATION MONITORING STARTED');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 Destination: $destinationName');
    print('📍 Destination Coordinates: $destinationLat, $destinationLng');
    print('📍 Current Location: $currentLocationName');
    print('📍 Current Coordinates: $currentLat, $currentLng');
    print('═══════════════════════════════════════════════════════════════');

    // Generate unique segment ID
    final segmentId = const Uuid().v4();
    final startTime = DateTime.now();

    // Calculate straight-line distance
    final straightLineDistance = LocationService.calculateDistance(
      currentLat,
      currentLng,
      destinationLat,
      destinationLng,
    ) * 1000; // Convert to meters

    print('📏 Straight-line distance to destination: ${straightLineDistance.toStringAsFixed(2)}m');

    // Check if already at destination (within 50m)
    if (straightLineDistance <= 50) {
      print('✓ [DestinationVerifier] Already at destination (${straightLineDistance.toStringAsFixed(2)}m)');
      await _markDestinationReached(
        LocationData(
          latitude: currentLat,
          longitude: currentLng,
          timestamp: DateTime.now(),
          accuracy: 5.0,
          altitude: 0.0,
          speed: 0.0,
        ),
        segmentId,
        visitId,
        startTime,
      );
      return;
    }

    // Update state
    state = DestinationVerificationState(
      destinationLatitude: destinationLat,
      destinationLongitude: destinationLng,
      destinationName: destinationName,
      isReached: false,
      isMonitoring: true,
      publicSegmentId: segmentId,
      visitId: visitId,
      currentLocationLatitude: currentLat,
      currentLocationLongitude: currentLng,
      currentLocationName: currentLocationName,
      segmentStartTime: startTime,
    );

    // Create initial verification record
    final verification = DestinationVerification(
      id: const Uuid().v4(),
      visitId: visitId,
      publicSegmentId: segmentId,
      destinationLatitude: destinationLat,
      destinationLongitude: destinationLng,
      destinationName: destinationName,
      currentLocationLatitude: currentLat,
      currentLocationLongitude: currentLng,
      currentLocationName: currentLocationName,
      segmentStartTime: startTime,
      straightLineDistance: straightLineDistance,
    );

    // Save to database
    await LocalDatabaseService.saveDestinationVerification(verification.toMap());

    // Subscribe to location updates from Visit Route Tracker
    _subscribeToLocationUpdates();

    print('✓ [DestinationVerifier] Monitoring started, segment ID: $segmentId');
  }

  /// Stop monitoring destination proximity
  void stopMonitoring() {
    print('🛑 [DestinationVerifier] Monitoring stopped');
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _consecutiveGoodAccuracyPoints = 0;
    
    // Keep state for display but mark as not monitoring
    state = state.copyWith(isMonitoring: false);
  }

  /// Subscribe to Visit Route Tracker location updates
  void _subscribeToLocationUpdates() {
    // Cancel any existing subscription
    _locationSubscription?.cancel();

    // Listen for changes to the route tracker state
    ref.listen<VisitRouteState>(
      visitRouteTrackerProvider,
      (previous, next) {
        if (next.points.isNotEmpty && state.isMonitoring && !state.isReached) {
          final latestLocation = next.points.last;
          _onLocationUpdate(latestLocation);
        }
      },
    );

    print('✓ [DestinationVerifier] Subscribed to location updates');
  }

  /// Handle GPS location update
  void _onLocationUpdate(LocationData location) {
    if (!state.isMonitoring || state.isReached) {
      return;
    }

    // Check GPS accuracy (reject if > 8m)
    if (location.accuracy > 8.0) {
      print('⚠️  [DestinationVerifier] GPS accuracy poor: ${location.accuracy.toStringAsFixed(1)}m > 8.0m threshold, point rejected');
      
      // Notify user if accuracy has been poor for 60 seconds
      final now = DateTime.now();
      if (_lastPoorAccuracyNotification == null ||
          now.difference(_lastPoorAccuracyNotification!).inSeconds >= 60) {
        _lastPoorAccuracyNotification = now;
        NotificationService().showWarning(
          'GPS accuracy poor - move to open area for better signal',
        );
      }
      
      _consecutiveGoodAccuracyPoints = 0;
      return;
    }

    // Reset poor accuracy notification timer
    _lastPoorAccuracyNotification = null;

    // Calculate distance to destination
    final distance = LocationService.calculateDistance(
      location.latitude,
      location.longitude,
      state.destinationLatitude!,
      state.destinationLongitude!,
    ) * 1000; // Convert to meters

    print('📍 [DestinationVerifier] GPS update: location=(${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}), accuracy=${location.accuracy.toStringAsFixed(1)}m, distance=${distance.toStringAsFixed(2)}m');

    // Check if destination is reached (within 500m)
    if (distance <= 500.0) {
      // For borderline accuracy (7-8m), require 2 consecutive points
      if (location.accuracy >= 7.0 && location.accuracy <= 8.0) {
        _consecutiveGoodAccuracyPoints++;
        if (_consecutiveGoodAccuracyPoints < 2) {
          print('⚠️  [DestinationVerifier] Borderline accuracy (${location.accuracy.toStringAsFixed(1)}m), waiting for confirmation point');
          return;
        }
      }

      print('🎯 [DestinationVerifier] DESTINATION REACHED: distance=${distance.toStringAsFixed(2)}m <= 500m threshold');
      _markDestinationReached(
        location,
        state.publicSegmentId!,
        state.visitId!,
        state.segmentStartTime!,
      );
    } else {
      _consecutiveGoodAccuracyPoints = 0;
    }
  }

  /// Mark destination as reached
  Future<void> _markDestinationReached(
    LocationData location,
    String segmentId,
    String visitId,
    DateTime startTime,
  ) async {
    final timestamp = DateTime.now();
    
    print('═══════════════════════════════════════════════════════════════');
    print('✅ DESTINATION REACHED');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 Location: ${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}');
    print('⏱️  Timestamp: $timestamp');
    print('📏 GPS Accuracy: ${location.accuracy.toStringAsFixed(1)}m');
    print('═══════════════════════════════════════════════════════════════');

    // Calculate actual distance traveled from GPS trail
    final routeTracker = ref.read(visitRouteTrackerProvider);
    final actualDistance = await _calculateActualDistance(routeTracker.points);

    print('📏 Actual distance traveled: ${actualDistance.toStringAsFixed(2)}m (${(actualDistance / 1000).toStringAsFixed(2)}km)');

    // Update state
    state = state.copyWith(
      isReached: true,
      verificationTimestamp: timestamp,
      actualDistance: actualDistance,
      isMonitoring: false, // Stop monitoring after reached
    );

    // Update database
    await LocalDatabaseService.updateVerificationReached(
      segmentId,
      timestamp,
      actualDistance,
    );

    // Show notification
    await NotificationService().showDestinationReached(state.destinationName!);

    // Stop monitoring
    stopMonitoring();

    print('✓ [DestinationVerifier] Verification data saved and notification sent');
  }

  /// Calculate actual distance traveled from GPS trail
  Future<double> _calculateActualDistance(List<LocationData> trail) async {
    if (trail.length < 2) {
      return 0.0;
    }

    // Use Location Service to calculate total distance
    final distanceKm = LocationService.calculateTotalDistance(trail);
    return distanceKm * 1000; // Convert to meters
  }

  /// Restore state from storage (for app restart)
  Future<void> restoreState(String publicSegmentId) async {
    try {
      final verificationMap = await LocalDatabaseService.getDestinationVerification(publicSegmentId);
      
      if (verificationMap != null) {
        final verification = DestinationVerification.fromMap(verificationMap);
        
        state = DestinationVerificationState(
          destinationLatitude: verification.destinationLatitude,
          destinationLongitude: verification.destinationLongitude,
          destinationName: verification.destinationName,
          isReached: verification.isReached,
          verificationTimestamp: verification.verificationTimestamp,
          actualDistance: verification.actualDistance,
          isMonitoring: !verification.isReached, // Resume monitoring if not reached
          publicSegmentId: verification.publicSegmentId,
          visitId: verification.visitId,
          currentLocationLatitude: verification.currentLocationLatitude,
          currentLocationLongitude: verification.currentLocationLongitude,
          currentLocationName: verification.currentLocationName,
          segmentStartTime: verification.segmentStartTime,
        );

        // Resume monitoring if not reached
        if (!verification.isReached) {
          _subscribeToLocationUpdates();
          print('✓ [DestinationVerifier] State restored and monitoring resumed');
        } else {
          print('✓ [DestinationVerifier] State restored (already reached)');
        }
      }
    } catch (e) {
      print('❌ [DestinationVerifier] Error restoring state: $e');
    }
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }
}

/// Provider for destination verification
final destinationVerificationProvider =
    StateNotifierProvider<DestinationVerificationNotifier, DestinationVerificationState>(
  (ref) => DestinationVerificationNotifier(ref),
);
