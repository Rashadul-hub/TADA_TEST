import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/location_data.dart';
import '../services/location/location_service.dart';
import 'visit_route_tracker_provider.dart';

class LocationTrackingState {
  final List<LocationData> locationPoints;
  final bool isTracking;
  final double totalDistance;
  final double averageSpeed;
  final String? currentAddress;
  final String? error;

  LocationTrackingState({
    this.locationPoints = const [],
    this.isTracking = false,
    this.totalDistance = 0,
    this.averageSpeed = 0,
    this.currentAddress,
    this.error,
  });

  LocationTrackingState copyWith({
    List<LocationData>? locationPoints,
    bool? isTracking,
    double? totalDistance,
    double? averageSpeed,
    String? currentAddress,
    String? error,
  }) {
    return LocationTrackingState(
      locationPoints: locationPoints ?? this.locationPoints,
      isTracking: isTracking ?? this.isTracking,
      totalDistance: totalDistance ?? this.totalDistance,
      averageSpeed: averageSpeed ?? this.averageSpeed,
      currentAddress: currentAddress ?? this.currentAddress,
      error: error ?? this.error,
    );
  }
}

class LocationTrackingNotifier extends StateNotifier<LocationTrackingState> {
  LocationTrackingNotifier() : super(LocationTrackingState());

  /// Start tracking location
  void startTracking() {
    state = state.copyWith(isTracking: true, error: null);
  }

  /// Stop tracking location
  void stopTracking() {
    state = state.copyWith(isTracking: false);
  }

  /// Update current address
  void setCurrentAddress(String address) {
    state = state.copyWith(currentAddress: address);
  }

  /// Set error
  void setError(String error) {
    state = state.copyWith(error: error);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Reset tracking
  void resetTracking() {
    state = LocationTrackingState();
  }

  /// Get location points
  List<LocationData> getLocationPoints() => state.locationPoints;

  /// Get total distance
  double getTotalDistance() => state.totalDistance;

  /// Get average speed
  double getAverageSpeed() => state.averageSpeed;
}

// StateNotifierProvider for managing UI state (isTracking, currentAddress, error)
final _locationTrackingNotifierProvider = StateNotifierProvider<LocationTrackingNotifier, LocationTrackingState>(
  (ref) => LocationTrackingNotifier(),
);

// Derived provider that watches route tracker and syncs location data (Requirement 4.1, 4.2, 4.3, 4.4)
// This provider combines the route tracker data with the UI state from the notifier
final locationTrackingProvider = Provider<LocationTrackingState>(
  (ref) {
    // Watch the route tracker to trigger updates whenever GPS points change
    final routeTracker = ref.watch(visitRouteTrackerProvider);
    
    // Get the current UI state (isTracking, currentAddress, error)
    final uiState = ref.watch(_locationTrackingNotifierProvider);
    
    // Calculate derived values from route tracker (Requirement 4.2, 4.3)
    final totalDistance = LocationService.calculateTotalDistance(routeTracker.points);
    final averageSpeed = LocationService.calculateAverageSpeed(routeTracker.points);
    
    // Return synchronized state with route tracker data + UI state (Requirement 4.4)
    return LocationTrackingState(
      locationPoints: routeTracker.points,
      isTracking: uiState.isTracking,
      totalDistance: totalDistance,
      averageSpeed: averageSpeed,
      currentAddress: uiState.currentAddress,
      error: uiState.error,
    );
  },
);

// Expose the notifier for UI state management
final locationTrackingNotifierProvider = _locationTrackingNotifierProvider;
