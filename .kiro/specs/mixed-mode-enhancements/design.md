# Design Document: Mixed Mode Enhancements

## Overview

This design addresses critical bugs and enhancements for the mixed mode visit tracking system. The implementation fixes 6 identified gaps from the gap analysis, adds visual mode switch markers on maps, improves UI for mode switching dialogs, captures odometer readings for all mode switches, and implements comprehensive odometer history storage and submission for HR and BI analysis.

### Key Design Goals

1. **Data Integrity**: Eliminate race conditions and ensure all odometer readings are captured and preserved
2. **User Experience**: Provide clear visual feedback and professional UI for mode switching
3. **Traceability**: Maintain complete odometer history with timestamps and GPS coordinates
4. **Validation**: Prevent meaningless segments through minimum distance validation
5. **Visibility**: Display comprehensive information at each step of the visit flow

### Scope

**In Scope:**
- Fix race condition in Active Screen odometer loading
- Add startTime parameter flow through all screens
- Display starting odometer and distance breakdown in End Screen
- Validate minimum distance (0.1 km) before allowing mode switches
- Track GPS coordinates for all mode switches
- Display mode switch markers on map with distinct icons
- Enhance Switch to Public dialog with gradient background and professional styling
- Capture odometer reading when switching from PUBLIC to PRIVATE
- Store comprehensive odometer history with timestamps, mode context, and GPS coordinates
- Update VisitSegment model to support switch odometer data
- Pass odometer history through all screen transitions
- Display odometer history in Final Summary Screen
- Submit odometer history to backend in structured JSON format
- Update route configurations for new parameters

**Out of Scope:**
- Backend API changes (assumes backend can accept odometer history array)
- Historical data migration for existing visits
- Odometer reading OCR improvements
- Map performance optimizations beyond current implementation
- Multi-language support for new UI elements

## Architecture

### Component Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Mixed Mode Active Screen                  │
│  - Odometer loading with race condition fix                 │
│  - Mode switch validation (min 0.1 km)                      │
│  - GPS coordinate capture on switches                       │
│  - Enhanced Switch to Public dialog                         │
│  - Odometer capture for PUBLIC→PRIVATE                      │
└──────────────────────┬──────────────────────────────────────┘
                       │ Pass: startTime, odometerHistory
                       ↓
┌─────────────────────────────────────────────────────────────┐
│                    Mixed Mode End Screen                     │
│  - Display starting odometer                                │
│  - Display distance breakdown (private/public)              │
│  - Capture ending odometer                                  │
└──────────────────────┬──────────────────────────────────────┘
                       │ Pass: startTime, odometerHistory
                       ↓
┌─────────────────────────────────────────────────────────────┐
│                 Segment Summary Screen                       │
│  - Display segment counts                                   │
│  - Display distance breakdown                               │
└──────────────────────┬──────────────────────────────────────┘
                       │ Pass: startTime, odometerHistory
                       ↓
┌─────────────────────────────────────────────────────────────┐
│                  Verification Screen                         │
│  - Verify odometer vs GPS variance                          │
└──────────────────────┬──────────────────────────────────────┘
                       │ Pass: startTime, odometerHistory
                       ↓
┌─────────────────────────────────────────────────────────────┐
│                  Final Summary Screen                        │
│  - Display complete odometer history                        │
│  - Submit to backend with odometer history                  │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    Visit Map Widget                          │
│  - Display mode switch markers                              │
│  - Blue icon for PRIVATE→PUBLIC                             │
│  - Red icon for PUBLIC→PRIVATE                              │
│  - Show timestamp on marker tap                             │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Visit Start**: Odometer reading captured and stored in AppState
2. **Active Screen**: Loads odometer with loading state, prevents actions until loaded
3. **Mode Switches**: 
   - Validates minimum distance (0.1 km)
   - Captures GPS coordinates
   - Captures odometer reading (for PUBLIC→PRIVATE)
   - Adds entry to odometer history
4. **Visit End**: Captures final odometer, passes complete history forward
5. **Submission**: Odometer history included in backend payload

## Components and Interfaces

### 1. OdometerHistoryEntry Model

New data model to represent a single odometer reading event.

```dart
class OdometerHistoryEntry {
  final DateTime timestamp;
  final double odometer;
  final String mode; // 'PRIVATE' or 'PUBLIC'
  final double latitude;
  final double longitude;
  final String eventType; // 'START', 'SWITCH_TO_PUBLIC', 'SWITCH_TO_PRIVATE', 'END'
  
  OdometerHistoryEntry({
    required this.timestamp,
    required this.odometer,
    required this.mode,
    required this.latitude,
    required this.longitude,
    required this.eventType,
  });
  
  Map<String, dynamic> toJson();
  factory OdometerHistoryEntry.fromJson(Map<String, dynamic> json);
}
```

