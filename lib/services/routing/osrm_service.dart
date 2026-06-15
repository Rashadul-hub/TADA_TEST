import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/location_data.dart';

/// Represents a route calculated by OSRM
class OSRMRoute {
  final double distance; // meters
  final double duration; // seconds
  final List<LocationData> geometry; // decoded polyline points
  final String? maneuver;

  OSRMRoute({
    required this.distance,
    required this.duration,
    required this.geometry,
    this.maneuver,
  });

  /// Get distance in kilometers
  double get distanceKm => distance / 1000;

  /// Get duration in minutes
  double get durationMinutes => duration / 60;
}

/// OSRM (Open Source Routing Machine) Service
/// Provides accurate road-based routing and distance calculation
class OSRMService {
  final String baseUrl; // e.g., "http://your-server:5000"
  final http.Client _httpClient;
  static const int requestTimeoutSeconds = 10;

  OSRMService({required this.baseUrl}) : _httpClient = http.Client() {
    print('🗺️  [OSRMService] Initialized with base URL: $baseUrl');
  }

  /// Dispose OSRM service and cleanup resources
  void dispose() {
    _httpClient.close();
    print('🗺️  [OSRMService] Disposed and closed HTTP client');
  }

  /// Calculate route between two points
  /// Returns route with distance, duration, and geometry
  /// 
  /// Parameters:
  /// - startLat, startLon: Starting point coordinates
  /// - endLat, endLon: Ending point coordinates
  /// 
  /// Returns: OSRMRoute with distance (meters), duration (seconds), and geometry
  Future<OSRMRoute?> getRoute(
    double startLat,
    double startLon,
    double endLat,
    double endLon,
  ) async {
    try {
      // OSRM expects coordinates as lon,lat (not lat,lon)
      final url = '$baseUrl/route/v1/driving/'
          '$startLon,$startLat;$endLon,$endLat'
          '?overview=full&geometries=polyline';

      print('🗺️  [OSRM] Requesting route from ($startLat,$startLon) to ($endLat,$endLon)');

      final response = await _httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: requestTimeoutSeconds),
        onTimeout: () {
          print('❌ [OSRM] Request timeout after ${requestTimeoutSeconds}s');
          throw Exception('OSRM request timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['code'] != 'Ok') {
          print('❌ [OSRM] Error code: ${data['code']} - ${data['message'] ?? 'Unknown error'}');
          return null;
        }

        if (data['routes'] == null || (data['routes'] as List).isEmpty) {
          print('❌ [OSRM] No routes found');
          return null;
        }

        final route = data['routes'][0];
        final distance = (route['distance'] as num).toDouble(); // meters
        final duration = (route['duration'] as num).toDouble(); // seconds

        // Decode polyline geometry
        final geometry = _decodePolyline(route['geometry']);

        print('✅ [OSRM] Route calculated: ${(distance / 1000).toStringAsFixed(2)} km, ${(duration / 60).toStringAsFixed(1)} min, ${geometry.length} points');

        return OSRMRoute(
          distance: distance,
          duration: duration,
          geometry: geometry,
        );
      } else {
        print('❌ [OSRM] HTTP ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ [OSRM] Error getting route: $e');
      return null;
    }
  }

  /// Calculate total distance for a route with multiple points
  /// Uses OSRM for accurate road-based distance
  /// 
  /// This calculates distance between consecutive points and sums them up
  /// More accurate than Haversine formula as it follows actual roads
  Future<double> calculateTotalDistance(List<LocationData> points) async {
    if (points.length < 2) return 0;

    double totalDistance = 0;
    int successCount = 0;

    print('📊 [OSRM] Calculating distance for ${points.length} points...');

    // Calculate distance between consecutive points
    for (int i = 0; i < points.length - 1; i++) {
      final route = await getRoute(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );

      if (route != null) {
        totalDistance += route.distance;
        successCount++;
        print('📏 [OSRM] Segment ${i + 1}/${points.length - 1}: ${route.distance.toStringAsFixed(1)}m');
      } else {
        print('⚠️  [OSRM] Segment ${i + 1} failed, skipping');
      }
    }

    print('📊 [OSRM] Total distance: ${(totalDistance / 1000).toStringAsFixed(2)} km ($successCount/${points.length - 1} segments)');
    return totalDistance;
  }

