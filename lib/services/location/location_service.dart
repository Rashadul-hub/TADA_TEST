import 'dart:async';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../models/location_data.dart';
import '../routing/osrm_service.dart';
import 'nominatim_service.dart';

/// Manages OSRM service lifecycle and disposal
class OSRMServiceManager {
  static OSRMService? _osrmService;
  static bool _useOSRM = false;

  static void initializeOSRM(String osrmBaseUrl) {
    // Dispose previous instance if exists
    _osrmService?.dispose();
    
    _osrmService = OSRMService(baseUrl: osrmBaseUrl);
    _useOSRM = true;
    print('✅ [LocationService] OSRM initialized: $osrmBaseUrl');
  }

  static void disableOSRM() {
    _osrmService?.dispose();
    _osrmService = null;
    _useOSRM = false;
    print('⚠️  [LocationService] OSRM disabled and disposed');
  }

  static void dispose() {
    _osrmService?.dispose();
    _osrmService = null;
    _useOSRM = false;
  }

  static OSRMService? get osrmService => _osrmService;
  static bool get useOSRM => _useOSRM;
}

// class LocationService {
//   static const double GEOFENCE_RADIUS_METERS = 500; // 500m geofence
//
//   /// Updated
//   static const double MAX_ACCEPTABLE_ACCURACY = 8.0; // meters - ULTRA STRICT: reject GPS points with accuracy > 8m
//   static const double MIN_DISTANCE_THRESHOLD = 12.0; // meters - ignore movements < 12m (GPS noise)
//
//   // Kalman filter parameters - ENHANCED for better accuracy
//   static const double KALMAN_Q = 0.0000001; // Process noise (ULTRA LOW = maximum smoothing)
//   static const double KALMAN_R = 2.0; // Measurement noise (LOWER = trust measurements, filter drift)
//
//   // Kalman filter state
//   static double _kalmanLatitude = 0;
//   static double _kalmanLongitude = 0;
//   static double _kalmanLatitudeUncertainty = 1.0;
//   static double _kalmanLongitudeUncertainty = 1.0;
//   static bool _kalmanInitialized = false;
//
//   /// Initialize OSRM service for accurate routing
//   /// Call this in main.dart before using location tracking
//   ///
//   /// Example:
//   /// ```dart
//   /// LocationService.initializeOSRM('http://your-server:5000');
//   /// ```
//   static void initializeOSRM(String osrmBaseUrl) {
//     OSRMServiceManager.initializeOSRM(osrmBaseUrl);
//   }
//
//   /// Disable OSRM and fall back to Haversine
//   static void disableOSRM() {
//     OSRMServiceManager.disableOSRM();
//   }
//
//   /// Dispose OSRM service and cleanup resources
//   static void disposeOSRM() {
//     OSRMServiceManager.dispose();
//     print('✅ [LocationService] OSRM disposed');
//   }
//
//   /// Calculate total distance using OSRM (accurate road distance)
//   /// Falls back to Haversine if OSRM is not available or fails
//   ///
//   /// Returns distance in meters
//   static Future<double> calculateTotalDistanceWithOSRM(
//       List<LocationData> points,
//       ) async {
//     if (points.length < 2) return 0;
//
//     if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
//       // Fallback to Haversine
//       return calculateTotalDistance(points) * 1000; // Convert km to meters
//     }
//
//     try {
//       // Try OSRM first
//       final osrmDistance = await OSRMServiceManager.osrmService!.calculateTotalDistance(points);
//       if (osrmDistance > 0) {
//         return osrmDistance; // Already in meters
//       }
//     } catch (e) {
//       print('⚠️  [LocationService] OSRM failed: $e, falling back to Haversine');
//     }
//
//     // Fallback to Haversine
//     return calculateTotalDistance(points) * 1000; // Convert km to meters
//   }
//
//   /// Get route geometry from OSRM for map visualization
//   /// Returns list of LocationData points representing the actual road route
//   ///
//   /// Falls back to direct line between points if OSRM fails
//   static Future<List<LocationData>?> getRouteGeometry(
//       double startLat,
//       double startLon,
//       double endLat,
//       double endLon,
//       ) async {
//     if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
//       return null; // Use direct line
//     }
//
//     try {
//       final route = await OSRMServiceManager.osrmService!.getRoute(
//         startLat,
//         startLon,
//         endLat,
//         endLon,
//       );
//       return route?.geometry;
//     } catch (e) {
//       print('❌ [LocationService] Error getting route geometry: $e');
//       return null;
//     }
//   }
//
//   /// Get optimized route for multiple points
//   /// Useful for showing the actual path taken
//   static Future<List<LocationData>?> getOptimizedRouteGeometry(
//       List<LocationData> points,
//       ) async {
//     if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null || points.length < 2) {
//       return null;
//     }
//
//     try {
//       final route = await OSRMServiceManager.osrmService!.getOptimizedRoute(points);
//       return route?.geometry;
//     } catch (e) {
//       print('❌ [LocationService] Error getting optimized route: $e');
//       return null;
//     }
//   }
//
//   /// Check if OSRM is available and healthy
//   static Future<bool> isOSRMHealthy() async {
//     if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
//       return false;
//     }
//
//     return await OSRMServiceManager.osrmService!.healthCheck();
//   }
//
//   /// Get OSRM service instance (for advanced usage)
//   static OSRMService? getOSRMService() => OSRMServiceManager.osrmService;
//
//
//   /// Apply Kalman filter to smooth GPS readings
//   static LocationData _applyKalmanFilter(LocationData location) {
//     if (!_kalmanInitialized) {
//       // Initialize Kalman filter with first reading
//       _kalmanLatitude = location.latitude;
//       _kalmanLongitude = location.longitude;
//       _kalmanLatitudeUncertainty = location.accuracy;
//       _kalmanLongitudeUncertainty = location.accuracy;
//       _kalmanInitialized = true;
//
//       print('🔵 [Kalman] Filter initialized with Lat=${location.latitude}, Lon=${location.longitude}');
//       return location;
//     }
//
//     // Kalman filter update for latitude
//     final latPredictedUncertainty = _kalmanLatitudeUncertainty + KALMAN_Q;
//     final latKalmanGain = latPredictedUncertainty / (latPredictedUncertainty + location.accuracy);
//     final latSmoothed = _kalmanLatitude + latKalmanGain * (location.latitude - _kalmanLatitude);
//     final latNewUncertainty = (1 - latKalmanGain) * latPredictedUncertainty;
//
//     // Kalman filter update for longitude
//     final lonPredictedUncertainty = _kalmanLongitudeUncertainty + KALMAN_Q;
//     final lonKalmanGain = lonPredictedUncertainty / (lonPredictedUncertainty + location.accuracy);
//     final lonSmoothed = _kalmanLongitude + lonKalmanGain * (location.longitude - _kalmanLongitude);
//     final lonNewUncertainty = (1 - lonKalmanGain) * lonPredictedUncertainty;
//
//     // Update state
//     _kalmanLatitude = latSmoothed;
//     _kalmanLongitude = lonSmoothed;
//     _kalmanLatitudeUncertainty = latNewUncertainty;
//     _kalmanLongitudeUncertainty = lonNewUncertainty;
//
//     print('🔵 [Kalman] Smoothed: Lat=${latSmoothed.toStringAsFixed(6)}, Lon=${lonSmoothed.toStringAsFixed(6)}, Uncertainty=${((latNewUncertainty + lonNewUncertainty) / 2).toStringAsFixed(1)}m');
//
//     return LocationData(
//       latitude: latSmoothed,
//       longitude: lonSmoothed,
//       timestamp: location.timestamp,
//       accuracy: (latNewUncertainty + lonNewUncertainty) / 2,
//       altitude: location.altitude,
//       speed: location.speed,
//       heading: location.heading, // PRESERVE heading for turn accuracy
//     );
//   }
//
//   /// Reset Kalman filter (call when starting new visit)
//   static void resetKalmanFilter() {
//     _kalmanInitialized = false;
//     _kalmanLatitude = 0;
//     _kalmanLongitude = 0;
//     _kalmanLatitudeUncertainty = 1.0;
//     _kalmanLongitudeUncertainty = 1.0;
//     print('🔵 [Kalman] Filter reset');
//   }
//
//   /// Get current location with accuracy filtering and Kalman smoothing
//   static Future<LocationData?> getCurrentLocation() async {
//     try {
//       final permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         final result = await Geolocator.requestPermission();
//         if (result == LocationPermission.denied) {
//           return null;
//         }
//       }
//
//       if (permission == LocationPermission.deniedForever) {
//         return null;
//       }
//
//       final position = await Geolocator.getCurrentPosition(
//         // desiredAccuracy: LocationAccuracy.best,
//         desiredAccuracy: LocationAccuracy.bestForNavigation,
//         timeLimit: const Duration(seconds: 10),
//       );
//
//       // STRICTER accuracy filtering - reject GPS points with accuracy > 30m
//       if (position.accuracy > MAX_ACCEPTABLE_ACCURACY) {
//         print('⚠️  [LocationService] Location accuracy too poor: ${position.accuracy.toStringAsFixed(1)}m (max acceptable: ${MAX_ACCEPTABLE_ACCURACY}m) - REJECTED');
//         return null; // Reject this point
//       }
//
//       var location = LocationData(
//         latitude: position.latitude,
//         longitude: position.longitude,
//         timestamp: DateTime.now(),
//         accuracy: position.accuracy,
//         altitude: position.altitude,
//         speed: position.speed,
//         heading: position.heading,
//       );
//
//       // Apply Kalman filter to smooth the reading
//       location = _applyKalmanFilter(location);
//
//       print('✅ [LocationService] Location accepted: Lat=${location.latitude.toStringAsFixed(6)}, Lon=${location.longitude.toStringAsFixed(6)}, Accuracy=${location.accuracy.toStringAsFixed(1)}m');
//       return location;
//     } catch (e) {
//       print('❌ [LocationService] Error getting location: $e');
//       return null;
//     }
//   }
//
//   /// Get address from coordinates (reverse geocoding)
//   static Future<String?> getAddressFromCoordinates(
//     double latitude,
//     double longitude,
//   ) async {
//     try {
//       final placemarks = await placemarkFromCoordinates(latitude, longitude)
//           .timeout(const Duration(seconds: 5));
//       if (placemarks.isNotEmpty) {
//         final place = placemarks.first;
//         return '${place.street}, ${place.locality}, ${place.administrativeArea}';
//       }
//       return null;
//     } on TimeoutException {
//       print('Geocoding timeout - network may be unavailable');
//       return null;
//     } catch (e) {
//       print('Error getting address: $e');
//       return null;
//     }
//   }
//
//   /// Get coordinates from location name (forward geocoding using OpenStreetMap)
//   ///
//   /// Parameters:
//   /// - locationName: Name of the location (e.g., "Airport Terminal, Dhaka")
//   /// - countryCode: Optional country code to limit search (e.g., "bd" for Bangladesh)
//   ///
//   /// Returns: Map with 'latitude', 'longitude', and 'displayName' or null if not found
//   static Future<Map<String, dynamic>?> getCoordinatesFromLocationName(
//     String locationName, {
//     String? countryCode,
//   }) async {
//     try {
//       final result = await NominatimService.getBestMatch(
//         query: locationName,
//         countryCode: countryCode,
//       );
//
//       if (result != null) {
//         return {
//           'latitude': result.latitude,
//           'longitude': result.longitude,
//           'displayName': result.displayName,
//           'shortAddress': result.address.shortAddress,
//         };
//       }
//       return null;
//     } catch (e) {
//       print('❌ [LocationService] Error getting coordinates: $e');
//       return null;
//     }
//   }
//
//   /// Search for multiple location matches
//   ///
//   /// Returns: List of location results with coordinates
//   static Future<List<Map<String, dynamic>>> searchLocations(
//     String query, {
//     String? countryCode,
//     int limit = 5,
//   }) async {
//     try {
//       final results = await NominatimService.searchLocation(
//         query: query,
//         countryCode: countryCode,
//         limit: limit,
//       );
//
//       return results.map((result) {
//         return {
//           'latitude': result.latitude,
//           'longitude': result.longitude,
//           'displayName': result.displayName,
//           'shortAddress': result.address.shortAddress,
//           'type': result.type,
//         };
//       }).toList();
//     } catch (e) {
//       print('❌ [LocationService] Error searching locations: $e');
//       return [];
//     }
//   }
//
//   /// Calculate distance between two points using Haversine formula
//   static double calculateDistance(
//     double lat1,
//     double lon1,
//     double lat2,
//     double lon2,
//   ) {
//     const R = 6371; // Earth's radius in kilometers
//     final dLat = _toRad(lat2 - lat1);
//     final dLon = _toRad(lon2 - lon1);
//     final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
//         math.cos(_toRad(lat1)) *
//             math.cos(_toRad(lat2)) *
//             math.sin(dLon / 2) *
//             math.sin(dLon / 2);
//     final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
//     return R * c;
//   }
//
//   /// Calculate total distance from location points, filtering out GPS noise
//   static double calculateTotalDistance(List<LocationData> points) {
//     if (points.length < 2) return 0;
//     double totalDistance = 0;
//
//     for (int i = 0; i < points.length - 1; i++) {
//       final distance = calculateDistance(
//         points[i].latitude,
//         points[i].longitude,
//         points[i + 1].latitude,
//         points[i + 1].longitude,
//       );
//
//       // Only count movements > MIN_DISTANCE_THRESHOLD (5m) to filter GPS noise
//       if (distance > MIN_DISTANCE_THRESHOLD / 1000) { // Convert meters to km
//         totalDistance += distance;
//       }
//     }
//
//     return totalDistance;
//   }
//
//   /// Calculate average speed from location points (in km/h)
//   static double calculateAverageSpeed(List<LocationData> points) {
//     if (points.length < 2) return 0;
//     final distance = calculateTotalDistance(points);
//     final duration = points.last.timestamp.difference(points.first.timestamp);
//     final durationInHours = duration.inSeconds / 3600;
//     if (durationInHours == 0) return 0;
//     return distance / durationInHours;
//   }
//
//   /// Validate if location is within geofence
//   static bool isWithinGeofence(
//     LocationData location,
//     double centerLat,
//     double centerLon,
//   ) {
//     final distance = calculateDistance(
//       location.latitude,
//       location.longitude,
//       centerLat,
//       centerLon,
//     );
//     return distance * 1000 <= GEOFENCE_RADIUS_METERS; // Convert km to meters
//   }
//
//   /// Detect speed anomalies (too fast/slow)
//   static bool hasSpeedAnomaly(List<LocationData> points) {
//     const maxReasonableSpeed = 150; // km/h
//     const minReasonableSpeed = 0.5; // km/h
//
//     for (int i = 0; i < points.length - 1; i++) {
//       final distance = calculateDistance(
//         points[i].latitude,
//         points[i].longitude,
//         points[i + 1].latitude,
//         points[i + 1].longitude,
//       );
//       final duration = points[i + 1].timestamp.difference(points[i].timestamp);
//       final durationInHours = duration.inSeconds / 3600;
//
//       if (durationInHours > 0) {
//         final speed = distance / durationInHours;
//         if (speed > maxReasonableSpeed || speed < minReasonableSpeed) {
//           return true;
//         }
//       }
//     }
//     return false;
//   }
//
//   /// Validate route continuity (no teleportation)
//   static bool validateRouteContinuity(List<LocationData> points) {
//     const maxReasonableDistance = 50; // km between consecutive points
//
//     for (int i = 0; i < points.length - 1; i++) {
//       final distance = calculateDistance(
//         points[i].latitude,
//         points[i].longitude,
//         points[i + 1].latitude,
//         points[i + 1].longitude,
//       );
//       if (distance > maxReasonableDistance) {
//         return false;
//       }
//     }
//     return true;
//   }
//
//   static double _toRad(double degree) {
//     return degree * (3.141592653589793 / 180);
//   }
//
//
//
//
//
//
// }
class LocationService {
  static const double GEOFENCE_RADIUS_METERS = 500; // 500m geofence