### 2. ModeSwitchMarker Model

New data model to represent a mode switch location for map display.

```dart
class ModeSwitchMarker {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String switchType; // 'PRIVATE_TO_PUBLIC' or 'PUBLIC_TO_PRIVATE'
  
  ModeSwitchMarker({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.switchType,
  });
}
```

### 3. Updated VisitSegment Model

Extend existing model to support switch odometer data.

```dart
class VisitSegment {
  // ... existing fields ...
  
  // NEW FIELDS
  final double? switchOdometer;
  final double? switchLatitude;
  final double? switchLongitude;
  final DateTime? switchTimestamp;
  
  // Updated constructor and copyWith method
}
```

### 4. Mixed Mode Active Screen

**State Variables:**
```dart
bool _isLoadingOdometer = true;
double _startOdometer = 0.0;
List<OdometerHistoryEntry> _odometerHistory = [];
List<ModeSwitchMarker> _modeSwitchMarkers = [];
```

**Key Methods:**
- `_loadStartOdometer()`: Async load with loading state
- `_validateMinimumDistance()`: Check 0.1 km threshold
- `_captureModeSwitchGPS()`: Record GPS coordinates
- `_showPublicModeSetupDialog()`: Enhanced dialog with gradient
- `_showPrivateModeOdometerDialog()`: New dialog for PUBLIC→PRIVATE
- `_addOdometerHistoryEntry()`: Add entry to history list
- `_addModeSwitchMarker()`: Add marker to list

### 5. Mixed Mode End Screen

**New Display Elements:**
- Starting odometer reading
- Private distance breakdown
- Public distance breakdown

**Updated Parameters:**
```dart
final DateTime startTime;
final List<OdometerHistoryEntry> odometerHistory;
```

### 6. Visit Map Widget

**New Parameters:**
```dart
final List<ModeSwitchMarker>? modeSwitchMarkers;
```

**New Methods:**
- `_buildModeSwitchMarkers()`: Create markers for switches
- `_getMarkerIcon()`: Return appropriate icon based on switch type
- `_showMarkerInfo()`: Display timestamp on tap

### 7. Visit Payload Builder

**Updated Method:**
```dart
Future<VisitSubmissionRequest> buildMixedModePayload({
  // ... existing parameters ...
  required List<OdometerHistoryEntry> odometerHistory,
  required List<VisitSegment> segments,
});
```

## Data Models

### OdometerHistoryEntry

```dart
class OdometerHistoryEntry {
  final DateTime timestamp;
  final double odometer;
  final String mode;
  final double latitude;
  final double longitude;
  final String eventType;
  
  OdometerHistoryEntry({
    required this.timestamp,
    required this.odometer,
    required this.mode,
    required this.latitude,
    required this.longitude,
    required this.eventType,
  });
  
  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'odometer': odometer,
    'mode': mode,
    'latitude': latitude,
    'longitude': longitude,
    'eventType': eventType,
  };
  
  factory OdometerHistoryEntry.fromJson(Map<String, dynamic> json) =>
      OdometerHistoryEntry(
        timestamp: DateTime.parse(json['timestamp']),
        odometer: json['odometer'],
        mode: json['mode'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        eventType: json['eventType'],
      );
}
```

### ModeSwitchMarker

```dart
class ModeSwitchMarker {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String switchType;
  
  ModeSwitchMarker({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.switchType,
  });
}
```

### Updated VisitSegment

```dart
class VisitSegment {
  final String id;
  final VisitType segmentType;
  final DateTime startTime;
  final DateTime? endTime;
  final double? odometerStart;
  final double? odometerEnd;
  final double? gpsDistance;
  final double? odometerDistance;
  final double? publicTransportCost;
  final String? startOdometerImage;
  final String? endOdometerImage;
  final bool isActive;
  final bool isVerified;
  
  // NEW FIELDS
  final double? switchOdometer;
  final double? switchLatitude;
  final double? switchLongitude;
  final DateTime? switchTimestamp;
  
  VisitSegment({
    required this.id,
    required this.segmentType,
    required this.startTime,
    this.endTime,
    this.odometerStart,
    this.odometerEnd,
    this.gpsDistance = 0.0,
    this.odometerDistance = 0.0,
    this.publicTransportCost = 0.0,
    this.startOdometerImage,
    this.endOdometerImage,
    this.isActive = true,
    this.isVerified = false,
    this.switchOdometer,
    this.switchLatitude,
    this.switchLongitude,
    this.switchTimestamp,
  });
  
  // Updated copyWith and serialization methods
}
```

### Backend Payload Structure