  /// Get optimized route visiting multiple points
  /// Useful for route optimization and visualization
  /// 
  /// Parameters:
  /// - points: List of LocationData points to visit
  /// 
  /// Returns: OSRMRoute with optimized path
  Future<OSRMRoute?> getOptimizedRoute(List<LocationData> points) async {
    if (points.length < 2) {
      print('⚠️  [OSRM] Need at least 2 points for route optimization');
      return null;
    }

    try {
      // Build coordinates string: lon1,lat1;lon2,lat2;...
      final coords = points
          .map((p) => '${p.longitude},${p.latitude}')
          .join(';');

      final url = '$baseUrl/route/v1/driving/$coords'
          '?overview=full&geometries=polyline';

      print('🗺️  [OSRM] Requesting optimized route for ${points.length} points');

      final response = await _httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: requestTimeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['code'] != 'Ok') {
          print('❌ [OSRM] Error: ${data['code']}');
          return null;
        }

        final route = data['routes'][0];
        final distance = (route['distance'] as num).toDouble();
        final duration = (route['duration'] as num).toDouble();
        final geometry = _decodePolyline(route['geometry']);

        print('✅ [OSRM] Optimized route: ${(distance / 1000).toStringAsFixed(2)} km, ${geometry.length} points');

        return OSRMRoute(
          distance: distance,
          duration: duration,
          geometry: geometry,
        );
      }

      return null;
    } catch (e) {
      print('❌ [OSRM] Error getting optimized route: $e');
      return null;
    }
  }

  /// Get matrix of distances between multiple points
  /// Useful for calculating distances between all pairs of points
  /// 
  /// Parameters:
  /// - points: List of LocationData points
  /// 
  /// Returns: 2D matrix of distances in meters
  Future<List<List<double>>?> getDistanceMatrix(List<LocationData> points) async {
    if (points.length < 2) return null;

    try {
      // Build coordinates string
      final coords = points
          .map((p) => '${p.longitude},${p.latitude}')
          .join(';');

      final url = '$baseUrl/table/v1/driving/$coords';

      print('📊 [OSRM] Requesting distance matrix for ${points.length} points');

      final response = await _httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: requestTimeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['code'] != 'Ok') {
          print('❌ [OSRM] Error: ${data['code']}');
          return null;
        }

        final distances = (data['distances'] as List)
            .map((row) => (row as List).map((d) => (d as num).toDouble()).toList())
            .toList();

        print('✅ [OSRM] Distance matrix calculated: ${distances.length}x${distances[0].length}');
        return distances;
      }

      return null;
    } catch (e) {
      print('❌ [OSRM] Error getting distance matrix: $e');
      return null;
    }
  }

  /// Decode polyline from OSRM response
  /// OSRM uses Google's polyline encoding algorithm
  /// 
  /// Parameters:
  /// - encoded: Encoded polyline string from OSRM
  /// 
  /// Returns: List of LocationData points
  List<LocationData> _decodePolyline(String encoded) {
    final points = <LocationData>[];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int result = 0;
      int shift = 0;
      int b;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      result = 0;
      shift = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LocationData(
        latitude: lat / 1e5,
        longitude: lng / 1e5,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        speed: 0,
      ));
    }

    return points;
  }

  /// Check if OSRM server is reachable
  Future<bool> healthCheck() async {
    try {
      final response = await _httpClient.get(Uri.parse('$baseUrl/status')).timeout(
        const Duration(seconds: 5),
      );

      final isHealthy = response.statusCode == 200;
      print('${isHealthy ? '✅' : '❌'} [OSRM] Health check: ${response.statusCode}');
      return isHealthy;
    } catch (e) {
      print('❌ [OSRM] Health check failed: $e');
      return false;
    }
  }
}