  /// Updated
  // static const double MAX_ACCEPTABLE_ACCURACY = 8.0; // meters - ULTRA STRICT: reject GPS points with accuracy > 8m
  static const double MIN_DISTANCE_THRESHOLD = 12.0; // meters - ignore movements < 12m (GPS noise)

  static const double ACCURACY_EXCELLENT = 10.0;  // Use directly
  static const double ACCURACY_ACCEPTABLE = 30.0; // Use with warning
  static const double ACCURACY_REJECT = 50.0;
  static bool _isGettingLocation = false;

  // Kalman filter parameters - ENHANCED for better accuracy
  static const double KALMAN_Q = 0.0000001; // Process noise (ULTRA LOW = maximum smoothing)
  static const double KALMAN_R = 2.0; // Measurement noise (LOWER = trust measurements, filter drift)

  // Kalman filter state
  static double _kalmanLatitude = 0;
  static double _kalmanLongitude = 0;
  static double _kalmanLatitudeUncertainty = 1.0;
  static double _kalmanLongitudeUncertainty = 1.0;
  static bool _kalmanInitialized = false;

  /// Initialize OSRM service for accurate routing
  /// Call this in main.dart before using location tracking
  ///
  /// Example:
  /// ```dart
  /// LocationService.initializeOSRM('http://your-server:5000');
  /// ```
  static void initializeOSRM(String osrmBaseUrl) {
    OSRMServiceManager.initializeOSRM(osrmBaseUrl);
  }