```json
{
  "visitId": "string",
  "officerId": "string",
  "startTime": "ISO8601",
  "endTime": "ISO8601",
  "visitType": "mixed",
  "segments": [
    {
      "segmentType": "private",
      "startTime": "ISO8601",
      "endTime": "ISO8601",
      "odometerStart": 1234.5,
      "odometerEnd": 1245.8,
      "gpsDistance": 11.2,
      "switchOdometer": 1245.8,
      "switchLatitude": 23.8103,
      "switchLongitude": 90.4125,
      "switchTimestamp": "ISO8601"
    }
  ],
  "odometerHistory": [
    {
      "timestamp": "ISO8601",
      "odometer": 1234.5,
      "mode": "PRIVATE",
      "latitude": 23.8103,
      "longitude": 90.4125,
      "eventType": "START"
    },
    {
      "timestamp": "ISO8601",
      "odometer": 1245.8,
      "mode": "PRIVATE",
      "latitude": 23.8150,
      "longitude": 90.4200,
      "eventType": "SWITCH_TO_PUBLIC"
    },
    {
      "timestamp": "ISO8601",
      "odometer": 1245.8,
      "mode": "PUBLIC",
      "latitude": 23.8200,
      "longitude": 90.4300,
      "eventType": "SWITCH_TO_PRIVATE"
    },
    {
      "timestamp": "ISO8601",
      "odometer": 1260.3,
      "mode": "PRIVATE",
      "latitude": 23.8250,
      "longitude": 90.4400,
      "eventType": "END"
    }
  ],
  "totalPrivateDistance": 25.5,
  "totalPublicDistance": 5.3,
  "totalGpsDistance": 30.8
}
```

## Error Handling

### 1. Race Condition Prevention

**Problem**: User clicks "End Visit" before odometer loads
**Solution**: 
- Disable "End Visit" button while `_isLoadingOdometer == true`
- Show loading indicator on button
- Only enable after successful load or error

```dart
ElevatedButton(
  onPressed: _isLoadingOdometer ? null : _handleEnd,
  child: _isLoadingOdometer
      ? CircularProgressIndicator()
      : Text('End Mixed Mode'),
)
```

### 2. Minimum Distance Validation

**Problem**: User switches modes without traveling
**Solution**:
- Check current segment distance >= 0.1 km
- Display warning message if below threshold
- Prevent mode switch until threshold met

```dart
if (segmentDistance < 0.1) {
  NotificationService().showWarning(
    'Please travel at least 100 meters before switching modes'
  );
  return;
}
```

### 3. GPS Coordinate Capture Failure

**Problem**: GPS unavailable during mode switch
**Solution**:
- Use last known location if current unavailable
- Log warning but allow switch to proceed
- Store (0.0, 0.0) as fallback with flag

```dart
try {
  final location = await LocationService.getCurrentLocation();
  latitude = location?.latitude ?? 0.0;
  longitude = location?.longitude ?? 0.0;
} catch (e) {
  print('Warning: GPS unavailable, using fallback');
  latitude = 0.0;
  longitude = 0.0;
}
```

### 4. Odometer History Validation

**Problem**: Incomplete odometer history at submission
**Solution**:
- Validate minimum 2 entries (start + end)
- Check chronological order
- Verify no negative odometer values
- Display error and prevent submission if invalid

```dart
if (odometerHistory.length < 2) {
  throw ArgumentError('Odometer history must have at least start and end readings');
}

for (int i = 1; i < odometerHistory.length; i++) {
  if (odometerHistory[i].odometer < odometerHistory[i-1].odometer) {
    throw ArgumentError('Odometer readings must be in ascending order');
  }
}
```

### 5. Parameter Missing in Navigation

**Problem**: Required parameters not passed between screens
**Solution**:
- Validate parameters at screen initialization
- Use default values with warning log
- Display error message to user if critical data missing

```dart
@override
void initState() {
  super.initState();
  if (widget.startTime == null) {
    print('ERROR: startTime not provided, using current time');
    _startTime = DateTime.now();
  }
  if (widget.odometerHistory == null || widget.odometerHistory.isEmpty) {
    print('ERROR: odometerHistory not provided');
    _odometerHistory = [];
  }
}
```

## Testing Strategy

### Unit Tests

1. **OdometerHistoryEntry Model**
   - Test JSON serialization/deserialization
   - Test field validation
   - Test timestamp formatting

2. **ModeSwitchMarker Model**
   - Test constructor validation
   - Test switch type validation

3. **VisitSegment Model**
   - Test new fields serialization
   - Test copyWith with new fields
   - Test backward compatibility

4. **Minimum Distance Validation**
   - Test threshold at exactly 0.1 km
   - Test below threshold (0.05 km)
   - Test above threshold (0.15 km)

5. **Odometer History Validation**
   - Test empty history rejection
   - Test single entry rejection
   - Test chronological order validation
   - Test ascending odometer validation

### Integration Tests

1. **Complete Mixed Mode Flow**
   - Start visit → Switch to PUBLIC → Switch to PRIVATE → End visit
   - Verify odometer history has 4 entries
   - Verify all GPS coordinates captured
   - Verify startTime flows through all screens

