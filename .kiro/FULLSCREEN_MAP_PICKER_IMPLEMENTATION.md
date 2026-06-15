# Full-Screen Map Picker Implementation

## Date: May 5, 2026

## Overview
Implemented a full-screen interactive map picker that allows users to:
- View a full-screen map of Bangladesh
- Search for locations by name
- Tap on the map to select a location
- Get automatic reverse geocoding for selected points
- Confirm and return location data to the parent screen

---

## Features Implemented

### 1. Full-Screen Map Interface
**File:** `lib/screens/location/location_picker_screen.dart`

**Features:**
- Interactive OpenStreetMap (OSM) using flutter_map
- Tap anywhere on map to select location
- Red marker with white border shows selected point
- Smooth map animations when selecting from search
- Current location button (top-right) to center on user's GPS

**Map Configuration:**
- Initial center: Bangladesh (23.8103, 90.4125)
- Initial zoom: 13
- Tile provider: OpenStreetMap
- Marker styling: Red circle with location icon

### 2. Search Functionality
**Features:**
- Real-time search with 600ms debounce
- Dropdown shows up to 8 results
- Results display title and subtitle
- Tap result to move map and select location
- Search results auto-dismiss when location selected

**Search Integration:**
- Uses Photon + Nominatim geocoding service
- Country-biased to Bangladesh
- Minimum 3 characters to trigger search
- Loading indicator during search

### 3. Reverse Geocoding
**Features:**
- Automatically fetches address when map is tapped
- Shows address name if available
- Falls back to coordinates if address unavailable
- Loading indicator while fetching address
- Coordinates displayed in monospace font

**Address Format:**
- Primary: Full address from geocoding service
- Fallback: "Lat: X.XXXXXX, Lng: Y.YYYYYY"

### 4. Location Confirmation
**Features:**
- Bottom sheet shows selected location details
- Displays address name (if available)
- Shows precise coordinates (6 decimal places)
- Green "Confirm Location" button
- Returns location data to parent screen

**Returned Data:**
```dart
{
  'latitude': double,
  'longitude': double,
  'displayName': String,
}
```

### 5. Map Picker Integration in LocationSearchField
**File:** `lib/widgets/location_search_field.dart`

**New Features:**
- Map icon button in suffix area
- Opens full-screen map picker when tapped
- Integrates map selection with search field
- Shows map icon when field is empty or has text
- Seamless transition between search and map modes

**UI Changes:**
- Added `enableMapPicker` parameter (default: true)
- Map icon appears in suffix area
- Updated hint text: "Search destination or tap map icon..."
- Updated error message: "Try a different name or use the map."

---

## User Flow

### Scenario 1: Search-Based Selection
1. User taps destination field
2. User types location name (e.g., "Gulshan")
3. Dropdown shows search results
4. User taps desired result
5. Location confirmed and field updated

### Scenario 2: Map-Based Selection
1. User taps destination field
2. User taps map icon (📍) in suffix area
3. Full-screen map opens
4. User taps on map to select location
5. Address auto-fetches and displays
6. User taps "Confirm Location" button
7. Map closes and field updates with location

### Scenario 3: Search + Map Combination
1. User taps destination field
2. User types partial location name
3. User taps map icon to refine search
4. Full-screen map opens
5. User can search within map or tap directly
6. User confirms selection
7. Field updates with precise location

---

## Technical Implementation

### LocationPickerScreen Class

**Constructor Parameters:**
```dart
LocationPickerScreen({
  required String title,           // Screen title
  String? initialLocationName,     // Pre-filled location name
  double? initialLat,              // Initial latitude
  double? initialLng,              // Initial longitude
})
```

**Key Methods:**

1. **_onMapTap(LatLng location)**
   - Called when user taps map
   - Updates selected location
   - Triggers reverse geocoding
   - Logs tap coordinates

2. **_reverseGeocodeLocation(LatLng location)**
   - Fetches address from coordinates
   - Updates UI with address or fallback
   - Handles errors gracefully
   - Shows loading indicator

3. **_onSearchChanged(String value)**
   - Debounced search (600ms)
   - Queries Photon/Nominatim API
   - Updates search results dropdown
   - Minimum 3 characters required

4. **_selectSearchResult(NominatimLocation location)**
   - Updates selected location
   - Animates map to result
   - Clears search field
   - Dismisses keyboard

5. **_centerOnCurrentLocation()**
   - Gets user's current GPS position
   - Animates map to current location
   - Triggers reverse geocoding
   - Shows error if GPS unavailable

6. **_confirmSelection()**
   - Validates location selected
   - Builds result map with lat/lng/name
   - Closes screen and returns data
   - Logs confirmation

### LocationSearchField Updates

**New Parameter:**
```dart
bool enableMapPicker = true  // Enable/disable map picker
```

**New Method:**
```dart
Future<void> _openMapPicker() async
```
- Launches LocationPickerScreen
- Handles returned location data
- Converts to NominatimLocation
- Calls onLocationSelected callback