  /// Disable OSRM and fall back to Haversine
  static void disableOSRM() {
    OSRMServiceManager.disableOSRM();
  }

  /// Dispose OSRM service and cleanup resources
  static void disposeOSRM() {
    OSRMServiceManager.dispose();
    print('✅ [LocationService] OSRM disposed');
  }

  /// Calculate total distance using OSRM (accurate road distance)
  /// Falls back to Haversine if OSRM is not available or fails
  ///
  /// Returns distance in meters
  static Future<double> calculateTotalDistanceWithOSRM(
      List<LocationData> points,
      ) async {
    if (points.length < 2) return 0;

    if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
      // Fallback to Haversine
      return calculateTotalDistance(points) * 1000; // Convert km to meters
    }

    try {
      // Try OSRM first
      final osrmDistance = await OSRMServiceManager.osrmService!.calculateTotalDistance(points);
      if (osrmDistance > 0) {
        return osrmDistance; // Already in meters
      }
    } catch (e) {
      print('⚠️  [LocationService] OSRM failed: $e, falling back to Haversine');
    }

    // Fallback to Haversine
    return calculateTotalDistance(points) * 1000; // Convert km to meters
  }

  /// Get route geometry from OSRM for map visualization
  /// Returns list of LocationData points representing the actual road route
  ///
  /// Falls back to direct line between points if OSRM fails
  static Future<List<LocationData>?> getRouteGeometry(
      double startLat,
      double startLon,
      double endLat,
      double endLon,
      ) async {
    if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
      return null; // Use direct line
    }

    try {
      final route = await OSRMServiceManager.osrmService!.getRoute(
        startLat,
        startLon,
        endLat,
        endLon,
      );
      return route?.geometry;
    } catch (e) {
      print('❌ [LocationService] Error getting route geometry: $e');
      return null;
    }
  }

  /// Get optimized route for multiple points
  /// Useful for showing the actual path taken
  static Future<List<LocationData>?> getOptimizedRouteGeometry(
      List<LocationData> points,
      ) async {
    if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null || points.length < 2) {
      return null;
    }

    try {
      final route = await OSRMServiceManager.osrmService!.getOptimizedRoute(points);
      return route?.geometry;
    } catch (e) {
      print('❌ [LocationService] Error getting optimized route: $e');
      return null;
    }
  }

  /// Check if OSRM is available and healthy
  static Future<bool> isOSRMHealthy() async {
    if (!OSRMServiceManager.useOSRM || OSRMServiceManager.osrmService == null) {
      return false;
    }

    return await OSRMServiceManager.osrmService!.healthCheck();
  }

  /// Get OSRM service instance (for advanced usage)
  static OSRMService? getOSRMService() => OSRMServiceManager.osrmService;


  /// Apply Kalman filter to smooth GPS readings
  static LocationData _applyKalmanFilter(LocationData location) {
    if (!_kalmanInitialized) {
      // Initialize Kalman filter with first reading
      _kalmanLatitude = location.latitude;
      _kalmanLongitude = location.longitude;
      _kalmanLatitudeUncertainty = location.accuracy;
      _kalmanLongitudeUncertainty = location.accuracy;
      _kalmanInitialized = true;

      print('🔵 [Kalman] Filter initialized with Lat=${location.latitude}, Lon=${location.longitude}');
      return location;
    }

    // Kalman filter update for latitude
    final latPredictedUncertainty = _kalmanLatitudeUncertainty + KALMAN_Q;
    final latKalmanGain = latPredictedUncertainty / (latPredictedUncertainty + location.accuracy);
    final latSmoothed = _kalmanLatitude + latKalmanGain * (location.latitude - _kalmanLatitude);
    final latNewUncertainty = (1 - latKalmanGain) * latPredictedUncertainty;

    // Kalman filter update for longitude
    final lonPredictedUncertainty = _kalmanLongitudeUncertainty + KALMAN_Q;
    final lonKalmanGain = lonPredictedUncertainty / (lonPredictedUncertainty + location.accuracy);
    final lonSmoothed = _kalmanLongitude + lonKalmanGain * (location.longitude - _kalmanLongitude);
    final lonNewUncertainty = (1 - lonKalmanGain) * lonPredictedUncertainty;

    // Update state
    _kalmanLatitude = latSmoothed;
    _kalmanLongitude = lonSmoothed;
    _kalmanLatitudeUncertainty = latNewUncertainty;
    _kalmanLongitudeUncertainty = lonNewUncertainty;

    print('🔵 [Kalman] Smoothed: Lat=${latSmoothed.toStringAsFixed(6)}, Lon=${lonSmoothed.toStringAsFixed(6)}, Uncertainty=${((latNewUncertainty + lonNewUncertainty) / 2).toStringAsFixed(1)}m');

    return LocationData(
      latitude: latSmoothed,
      longitude: lonSmoothed,
      timestamp: location.timestamp,
      accuracy: (latNewUncertainty + lonNewUncertainty) / 2,
      altitude: location.altitude,
      speed: location.speed,
      heading: location.heading, // PRESERVE heading for turn accuracy
    );
  }

  /// Reset Kalman filter (call when starting new visit)
  static void resetKalmanFilter() {
    _kalmanInitialized = false;
    _kalmanLatitude = 0;
    _kalmanLongitude = 0;
    _kalmanLatitudeUncertainty = 1.0;
    _kalmanLongitudeUncertainty = 1.0;
    print('🔵 [Kalman] Filter reset');
  }

  /// Get current location with accuracy filtering and Kalman smoothing
  static Future<LocationData?> getCurrentLocation() async {
    if (_isGettingLocation) {
      print('[LocationService] GPS call already in progress — skipping');
      return null;
    }
    _isGettingLocation = true;

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final result = await Geolocator.requestPermission();
        if (result == LocationPermission.denied || result == LocationPermission.deniedForever) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) return null;


      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      // STRICTER accuracy filtering - reject GPS points with accuracy > 30m
      if (position.accuracy > ACCURACY_REJECT) {
        print('🔴[LocationService] Accuracy ${position.accuracy.toStringAsFixed(1)}m — REJECTED (>${ACCURACY_REJECT}m)');
        return null; // Reject this point
      }

      final qualityTag = position.accuracy <= ACCURACY_EXCELLENT ? 'EXCELLENT'
          : position.accuracy <= ACCURACY_ACCEPTABLE
          ? 'ACCEPTABLE'
          : 'POOR';
      print('$qualityTag [LocationService] Accuracy: ${position.accuracy.toStringAsFixed(1)}m');

      var location = LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        heading: position.heading,
      );

      // Apply Kalman filter to smooth the reading
      location = _applyKalmanFilter(location);
      return location;

    } catch (e) {
      print('❌ [LocationService] Error getting location: $e');
      return null;
    }finally{
      _isGettingLocation = false;
    }
  }

  /// Get address from coordinates (reverse geocoding)
  static Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 5));
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return '${place.street}, ${place.locality}, ${place.administrativeArea}';
      }
      return null;
    } on TimeoutException {
      print('Geocoding timeout - network may be unavailable');
      return null;
    } catch (e) {
      print('Error getting address: $e');
      return null;
    }
  }

  /// Get coordinates from location name (forward geocoding using OpenStreetMap)
  ///
  /// Parameters:
  /// - locationName: Name of the location (e.g., "Airport Terminal, Dhaka")
  /// - countryCode: Optional country code to limit search (e.g., "bd" for Bangladesh)
  ///
  /// Returns: Map with 'latitude', 'longitude', and 'displayName' or null if not found
  static Future<Map<String, dynamic>?> getCoordinatesFromLocationName(
    String locationName, {
    String? countryCode,
  }) async {
    try {
      final result = await NominatimService.getBestMatch(
        query: locationName,
        countryCode: countryCode,
      );

      if (result != null) {
        return {
          'latitude': result.latitude,
          'longitude': result.longitude,
          'displayName': result.displayName,
          'shortAddress': result.address.shortAddress,
        };
      }
      return null;
    } catch (e) {
      print('❌ [LocationService] Error getting coordinates: $e');
      return null;
    }
  }

  /// Search for multiple location matches
  ///
  /// Returns: List of location results with coordinates
  static Future<List<Map<String, dynamic>>> searchLocations(
    String query, {
    String? countryCode,
    int limit = 5,
  }) async {
    try {
      final results = await NominatimService.searchLocation(
        query: query,
        countryCode: countryCode,
        limit: limit,
      );

      return results.map((result) {
        return {
          'latitude': result.latitude,
          'longitude': result.longitude,
          'displayName': result.displayName,
          'shortAddress': result.address.shortAddress,
          'type': result.type,
        };
      }).toList();
    } catch (e) {
      print('❌ [LocationService] Error searching locations: $e');
      return [];
    }
  }

  /// Calculate distance between two points using Haversine formula
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const R = 6371; // Earth's radius in kilometers
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  /// Calculate total distance from location points, filtering out GPS noise
  static double calculateTotalDistance(List<LocationData> points) {
    if (points.length < 2) return 0;
    double totalDistance = 0;

    for (int i = 0; i < points.length - 1; i++) {
      final distance = calculateDistance(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );

      // Only count movements > MIN_DISTANCE_THRESHOLD (5m) to filter GPS noise
      if (distance > MIN_DISTANCE_THRESHOLD / 1000) { // Convert meters to km
        totalDistance += distance;
      }
    }

    return totalDistance;
  }

  /// Calculate average speed from location points (in km/h)
  static double calculateAverageSpeed(List<LocationData> points) {
    if (points.length < 2) return 0;
    final distance = calculateTotalDistance(points);
    final duration = points.last.timestamp.difference(points.first.timestamp);
    final durationInHours = duration.inSeconds / 3600;
    if (durationInHours == 0) return 0;
    return distance / durationInHours;
  }

  /// Validate if location is within geofence
  static bool isWithinGeofence(
    LocationData location,
    double centerLat,
    double centerLon,
  ) {
    final distance = calculateDistance(
      location.latitude,
      location.longitude,
      centerLat,
      centerLon,
    );
    return distance * 1000 <= GEOFENCE_RADIUS_METERS; // Convert km to meters
  }

  /// Detect speed anomalies (too fast/slow)
  static bool hasSpeedAnomaly(List<LocationData> points) {
    const maxReasonableSpeed = 150; // km/h
    const minReasonableSpeed = 0.5; // km/h

    for (int i = 0; i < points.length - 1; i++) {
      final distance = calculateDistance(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
      final duration = points[i + 1].timestamp.difference(points[i].timestamp);
      final durationInHours = duration.inSeconds / 3600;

      if (durationInHours > 0) {
        final speed = distance / durationInHours;
        if (speed > maxReasonableSpeed || speed < minReasonableSpeed) {
          return true;
        }
      }
    }
    return false;
  }

  /// Validate route continuity (no teleportation)
  static bool validateRouteContinuity(List<LocationData> points) {
    const maxReasonableDistance = 50; // km between consecutive points

    for (int i = 0; i < points.length - 1; i++) {
      final distance = calculateDistance(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
      if (distance > maxReasonableDistance) {
        return false;
      }
    }
    return true;
  }

  static double _toRad(double degree) {
    return degree * (3.141592653589793 / 180);
  }






}
