import 'dart:convert';
import 'package:http/http.dart' as http;

/// Geocoding service using Photon (primary) + Nominatim (fallback).
///
/// Photon (photon.komoot.io) is built on Elasticsearch over OSM data and
/// has much better POI / business-name coverage than raw Nominatim.
/// Nominatim is used as a fallback when Photon returns no results.
class NominatimService {
  // Photon — search-as-you-type, great POI coverage
  static const String _photonBase = 'https://photon.komoot.io';
  // Nominatim — fallback for structured address queries
  static const String _nominatimBase = 'https://nominatim.openstreetmap.org';
  static const String _userAgent = 'TADA_Tracking_System/1.0';

  /// Search for locations by name.
  /// Tries Photon first; falls back to Nominatim if Photon returns nothing.
  ///
  /// [countryCode] — ISO 3166-1 alpha-2 (e.g. "bd" for Bangladesh).
  /// [limit]       — max results to return.
  static Future<List<NominatimLocation>> searchLocation({
    required String query,
    String? countryCode,
    int limit = 6,
  }) async {
    if (query.trim().isEmpty) return [];

    // 1. Try Photon first
    final photonResults = await _searchPhoton(
      query: query,
      countryCode: countryCode,
      limit: limit,
    );
    if (photonResults.isNotEmpty) return photonResults;

    // 2. Fall back to Nominatim
    print('⚠️  [Geocoder] Photon returned nothing, trying Nominatim...');
    return _searchNominatim(
      query: query,
      countryCode: countryCode,
      limit: limit,
    );
  }

  /// Get the single best match for a query.
  static Future<NominatimLocation?> getBestMatch({
    required String query,
    String? countryCode,
  }) async {
    final results = await searchLocation(
      query: query,
      countryCode: countryCode,
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ─── Photon ────────────────────────────────────────────────────────────────

  static Future<List<NominatimLocation>> _searchPhoton({
    required String query,
    String? countryCode,
    int limit = 6,
  }) async {
    try {
      final params = <String, String>{
        'q': query,
        'limit': limit.toString(),
        'lang': 'en',
      };
      // Photon uses bbox bias, not a hard country filter.
      // For Bangladesh we bias toward Dhaka (23.8, 90.4) with a tight bbox.
      if (countryCode == 'bd') {
        params['bbox'] = '88.0,20.5,92.7,26.7'; // Bangladesh bounding box
      }

      final uri =
          Uri.parse('$_photonBase/api/').replace(queryParameters: params);

      print('🔍 [Photon] Searching: "$query"');

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        print('❌ [Photon] HTTP ${response.statusCode}');
        return [];
      }

      final Map<String, dynamic> data = json.decode(response.body);
      final features = data['features'] as List<dynamic>? ?? [];

      if (features.isEmpty) {
        print('⚠️  [Photon] No results for "$query"');
        return [];
      }

      final locations = features.map((f) {
        final props = f['properties'] as Map<String, dynamic>;
        final coords = f['geometry']['coordinates'] as List<dynamic>;
        // Photon returns [lon, lat]
        final lon = (coords[0] as num).toDouble();
        final lat = (coords[1] as num).toDouble();

        // Build a readable display name
        final parts = <String>[];
        if (props['name'] != null) parts.add(props['name'] as String);
        if (props['street'] != null) parts.add(props['street'] as String);
        if (props['city'] != null) parts.add(props['city'] as String);
        if (props['state'] != null) parts.add(props['state'] as String);
        if (props['country'] != null) parts.add(props['country'] as String);
        final displayName = parts.join(', ');

        return NominatimLocation(
          displayName: displayName.isNotEmpty ? displayName : 'Unknown',
          latitude: lat,
          longitude: lon,
          type: props['type'] as String? ?? props['osm_type'] as String? ?? '',
          importance: 0.5,
          address: NominatimAddress(
            road: props['street'] as String?,
            suburb: props['suburb'] as String?,
            city: props['city'] as String?,
            state: props['state'] as String?,
            country: props['country'] as String?,
            postcode: props['postcode'] as String?,
          ),
        );
      }).toList();

      print('✅ [Photon] Found ${locations.length} results');
      return locations;
    } catch (e) {
      print('❌ [Photon] Error: $e');
      return [];
    }
  }

  // ─── Nominatim fallback ────────────────────────────────────────────────────

  static Future<List<NominatimLocation>> _searchNominatim({
    required String query,
    String? countryCode,
    int limit = 6,
  }) async {
    try {
      final params = <String, String>{
        'q': query,
        'format': 'json',
        'limit': limit.toString(),
        'addressdetails': '1',
        if (countryCode != null) 'countrycodes': countryCode,
      };

      final uri = Uri.parse('$_nominatimBase/search')
          .replace(queryParameters: params);

      print('🔍 [Nominatim] Searching: "$query"');

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': _userAgent,
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        print('❌ [Nominatim] HTTP ${response.statusCode}');
        return [];
      }

      final List<dynamic> data = json.decode(response.body);
      if (data.isEmpty) {
        print('⚠️  [Nominatim] No results for "$query"');
        return [];
      }

      final locations = data.map((item) {
        return NominatimLocation(
          displayName: item['display_name'] as String? ?? '',
          latitude: double.parse(item['lat'] as String),
          longitude: double.parse(item['lon'] as String),
          type: item['type'] as String? ?? '',
          importance: (item['importance'] as num?)?.toDouble() ?? 0.0,
          address: NominatimAddress.fromJson(
              item['address'] as Map<String, dynamic>? ?? {}),
        );
      }).toList();

      print('✅ [Nominatim] Found ${locations.length} results');
      return locations;
    } catch (e) {
      print('❌ [Nominatim] Error: $e');
      return [];
    }
  }
}

// ─── Data models ──────────────────────────────────────────────────────────────

class NominatimLocation {
  final String displayName;
  final double latitude;
  final double longitude;
  final String type;
  final double importance;
  final NominatimAddress address;

  NominatimLocation({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.importance,
    required this.address,
  });

  @override
  String toString() =>
      'NominatimLocation($displayName, $latitude, $longitude)';
}

class NominatimAddress {
  final String? road;
  final String? suburb;
  final String? city;
  final String? state;
  final String? country;
  final String? postcode;

  NominatimAddress({
    this.road,
    this.suburb,
    this.city,
    this.state,
    this.country,
    this.postcode,
  });

  factory NominatimAddress.fromJson(Map<String, dynamic> json) {
    return NominatimAddress(
      road: json['road'] as String?,
      suburb: json['suburb'] as String?,
      city: (json['city'] ?? json['town'] ?? json['village']) as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      postcode: json['postcode'] as String?,
    );
  }

  String get shortAddress {
    final parts = <String>[];
    if (road != null) parts.add(road!);
    if (city != null) parts.add(city!);
    return parts.join(', ');
  }
}