2. **Race Condition Prevention**
   - Start visit → Immediately click End
   - Verify button is disabled
   - Verify loading indicator shows
   - Verify button enables after load

3. **Mode Switch Validation**
   - Start visit → Immediately try to switch
   - Verify warning message displays
   - Travel 0.15 km → Try to switch
   - Verify switch succeeds

4. **Map Marker Display**
   - Complete visit with 2 mode switches
   - Verify 2 switch markers appear on map
   - Verify correct colors (blue/red)
   - Tap marker → Verify timestamp displays

### Widget Tests

1. **Enhanced Switch to Public Dialog**
   - Test gradient background renders
   - Test input field styling
   - Test icon colors
   - Test button styling

2. **End Screen Display**
   - Test starting odometer displays
   - Test distance breakdown displays
   - Test formatting (2 decimal places)
   - Test color coding (red/blue)

3. **Final Summary Odometer History**
   - Test history list renders
   - Test chronological order
   - Test timestamp formatting
   - Test expandable section

### Manual Testing Checklist

- [ ] Start visit, wait for odometer load, verify button enabled
- [ ] Start visit, immediately click End, verify button disabled
- [ ] Switch modes with 0 km traveled, verify warning
- [ ] Switch modes with 0.15 km traveled, verify success
- [ ] Complete full flow, verify all odometer readings captured
- [ ] Check map for switch markers after 2 switches
- [ ] Tap switch marker, verify timestamp displays
- [ ] Review Final Summary, verify odometer history complete
- [ ] Submit visit, verify payload includes odometer history
- [ ] Check backend logs for odometer history JSON

## Implementation Notes

### 1. State Management

- Use local state for odometer history (List<OdometerHistoryEntry>)
- Pass history through navigation extras
- Do not store in AppState (temporary data for single visit)

### 2. Performance Considerations

- Odometer history list will be small (typically 2-10 entries)
- No pagination needed
- JSON serialization is fast for small arrays
- Map markers limited by number of switches (typically 1-5)

### 3. Backward Compatibility

- New VisitSegment fields are optional
- Existing visits without switch data will work
- Backend should handle missing odometerHistory gracefully

### 4. UI/UX Guidelines

- Use consistent color coding: Red = PRIVATE, Blue = PUBLIC
- Format all odometer readings to 2 decimal places
- Format all distances to 2 decimal places
- Use human-readable timestamps (e.g., "10:30 AM")
- Show loading states for all async operations
- Provide clear error messages with actionable guidance

### 5. Logging Strategy

- Log all odometer history additions
- Log all mode switch validations
- Log GPS coordinate captures
- Log parameter passing between screens
- Use structured logging for debugging

### 6. Route Configuration Updates

Update `lib/config/routes.dart`:

```dart
GoRoute(
  path: '/mixed-mode-end',
  builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>;
    return MixedModeEndScreen(
      startOdometer: extra['startOdometer'],
      startTime: extra['startTime'], // NEW
      odometerHistory: extra['odometerHistory'], // NEW
      // ... other parameters
    );
  },
),
```

Apply similar updates to:
- `/mixed-mode-segment-summary`
- `/mixed-mode-verification`
- `/mixed-mode-final-summary`

## Dependencies

### Existing Dependencies (No Changes)
- `flutter_riverpod`: State management
- `go_router`: Navigation
- `flutter_map`: Map display
- `latlong2`: GPS coordinates

### No New Dependencies Required
All functionality can be implemented with existing packages.

## Deployment Considerations

### 1. Database Migration
- No database schema changes required
- Backend must support new `odometerHistory` field in payload
- Coordinate with backend team for API updates

### 2. Testing Environment
- Test with real GPS data in field
- Test with mock GPS data in office
- Test with airplane mode (GPS unavailable)

### 3. Rollout Strategy
- Deploy to staging environment first
- Test complete mixed mode flow
- Monitor backend logs for odometer history
- Deploy to production after validation

### 4. Monitoring
- Track odometer history submission success rate
- Monitor for validation errors
- Track mode switch frequency
- Monitor GPS coordinate capture success rate

## Future Enhancements

1. **Odometer History Analytics**
   - Display odometer history chart in app
   - Show distance traveled per segment
   - Highlight anomalies (large jumps)

2. **Mode Switch Recommendations**
   - Suggest optimal switch points based on route
   - Warn if switching too frequently

3. **Offline Support**
   - Queue odometer history for later submission
   - Sync when connectivity restored

4. **Enhanced Map Markers**
   - Show odometer reading on marker
   - Display distance since last switch
   - Animate marker appearance

5. **Export Functionality**
   - Export odometer history to CSV
   - Share route with switch markers
   - Generate PDF report
