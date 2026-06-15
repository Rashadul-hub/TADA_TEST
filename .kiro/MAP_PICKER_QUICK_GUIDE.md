# Map Picker - Quick Reference Guide

## How It Works

### For Users

**Option 1: Search**
1. Tap destination field
2. Type location name (e.g., "Gulshan", "Airport")
3. Tap desired result from dropdown
4. Location confirmed ✓

**Option 2: Map**
1. Tap destination field
2. Tap map icon (📍) in the field
3. Full-screen map opens
4. Tap anywhere on map to select location
5. Address auto-fetches
6. Tap "Confirm Location" button
7. Map closes, location confirmed ✓

**Option 3: Current Location**
1. Tap destination field
2. Tap map icon (📍)
3. Tap current location button (top-right corner)
4. Map centers on your GPS position
5. Tap "Confirm Location"
6. Location confirmed ✓

---

## What Gets Returned

When user confirms a location, the field receives:

```
Location Name: "Gulshan Avenue, Dhaka, Dhaka Division"
Latitude: 23.7808
Longitude: 90.4156
```

Or if address unavailable:
```
Location Name: "Lat: 23.7808, Lng: 90.4156"
Latitude: 23.7808
Longitude: 90.4156
```

---

## Features

✅ **Full-Screen Map**
- Interactive OpenStreetMap
- Tap to select location
- Red marker shows selection
- Smooth animations

✅ **Search Integration**
- Real-time search
- Up to 8 results
- Auto-complete
- Tap to select

✅ **Reverse Geocoding**
- Auto-fetches address
- Shows coordinates
- Fallback if unavailable
- Loading indicator

✅ **Current Location**
- GPS button (top-right)
- Centers map on user
- Auto-fetches address
- One-tap selection

✅ **Responsive Design**
- Works on all screen sizes
- Text wraps properly
- No overflow
- Touch-friendly

---

## Technical Details

### Files
- `lib/screens/location/location_picker_screen.dart` - Map picker screen
- `lib/widgets/location_search_field.dart` - Updated with map integration
- `lib/screens/mixed_visits/mixed_mode_active_screen.dart` - Uses map picker

### Services Used
- `LocationService` - GPS and reverse geocoding
- `NominatimService` - Location search (Photon + Nominatim)

### Map Provider
- OpenStreetMap (free, no API key needed)
- Tile layer: https://tile.openstreetmap.org/

### Geocoding
- **Forward:** Photon (primary) + Nominatim (fallback)
- **Reverse:** Google Geocoding API (via geocoding package)
- **Country Bias:** Bangladesh (88.0, 20.5, 92.7, 26.7)

---

## Customization

### Enable/Disable Map Picker
```dart
LocationSearchField(
  enableMapPicker: true,   // Set to false to disable
  // ... other parameters
)
```

### Change Initial Location
```dart
LocationPickerScreen(
  title: 'Select Destination',
  initialLat: 23.8103,
  initialLng: 90.4125,
  initialLocationName: 'Dhaka',
)
```

### Change Search Limit
In `location_picker_screen.dart`, line ~120:
```dart
limit: 8,  // Change to desired number
```

### Change Debounce Duration
In `location_picker_screen.dart`, line ~130:
```dart
const Duration(milliseconds: 600),  // Change delay
```

---

## Troubleshooting

### Map Not Showing
- Check internet connection (needs OSM tiles)
- Verify flutter_map and latlong2 packages installed
- Check device location permissions

### Search Not Working
- Minimum 3 characters required
- Check internet connection
- Verify Photon/Nominatim API accessible

### Address Not Showing
- Reverse geocoding may fail for remote areas
- Falls back to coordinates automatically
- Check internet connection

### GPS Not Working
- Check location permissions granted
- Verify GPS enabled on device
- Check location services available

---

## Performance Notes

- **Search Debounce:** 600ms (prevents excessive API calls)
- **Map Tiles:** Cached by flutter_map
- **Markers:** Single marker (efficient)
- **Async:** All network calls non-blocking

---

## Browser/Device Support

✅ **Tested On:**
- Android 10+
- Screen sizes: 320px to 600px+
- All aspect ratios

✅ **Supported:**
- Portrait and landscape
- Touch and tap
- Long-press (future)
- Pinch-zoom (flutter_map default)

---

## API Limits

- **Photon:** No rate limit (free tier)
- **Nominatim:** 1 request/second (free tier)
- **Geocoding:** Depends on package provider

---

## Security

- No API keys stored in code
- All requests over HTTPS
- User location only used locally
- No data sent to external servers (except geocoding APIs)

---

## Future Roadmap

- [ ] Favorites/bookmarks
- [ ] Route preview
- [ ] Distance display
- [ ] Offline maps
- [ ] Custom markers
- [ ] Geofencing
- [ ] Location history
- [ ] Share location

---

## Support

For issues or questions:
1. Check logs for error messages
2. Verify internet connection
3. Check location permissions
4. Review troubleshooting section above