**UI Updates:**
- Map icon button in suffix area
- Shows when field is empty or has text
- Positioned before close button
- Tooltip: "Open Map"

---

## Integration with Mixed Mode

### In mixed_mode_active_screen.dart

**Destination Location Field:**
```dart
LocationSearchField(
  label: 'Destination Location Name',
  hint: 'Search destination or tap map icon...',
  prefixIcon: Icons.location_on_outlined,
  countryCode: 'bd',
  enableMapPicker: true,  // Enable map picker
  onLocationSelected: (loc) {
    setDialogState(() {
      destinationLocationLat = loc.latitude.toString();
      destinationLocationLng = loc.longitude.toString();
    });
  },
  onCleared: () {
    setDialogState(() {
      destinationLocationLat = null;
      destinationLocationLng = null;
    });
  },
)
```

**Behavior:**
- User can search by typing
- User can tap map icon to open full-screen picker
- Both methods update the same destination location variables
- Validation ensures location is selected before submission

---

## Dependencies

**Required Packages:**
- `flutter_map: ^6.0.0` - Interactive map widget
- `latlong2: ^0.9.0` - Latitude/longitude handling
- `geocoding: ^2.1.0` - Reverse geocoding (already in project)

**Services Used:**
- `LocationService.getCurrentLocation()` - Get user's GPS
- `LocationService.getAddressFromCoordinates()` - Reverse geocoding
- `NominatimService.searchLocation()` - Location search

---

## Error Handling

### GPS Errors
- **No Permission:** Shows error notification
- **GPS Disabled:** Shows error notification
- **Timeout:** Falls back to manual selection

### Geocoding Errors
- **Reverse Geocoding Fails:** Shows coordinates as fallback
- **Search Fails:** Clears results, allows manual map selection
- **Network Error:** Shows error, allows map-based selection

### Validation
- **No Location Selected:** Shows error on confirm
- **Invalid Coordinates:** Prevents confirmation
- **Missing Address:** Uses coordinates as fallback

---

## Performance Optimizations

1. **Debounced Search:** 600ms delay prevents excessive API calls
2. **Lazy Loading:** Search results only load when needed
3. **Map Caching:** OSM tiles cached by flutter_map
4. **Efficient Markers:** Single marker updated instead of recreating
5. **Async Operations:** Geocoding doesn't block UI

---

## Testing Scenarios

### ✅ Search-Based Selection
1. Open destination field
2. Type "Gulshan"
3. Tap first result
4. Verify location updates

### ✅ Map-Based Selection
1. Open destination field
2. Tap map icon
3. Tap on map at desired location
4. Wait for address to load
5. Tap "Confirm Location"
6. Verify location updates

### ✅ Current Location
1. Open destination field
2. Tap map icon
3. Tap current location button (top-right)
4. Verify map centers on GPS
5. Tap "Confirm Location"

### ✅ Search Within Map
1. Open destination field
2. Tap map icon
3. Type location name in search bar
4. Tap result
5. Verify map moves to result
6. Tap "Confirm Location"

### ✅ Long Address Names
1. Select location with long address
2. Verify text wraps properly
3. Verify no overflow
4. Tap "Confirm Location"

### ✅ Coordinates Display
1. Select any location
2. Verify coordinates show 6 decimal places
3. Verify monospace font
4. Verify accuracy

---

## Files Created/Modified

### Created:
- `lib/screens/location/location_picker_screen.dart` - Full-screen map picker

### Modified:
- `lib/widgets/location_search_field.dart` - Added map picker integration
- `lib/screens/mixed_visits/mixed_mode_active_screen.dart` - Enabled map picker for destination

---

## Verification

```
✅ lib/screens/location/location_picker_screen.dart: No diagnostics found
✅ lib/widgets/location_search_field.dart: No diagnostics found
✅ lib/screens/mixed_visits/mixed_mode_active_screen.dart: No diagnostics found
```

---

## Future Enhancements

1. **Favorites:** Save frequently used locations
2. **Route Preview:** Show route from current to destination
3. **Distance Display:** Show distance from current location
4. **Offline Maps:** Support offline map tiles
5. **Custom Markers:** Different marker styles for different location types
6. **Geofencing:** Visual geofence circles on map
7. **History:** Recently selected locations
8. **Sharing:** Share location via link

---

## User Experience Improvements

- **Intuitive:** Tap map or search - both work seamlessly
- **Fast:** Debounced search prevents lag
- **Accurate:** 6 decimal place precision
- **Responsive:** Works on all screen sizes
- **Accessible:** Clear labels and tooltips
- **Forgiving:** Fallback to coordinates if address unavailable
- **Visual Feedback:** Loading indicators and confirmations

---

## Summary

The full-screen map picker provides users with two powerful ways to select locations:
1. **Search:** Quick selection by typing location name
2. **Map:** Precise selection by tapping on map

Both methods integrate seamlessly with the existing LocationSearchField widget and provide accurate location data with automatic reverse geocoding. The implementation is performant, error-resistant, and user-friendly.
