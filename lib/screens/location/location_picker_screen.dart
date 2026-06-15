import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/typography.dart';
import '../../models/location_data.dart';
import '../../services/location/nominatim_service.dart';
import '../../services/location/location_service.dart';
import '../../services/core/notification_service.dart';

class LocationPickerScreen extends StatefulWidget {
  final String title;
  final String? initialLocationName;
  final double? initialLat;
  final double? initialLng;

  const LocationPickerScreen({
    Key? key,
    required this.title,
    this.initialLocationName,
    this.initialLat,
    this.initialLng,
  }) : super(key: key);

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late MapController _mapController;
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  
  LatLng? _selectedLocation;
  String? _selectedLocationName;
  List<NominatimLocation> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;
  bool _isLoadingAddress = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // Initialize with provided location or default to Bangladesh center
    if (widget.initialLat != null && widget.initialLng != null) {
      _selectedLocation = LatLng(widget.initialLat!, widget.initialLng!);
      _selectedLocationName = widget.initialLocationName;
    } else {
      _selectedLocation = const LatLng(23.8103, 90.4125); // Bangladesh center
    }
    
    print('🗺️  [LocationPickerScreen] Initialized with location: $_selectedLocation');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
      _selectedLocationName = null;
      _isLoadingAddress = true;
    });

    print('📍 [LocationPickerScreen] Map tapped at: ${location.latitude}, ${location.longitude}');

    // Reverse geocode to get address
    _reverseGeocodeLocation(location);
  }

  Future<void> _reverseGeocodeLocation(LatLng location) async {
    try {
      final address = await LocationService.getAddressFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (mounted) {
        setState(() {
          _selectedLocationName = address ?? 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
          _isLoadingAddress = false;
        });
        print('✓ [LocationPickerScreen] Address resolved: $_selectedLocationName');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _selectedLocationName = 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
          _isLoadingAddress = false;
        });
        print('⚠️  [LocationPickerScreen] Reverse geocoding failed: $e');
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    if (value.trim().length < 3) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    _debounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final results = await NominatimService.searchLocation(
          query: value.trim(),
          countryCode: 'bd',
          limit: 8,
        );

        if (mounted) {
          setState(() {
            _searchResults = results;
            _isSearching = false;
          });
          print('✓ [LocationPickerScreen] Found ${results.length} search results');
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _searchResults = [];
            _isSearching = false;
          });
          print('❌ [LocationPickerScreen] Search error: $e');
        }
      }
    });
  }

  void _selectSearchResult(NominatimLocation location) {
    final latLng = LatLng(location.latitude, location.longitude);
    
    setState(() {
      _selectedLocation = latLng;
      _selectedLocationName = location.displayName;
      _searchResults = [];
      _searchController.clear();
      _focusNode.unfocus();
    });

    // Animate map to selected location
    _mapController.move(latLng, 15);

    print('✓ [LocationPickerScreen] Selected from search: $_selectedLocationName');
  }

  void _centerOnCurrentLocation() async {
    try {
      final location = await LocationService.getCurrentLocation();
      if (location != null && mounted) {
        final latLng = LatLng(location.latitude, location.longitude);
        _mapController.move(latLng, 15);
        _onMapTap(latLng);
        print('✓ [LocationPickerScreen] Centered on current location');
      }
    } catch (e) {
      print('❌ [LocationPickerScreen] Error getting current location: $e');
      await NotificationService().showError('Could not get current location');
    }
  }

  void _confirmSelection() {
    if (_selectedLocation == null) {
      NotificationService().showError('Please select a location');
      return;
    }

    final result = {
      'latitude': _selectedLocation!.latitude,
      'longitude': _selectedLocation!.longitude,
      'displayName': _selectedLocationName ?? 'Lat: ${_selectedLocation!.latitude.toStringAsFixed(4)}, Lng: ${_selectedLocation!.longitude.toStringAsFixed(4)}',
    };

    print('✓ [LocationPickerScreen] Confirming location: $result');
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _centerOnCurrentLocation,
            tooltip: 'Current Location',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation ?? const LatLng(23.8103, 90.4125),
              initialZoom: 13,
              onTap: (tapPosition, point) => _onMapTap(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.tada_tracking_system',
              ),
              MarkerLayer(
                markers: _selectedLocation != null
                    ? [
                        Marker(
                          point: _selectedLocation!,
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ]
                    : [],
              ),
            ],
          ),

          // Search Bar
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search location...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchResults = []);
                              },
                            )
                          : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),

          // Search Results Dropdown
          if (_searchResults.isNotEmpty)
            Positioned(
              top: 70,
              left: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                  itemBuilder: (context, index) {
                    final result = _searchResults[index];
                    final parts = result.displayName.split(',');
                    final title = parts.first.trim();
                    final subtitle = parts.skip(1).take(2).join(',').trim();

                    return InkWell(
                      onTap: () => _selectSearchResult(result),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (subtitle.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  subtitle,
                                  style: AppTypography.bodySmall(context, color: Colors.grey.shade600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          // Selected Location Info & Confirm Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Location',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    if (_isLoadingAddress)
                      Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text('Fetching address...'),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_selectedLocationName != null)
                            Text(
                              _selectedLocationName!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 8),
                          Text(
                            'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                            style: AppTypography.caption(context, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _confirmSelection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Confirm Location',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
