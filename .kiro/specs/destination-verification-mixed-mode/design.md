# Automatic Destination Verification for Mixed Mode PUBLIC Segments - Design Document

## Overview

This design document specifies the implementation of automatic destination verification for Mixed Mode PUBLIC segments in the TADA Tracking System. The feature monitors GPS position in the background and automatically marks destinations as "REACHED" when users come within 500 meters of their selected destination. The system integrates seamlessly with existing Visit_Route_Tracker, Location_Service, and Visit_Map_Widget components while maintaining battery efficiency and accuracy.

### Key Design Goals

1. **Seamless Integration**: Reuse existing GPS tracking infrastructure (Visit_Route_Tracker) to avoid duplicate tracking
2. **Battery Efficiency**: No additional GPS requests; leverage existing location updates
3. **Accuracy**: Use Haversine formula with 500m threshold and GPS accuracy filtering (< 8m)
4. **Real-time Feedback**: Immediate visual confirmation when destination is reached
5. **Data Integrity**: Store verification data for HR review and backend sync
6. **State Persistence**: Survive app backgrounding and process death

## Architecture

### Component Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    Mixed Mode Active Screen                      │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  PUBLIC Mode Dialog (Destination Selection)                │ │
│  └────────────────────────────────────────────────────────────┘ │
└───────────────────────┬─────────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│         Destination Verification Provider (NEW)                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  State: DestinationVerificationState                      │  │
│  │  - destinationLat/Lng                                     │  │
│  │  - isReached                                              │  │
│  │  - verificationTimestamp                                  │  │
│  │  - actualDistance                                         │  │
│  └──────────────────────────────────────────────────────────┘  │
└───────────┬─────────────────────────────────────────────────────┘
            │
            │ subscribes to
            ▼
┌─────────────────────────────────────────────────────────────────┐
│              Visit Route Tracker Provider (EXISTING)             │
│  - Emits GPS location updates every 5 seconds                   │
│  - Applies Kalman filtering and accuracy checks                 │
└───────────┬─────────────────────────────────────────────────────┘
            │
            │ uses
            ▼
┌─────────────────────────────────────────────────────────────────┐
│                 Location Service (EXISTING)                      │
│  - calculateDistance() - Haversine formula                      │
│  - calculateTotalDistance() - Sum of segments                   │
│  - MAX_ACCEPTABLE_ACCURACY = 8.0 meters                         │
└─────────────────────────────────────────────────────────────────┘
            │
            │ stores to
            ▼
┌─────────────────────────────────────────────────────────────────┐
│            Local Database Service (EXISTING)                     │
│  - Hive box: 'destination_verifications'                        │
│  - Stores verification data for backend sync                    │
└─────────────────────────────────────────────────────────────────┘
            │
            │ displays on
            ▼
┌─────────────────────────────────────────────────────────────────┐
│              Visit Map Widget (EXISTING - ENHANCED)              │
│  - Shows destination marker (blue → green when reached)         │
│  - Draws route from current location to destination             │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow

```
1. User switches to PUBLIC mode
   ↓
2. Dialog captures destination coordinates
   ↓
3. DestinationVerificationProvider initializes with destination
   ↓
4. Provider subscribes to VisitRouteTracker location updates
   ↓
5. On each GPS update:
   - Calculate distance to destination (Haversine)
   - Check if distance <= 500m AND accuracy < 8m
   - If YES: Mark as REACHED, store timestamp, notify user
   ↓
6. UI updates automatically via Riverpod state management
   ↓
7. Verification data stored to Hive for backend sync
```

## Components and Interfaces

### 1. Destination Verification Provider (NEW)

**File**: `lib/providers/destination_verification_provider.dart`

**Purpose**: Manages destination verification state and monitors GPS proximity

**State Model**:
```dart
class DestinationVerificationState {
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String? destinationName;
  final bool isReached;
  final DateTime? verificationTimestamp;
  final double? actualDistance; // in meters
  final bool isMonitoring;
  
  const DestinationVerificationState({
    this.destinationLatitude,
    this.destinationLongitude,
    this.destinationName,
    this.isReached = false,
    this.verificationTimestamp,
    this.actualDistance,
    this.isMonitoring = false,
  });
}
```

**Key Methods**:
```dart
class DestinationVerificationNotifier extends StateNotifier<DestinationVerificationState> {
  // Start monitoring destination proximity
  void startMonitoring({
    required double destinationLat,
    required double destinationLng,
    required String destinationName,
  });
  
  // Stop monitoring (when switching back to PRIVATE)
  void stopMonitoring();
  
  // Handle GPS location updates from VisitRouteTracker
  void _onLocationUpdate(LocationData location);
  
  // Check if destination is reached
  bool _checkDestinationReached(LocationData location);
  
  // Mark destination as reached
  Future<void> _markDestinationReached(LocationData location);
  
  // Calculate actual distance traveled
  Future<double> _calculateActualDistance(List<LocationData> trail);
  
  // Persist verification data
  Future<void> _persistVerificationData();
  
  // Restore state from storage
  Future<void> restoreState();
}
```

**Integration Points**:
- Subscribes to `visitRouteTrackerProvider` for GPS updates
- Uses `LocationService.calculateDistance()` for proximity checks
- Uses `LocationService.calculateTotalDistance()` for actual distance
- Stores data via `LocalDatabaseService`
- Triggers notifications via `NotificationService`

### 2. Destination Verification Data Model (NEW)

**File**: `lib/models/destination_verification.dart`

**Purpose**: Data model for storing verification records

```dart
class DestinationVerification {
  final String id; // UUID
  final String visitId;
  final String publicSegmentId;
  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationName;
  final double currentLocationLatitude;
  final double currentLocationLongitude;
  final String currentLocationName;
  final DateTime segmentStartTime;
  final DateTime? verificationTimestamp;
  final bool isReached;
  final double? actualDistance; // meters
  final double? straightLineDistance; // meters
  final List<Map<String, dynamic>> gpsTrail; // Serialized LocationData
  
  DestinationVerification({
    required this.id,
    required this.visitId,
    required this.publicSegmentId,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationName,
    required this.currentLocationLatitude,
    required this.currentLocationLongitude,
    required this.currentLocationName,
    required this.segmentStartTime,
    this.verificationTimestamp,
    this.isReached = false,
    this.actualDistance,
    this.straightLineDistance,
    this.gpsTrail = const [],
  });
  
  Map<String, dynamic> toMap();
  factory DestinationVerification.fromMap(Map<String, dynamic> map);
}
```

### 3. Local Database Service Enhancement (EXISTING - ENHANCED)

**File**: `lib/services/core/local_database_service.dart`

**New Methods**:
```dart
class LocalDatabaseService {
  static const String destinationVerificationsBoxName = 'destination_verifications';
  
  // Save destination verification record
  static Future<void> saveDestinationVerification(
    DestinationVerification verification
  ) async;
  
  // Get verification by segment ID
  static Future<DestinationVerification?> getDestinationVerification(
    String publicSegmentId
  ) async;
  
  // Get all verifications for a visit
  static Future<List<DestinationVerification>> getVerificationsByVisit(
    String visitId
  ) async;
  
  // Update verification when destination is reached
  static Future<void> updateVerificationReached(
    String publicSegmentId,
    DateTime timestamp,
    double actualDistance,
  ) async;
}
```

### 4. Visit Map Widget Enhancement (EXISTING - ENHANCED)

**File**: `lib/widgets/visit_map_widget.dart`

**New Features**:
- Display destination marker (blue when pending, green when reached)
- Show route line from current location to destination
- Update marker color when destination is reached

**New Parameters**:
```dart
class VisitMapWidget extends ConsumerWidget {
  final List<LocationData>? locationPoints;
  final String? title;
  final double height;
  final double? destinationLatitude; // NEW
  final double? destinationLongitude; // NEW
  final bool isDestinationReached; // NEW
  
  // ... existing code
}
```

**Marker Logic**:
```dart
List<Marker> _buildMarkers(
  List<LocationData> points,
  double? destLat,
  double? destLng,
  bool isReached,
) {
  final markers = <Marker>[];
  
  // Start marker (green)
  markers.add(/* existing start marker */);
  
  // Current location marker (blue navigation icon)
  markers.add(/* existing current location marker */);
  
  // Destination marker (NEW)
  if (destLat != null && destLng != null) {
    markers.add(
      Marker(
        point: LatLng(destLat, destLng),
        child: Container(
          decoration: BoxDecoration(
            color: isReached ? Colors.green : Colors.blue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(
            isReached ? Icons.check_circle : Icons.location_on,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
  
  return markers;
}
```

### 5. Mixed Mode Active Screen Enhancement (EXISTING - ENHANCED)

**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

**Changes**:
1. Watch `destinationVerificationProvider` for state updates
2. Pass destination coordinates to `VisitMapWidget`
3. Display "REACHED" status in UI when destination is verified
4. Start destination monitoring when PUBLIC mode begins
5. Stop monitoring when switching back to PRIVATE

**UI Updates**:
```dart
// In build method
final verificationState = ref.watch(destinationVerificationProvider);

// Display REACHED status
if (verificationState.isReached) {
  Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.green.shade50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green),
        SizedBox(width: 8),
        Text('Destination REACHED', style: TextStyle(color: Colors.green)),
      ],
    ),
  );
}

// Pass to map widget
VisitMapWidget(
  locationPoints: route.points,
  destinationLatitude: verificationState.destinationLatitude,
  destinationLongitude: verificationState.destinationLongitude,
  isDestinationReached: verificationState.isReached,
);
```

### 6. Notification Service Enhancement (EXISTING - ENHANCED)

**File**: `lib/services/core/notification_service.dart`

**New Method**:
```dart
class NotificationService {
  /// Show destination reached notification
  Future<void> showDestinationReached(String destinationName) async {
    await HapticFeedback.mediumImpact();
    
    await showSuccess('Destination reached: $destinationName');
    
    // System tray notification
    const androidDetails = AndroidNotificationDetails(
      'destination_verification_channel',
      'Destination Verification',
      channelDescription: 'Notifications for destination arrival',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_bg_service_small',
    );
    
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch,
      'Destination Reached',
      'You have arrived at $destinationName',
      NotificationDetails(android: androidDetails),
    );
  }
}
```

## Data Models

### DestinationVerificationState

```dart
class DestinationVerificationState {
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String? destinationName;
  final bool isReached;
  final DateTime? verificationTimestamp;
  final double? actualDistance; // meters
  final bool isMonitoring;
  
  // Computed property
  String get statusText => isReached ? 'REACHED' : 'IN PROGRESS';
  
  // Computed property
  Color get statusColor => isReached ? Colors.green : Colors.blue;
}
```

### DestinationVerification (Database Model)

```dart
class DestinationVerification {
  final String id;
  final String visitId;
  final String publicSegmentId;
  
  // Destination info
  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationName;
  
  // Starting point info
  final double currentLocationLatitude;
  final double currentLocationLongitude;
  final String currentLocationName;
  
  // Timing
  final DateTime segmentStartTime;
  final DateTime? verificationTimestamp;
  
  // Status
  final bool isReached;
  
  // Distance metrics
  final double? actualDistance; // meters (GPS trail)
  final double? straightLineDistance; // meters (Haversine)
  
  // GPS trail for verification
  final List<Map<String, dynamic>> gpsTrail;
  
  // Metadata
  final String officerId;
  final String deviceId;
}
```

### Hive Box Schema

**Box Name**: `destination_verifications`

**Key**: `publicSegmentId` (String)

**Value**: Map representation of `DestinationVerification`

```dart
{
  'id': 'uuid-string',
  'visitId': 'visit-uuid',
  'publicSegmentId': 'segment-uuid',
  'destinationLatitude': 23.8103,
  'destinationLongitude': 90.4125,
  'destinationName': 'Hazrat Shahjalal International Airport',
  'currentLocationLatitude': 23.7461,
  'currentLocationLongitude': 90.3742,
  'currentLocationName': 'Motijheel, Dhaka',
  'segmentStartTime': '2024-01-15T10:30:00.000Z',
  'verificationTimestamp': '2024-01-15T11:15:23.456Z',
  'isReached': true,
  'actualDistance': 12450.5, // meters
  'straightLineDistance': 9800.2, // meters
  'gpsTrail': [
    {'latitude': 23.7461, 'longitude': 90.3742, 'timestamp': '...'},
    // ... more points
  ],
  'officerId': 'officer-123',
  'deviceId': 'device-456',
}
```


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*


### Property Reflection

After analyzing all acceptance criteria, I identified the following redundancies:

**Redundant Properties:**
1. Requirements 1.5, 8.1, 12.6, 14.4 all test GPS accuracy filtering (> 8m rejection) - **CONSOLIDATE** into single property
2. Requirements 1.3, 5.3 both test distance calculation on GPS update - **CONSOLIDATE** into single property
3. Requirements 1.6, 2.7 both test monitoring stops when switching modes - **CONSOLIDATE** into single property
4. Requirements 3.5, 11.1 both test notification display on REACHED - **CONSOLIDATE** into single property
5. Requirements 4.2, 2.2 both test timestamp storage on REACHED - **CONSOLIDATE** into single property
6. Requirements 4.3, 2.3 both test actual distance storage on REACHED - **CONSOLIDATE** into single property
7. Requirements 4.6, 13.3 both test metadata inclusion - **CONSOLIDATE** into single property
8. Requirements 10.4, 10.5 test state persistence round-trip - **CONSOLIDATE** into single round-trip property
9. Requirements 6.7, 15.4 both test error handling and retry - **CONSOLIDATE** into single property

**Properties to Keep:**
- Core verification logic (2.1): Distance threshold check
- State management (10.1, 10.2, 10.3, 10.6, 10.7): State transitions
- Data storage (4.1, 4.4, 4.7): Persistence operations
- Integration (5.1, 5.2, 5.4, 5.5, 5.7): Component communication
- Validation (9.5, 13.4, 15.3): Input validation
- Performance (14.1, 14.3, 14.5, 14.6, 14.7): Efficiency constraints
- Error handling (15.1): GPS unavailability

After consolidation, we have **25 unique properties** that provide comprehensive validation coverage.

### Property 1: GPS Accuracy Filtering

*For any* GPS location update with accuracy > 8 meters, the system SHALL reject the point and not use it for verification or distance calculation.

**Validates: Requirements 1.5, 8.1, 12.6, 14.4**

### Property 2: Distance Calculation on GPS Update

*For any* GPS location update received during PUBLIC mode, the system SHALL calculate the distance from current position to destination location.

**Validates: Requirements 1.3, 5.3**

### Property 3: Destination Reached Threshold

*For any* GPS position where the distance to destination is <= 500 meters AND GPS accuracy < 8 meters, the system SHALL mark the destination as REACHED.

**Validates: Requirements 2.1, 2.6**

### Property 4: Monitoring State Transitions

*For any* mode switch from PUBLIC to PRIVATE or destination REACHED event, the system SHALL stop destination monitoring while continuing route tracking.

**Validates: Requirements 1.6, 2.7**

### Property 5: Verification Timestamp Recording

*For any* destination REACHED event, the system SHALL record a verification timestamp with millisecond precision and store it in the database.

**Validates: Requirements 2.2, 4.2**

### Property 6: Actual Distance Calculation and Storage

*For any* destination REACHED event, the system SHALL calculate the actual distance traveled from GPS trail and store it in the database.

**Validates: Requirements 2.3, 4.3**

### Property 7: First Valid Point Triggers REACHED

*For any* sequence of GPS points within the 500m threshold with acceptable accuracy, the system SHALL mark REACHED on the first valid point.

**Validates: Requirements 8.4**

### Property 8: Notification on Destination Reached

*For any* destination REACHED event, the system SHALL display a success notification with the destination name and trigger haptic feedback.

**Validates: Requirements 3.5, 11.1**

### Property 9: Destination Coordinates Storage

*For any* PUBLIC segment start, the system SHALL store the destination coordinates (latitude, longitude) to the database.

**Validates: Requirements 4.1**

### Property 10: GPS Trail Storage

*For any* GPS location update during an active PUBLIC segment, the system SHALL store the GPS coordinates to the database.

**Validates: Requirements 4.4**

### Property 11: Metadata Inclusion

*For any* verification data stored or sync payload prepared, the system SHALL include metadata: officer ID, device ID, segment start time, and segment end time.

**Validates: Requirements 4.6, 13.3**

### Property 12: Database Persistence

*For any* verification data record, the system SHALL persist it to the local database for backend sync.

**Validates: Requirements 4.7**

### Property 13: Subscription on PUBLIC Segment Start

*For any* PUBLIC segment start, the Destination_Verifier SHALL subscribe to Visit_Route_Tracker location updates.

**Validates: Requirements 5.1**

### Property 14: Location Update Reception

*For any* location update emitted by Visit_Route_Tracker during PUBLIC mode, the Destination_Verifier SHALL receive the update.

**Validates: Requirements 5.2**

### Property 15: Segment Status Notification

*For any* destination REACHED event, the Destination_Verifier SHALL notify Visit_Route_Tracker to update the segment status.

**Validates: Requirements 5.4**

### Property 16: Unsubscription on Segment End

*For any* PUBLIC segment end, the Destination_Verifier SHALL unsubscribe from Visit_Route_Tracker updates.

**Validates: Requirements 5.5**

### Property 17: Rejected Point Skipping

*For any* GPS point rejected by Visit_Route_Tracker due to poor accuracy, the Destination_Verifier SHALL skip that point without processing.

**Validates: Requirements 5.7**

### Property 18: Unit Conversion

*For any* distance calculation result in kilometers, the system SHALL convert it to meters for threshold comparison.

**Validates: Requirements 6.3**

### Property 19: Error Handling and Retry

*For any* distance calculation failure, the system SHALL log the error and retry on the next GPS update.

**Validates: Requirements 6.7, 15.4**

### Property 20: Auto-fetch on Dialog Open

*For any* PUBLIC mode dialog open event, the system SHALL auto-fetch the current location using GPS and reverse geocoding.

**Validates: Requirements 9.2**

### Property 21: Destination Coordinates Storage on Selection

*For any* destination location selection in the dialog, the system SHALL store the destination coordinates for verification.

**Validates: Requirements 9.4**

### Property 22: Dialog Validation

*For any* dialog submission attempt, the system SHALL validate that both current and destination locations are selected.

**Validates: Requirements 9.5**

### Property 23: Monitoring Start on Valid Submission

*For any* valid dialog submission, the system SHALL start destination monitoring immediately.

**Validates: Requirements 9.6**

### Property 24: No Monitoring on Cancellation

*For any* dialog cancellation, the system SHALL not start PUBLIC segment or destination monitoring.

**Validates: Requirements 9.7**

### Property 25: State Initialization

*For any* PUBLIC segment start, the Destination_State_Manager SHALL initialize verification state with destination coordinates and REACHED=false.

**Validates: Requirements 10.1**

### Property 26: State Update on REACHED

*For any* destination REACHED event, the Destination_State_Manager SHALL update state to REACHED=true and store the timestamp.

**Validates: Requirements 10.2**

### Property 27: REACHED Status Preservation

*For any* mode switch from PUBLIC to PRIVATE, the Destination_State_Manager SHALL preserve the REACHED status for the current PUBLIC segment.

**Validates: Requirements 10.3**

### Property 28: State Persistence Round-trip

*For any* verification state, persisting to local storage then restoring SHALL produce an identical state.

**Validates: Requirements 10.4, 10.5**

### Property 29: Data Finalization on Segment End

*For any* PUBLIC segment end, the Destination_State_Manager SHALL finalize verification data and prepare it for backend sync.

**Validates: Requirements 10.6**

### Property 30: State Cleanup on Visit End

*For any* visit end event, the Destination_State_Manager SHALL clear all verification state.

**Validates: Requirements 10.7**

### Property 31: Destination Name in Notification

*For any* destination REACHED notification, the system SHALL include the destination name in the notification text.

**Validates: Requirements 11.2**

### Property 32: UI Update Without Interaction

*For any* destination REACHED event, the system SHALL update the UI immediately without requiring user interaction.

**Validates: Requirements 11.6**

### Property 33: Error Notification on Verification Failure

*For any* verification failure due to GPS error, the system SHALL display an error notification with a retry option.

**Validates: Requirements 11.7**

### Property 34: GPS Noise Filtering

*For any* distance calculation between consecutive GPS points, the system SHALL filter out movements < 12 meters (MIN_DISTANCE_THRESHOLD).

**Validates: Requirements 12.3**

### Property 35: Distance Rounding

*For any* calculated distance value, the system SHALL round it to 2 decimal places for storage.

**Validates: Requirements 12.4**

### Property 36: Sync Payload Packaging

*For any* PUBLIC segment end, the Sync_Preparation_Service SHALL package verification data into a sync payload.

**Validates: Requirements 13.1**

### Property 37: Required Fields in Payload

*For any* sync payload prepared, the system SHALL include destination coordinates, verification timestamp, actual distance, and GPS trail.

**Validates: Requirements 13.2**

### Property 38: Payload Validation

*For any* payload preparation, the system SHALL validate that all required fields are present.

**Validates: Requirements 13.4**

### Property 39: Payload Storage

*For any* ready sync payload, the system SHALL store it in the local database for the backend sync queue.

**Validates: Requirements 13.5**

### Property 40: Retry with Exponential Backoff

*For any* backend sync failure, the system SHALL queue the payload for retry with exponential backoff.

**Validates: Requirements 13.7**

### Property 41: No Duplicate GPS Tracking

*For any* destination monitoring session, the system SHALL reuse existing GPS updates from Visit_Route_Tracker without creating duplicate GPS tracking sessions.

**Validates: Requirements 14.1**

### Property 42: Calculation Stop on REACHED

*For any* destination REACHED event, the system SHALL stop distance calculations to save CPU cycles.

**Validates: Requirements 14.3**

### Property 43: No Additional Background Processes

*For any* app backgrounding event during PUBLIC mode, the system SHALL use the existing background service without creating additional background processes.

**Validates: Requirements 14.5**

### Property 44: Monitoring Only During PUBLIC Segment

*For any* time when PUBLIC segment is not active, the system SHALL not perform destination monitoring.

**Validates: Requirements 14.6**

### Property 45: Distance Calculation Performance

*For any* distance calculation operation, the system SHALL complete execution in less than 10 milliseconds.

**Validates: Requirements 14.7**

### Property 46: GPS Unavailability Error Handling

*For any* GPS service unavailability, the system SHALL display an error message and prevent PUBLIC mode start.

**Validates: Requirements 15.1**

### Property 47: Invalid Coordinates Validation

*For any* destination coordinates with latitude > 90 or longitude > 180, the system SHALL display a validation error in the dialog.

**Validates: Requirements 15.3**


## Error Handling

### GPS-Related Errors

**1. GPS Service Unavailable**
- **Detection**: Check `Geolocator.checkPermission()` before starting PUBLIC mode
- **Handling**: Display error dialog, prevent PUBLIC mode start
- **User Action**: Prompt user to enable location services in device settings
- **Recovery**: Retry permission check when user returns to app

**2. Poor GPS Accuracy (> 8 meters)**
- **Detection**: Check `location.accuracy` on each GPS update
- **Handling**: Reject the GPS point, skip verification check
- **User Action**: If accuracy is poor for > 60 seconds, notify user to move to open area
- **Recovery**: Continue monitoring, accept next point with good accuracy

**3. GPS Signal Loss**
- **Detection**: No GPS updates received for > 30 seconds
- **Handling**: Continue monitoring, maintain last known state
- **User Action**: Display "Waiting for GPS signal..." indicator
- **Recovery**: Resume normal operation when signal returns

**4. GPS Drift Near Destination**
- **Detection**: Sudden large distance change (> 200m in < 2 seconds)
- **Handling**: Reject outlier point using existing Kalman filter
- **User Action**: No user action required (transparent)
- **Recovery**: Use next valid GPS point

### Distance Calculation Errors

**5. Distance Calculation Failure**
- **Detection**: Exception thrown by `LocationService.calculateDistance()`
- **Handling**: Log error, skip this verification cycle
- **User Action**: No user action required
- **Recovery**: Retry on next GPS update

**6. Invalid Coordinates**
- **Detection**: Latitude > 90, Longitude > 180, or null values
- **Handling**: Display validation error in dialog
- **User Action**: User must select valid location
- **Recovery**: Prevent dialog submission until valid coordinates selected

### State Management Errors

**7. State Persistence Failure**
- **Detection**: Exception during Hive write operation
- **Handling**: Keep state in memory, queue for retry
- **User Action**: Display warning notification
- **Recovery**: Retry persistence on next state change

**8. State Restoration Failure**
- **Detection**: Exception during Hive read operation or corrupted data
- **Handling**: Initialize with default state (REACHED=false)
- **User Action**: Display warning that previous state was lost
- **Recovery**: Continue with fresh state

### Integration Errors

**9. Visit_Route_Tracker Not Active**
- **Detection**: Check if `visitRouteTrackerProvider` is tracking before starting PUBLIC mode
- **Handling**: Display error, prevent PUBLIC mode start
- **User Action**: Restart visit tracking
- **Recovery**: Retry PUBLIC mode start after tracking is active

**10. Subscription Failure**
- **Detection**: Exception when subscribing to location updates
- **Handling**: Log error, retry subscription
- **User Action**: Display error notification
- **Recovery**: Retry subscription up to 3 times with exponential backoff

### Backend Sync Errors

**11. Network Unavailable**
- **Detection**: Check network connectivity before sync
- **Handling**: Queue payload for later sync
- **User Action**: Display "Offline - will sync when online" message
- **Recovery**: Retry sync when network becomes available

**12. Backend API Error**
- **Detection**: HTTP error response (4xx, 5xx)
- **Handling**: Queue for retry with exponential backoff
- **User Action**: Display error notification
- **Recovery**: Retry up to 5 times, then mark as failed and notify user

### Error Logging

All errors SHALL be logged with:
- Timestamp
- Error type
- Error message
- Stack trace (if available)
- Context (current state, GPS coordinates, etc.)

Error logs SHALL be stored locally and included in backend sync for debugging.

## Testing Strategy

### Unit Tests

**Purpose**: Test individual components and methods in isolation

**Coverage Areas**:
1. **DestinationVerificationNotifier**
   - State initialization
   - Distance calculation logic
   - REACHED threshold check (500m)
   - GPS accuracy filtering (8m)
   - State transitions
   - Error handling

2. **DestinationVerification Model**
   - Serialization (toMap)
   - Deserialization (fromMap)
   - Field validation

3. **LocalDatabaseService Extensions**
   - Save verification record
   - Retrieve verification by ID
   - Update verification on REACHED
   - Query verifications by visit

4. **Distance Calculation**
   - Haversine formula correctness
   - Unit conversion (km to meters)
   - GPS noise filtering (12m threshold)
   - Rounding to 2 decimal places

5. **Validation Logic**
   - Invalid coordinates detection
   - Required fields validation
   - Accuracy threshold validation

**Test Framework**: Flutter's built-in `test` package

**Example Unit Test**:
```dart
test('Distance within 500m triggers REACHED', () {
  final notifier = DestinationVerificationNotifier();
  notifier.startMonitoring(
    destinationLat: 23.8103,
    destinationLng: 90.4125,
    destinationName: 'Airport',
  );
  
  final location = LocationData(
    latitude: 23.8103,
    longitude: 90.4125,
    timestamp: DateTime.now(),
    accuracy: 5.0, // Good accuracy
  );
  
  notifier._onLocationUpdate(location);
  
  expect(notifier.state.isReached, true);
  expect(notifier.state.verificationTimestamp, isNotNull);
});
```

### Property-Based Tests

**Purpose**: Verify universal properties across many generated inputs

**Test Framework**: `dart_check` (Dart's property-based testing library)

**Configuration**: Minimum 100 iterations per property test

**Property Tests to Implement**:

1. **Property 1: GPS Accuracy Filtering**
   ```dart
   // Feature: destination-verification-mixed-mode, Property 1: GPS Accuracy Filtering
   check('GPS points with accuracy > 8m are rejected', () {
     forAll(
       gpsLocationGenerator(minAccuracy: 8.1, maxAccuracy: 50.0),
       (location) {
         final notifier = DestinationVerificationNotifier();
         notifier._onLocationUpdate(location);
         return !notifier.state.isReached; // Should never reach with poor accuracy
       },
     );
   });
   ```

2. **Property 3: Destination Reached Threshold**
   ```dart
   // Feature: destination-verification-mixed-mode, Property 3: Destination Reached Threshold
   check('Distance <= 500m with good accuracy triggers REACHED', () {
     forAll(
       tuple2(
         gpsCoordinateGenerator(),
         gpsLocationGenerator(maxAccuracy: 7.9),
       ),
       (tuple) {
         final destination = tuple.first;
         final location = tuple.second;
         
         final distance = LocationService.calculateDistance(
           location.latitude,
           location.longitude,
           destination.latitude,
           destination.longitude,
         ) * 1000; // Convert to meters
         
         final notifier = DestinationVerificationNotifier();
         notifier.startMonitoring(
           destinationLat: destination.latitude,
           destinationLng: destination.longitude,
           destinationName: 'Test',
         );
         notifier._onLocationUpdate(location);
         
         if (distance <= 500) {
           return notifier.state.isReached;
         } else {
           return !notifier.state.isReached;
         }
       },
     );
   });
   ```

3. **Property 28: State Persistence Round-trip**
   ```dart
   // Feature: destination-verification-mixed-mode, Property 28: State Persistence Round-trip
   check('Persisting then restoring state produces identical state', () {
     forAll(
       destinationVerificationGenerator(),
       (verification) async {
         await LocalDatabaseService.saveDestinationVerification(verification);
         final restored = await LocalDatabaseService.getDestinationVerification(
           verification.publicSegmentId,
         );
         
         return restored != null &&
                restored.destinationLatitude == verification.destinationLatitude &&
                restored.destinationLongitude == verification.destinationLongitude &&
                restored.isReached == verification.isReached &&
                restored.verificationTimestamp == verification.verificationTimestamp;
       },
     );
   });
   ```

4. **Property 34: GPS Noise Filtering**
   ```dart
   // Feature: destination-verification-mixed-mode, Property 34: GPS Noise Filtering
   check('Movements < 12m are filtered from distance calculation', () {
     forAll(
       listOf(gpsLocationGenerator(), minLength: 2, maxLength: 10),
       (points) {
         // Add small noise (< 12m) to points
         final noisyPoints = points.map((p) => LocationData(
           latitude: p.latitude + (Random().nextDouble() * 0.0001), // ~11m
           longitude: p.longitude + (Random().nextDouble() * 0.0001),
           timestamp: p.timestamp,
           accuracy: p.accuracy,
         )).toList();
         
         final distance = LocationService.calculateTotalDistance(noisyPoints);
         
         // Distance should be minimal due to noise filtering
         return distance < 0.1; // < 100m for 10 points with 11m noise each
       },
     );
   });
   ```

5. **Property 45: Distance Calculation Performance**
   ```dart
   // Feature: destination-verification-mixed-mode, Property 45: Distance Calculation Performance
   check('Distance calculation completes in < 10ms', () {
     forAll(
       tuple2(gpsCoordinateGenerator(), gpsCoordinateGenerator()),
       (tuple) {
         final start = tuple.first;
         final end = tuple.second;
         
         final stopwatch = Stopwatch()..start();
         LocationService.calculateDistance(
           start.latitude,
           start.longitude,
           end.latitude,
           end.longitude,
         );
         stopwatch.stop();
         
         return stopwatch.elapsedMilliseconds < 10;
       },
     );
   });
   ```

**Generators**:
```dart
// Generate random GPS locations
Generator<LocationData> gpsLocationGenerator({
  double minAccuracy = 0.0,
  double maxAccuracy = 20.0,
}) {
  return combine3(
    doubleInRange(min: -90, max: 90), // latitude
    doubleInRange(min: -180, max: 180), // longitude
    doubleInRange(min: minAccuracy, max: maxAccuracy), // accuracy
    (lat, lng, acc) => LocationData(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      accuracy: acc,
    ),
  );
}

// Generate random GPS coordinates
Generator<LatLng> gpsCoordinateGenerator() {
  return combine2(
    doubleInRange(min: -90, max: 90),
    doubleInRange(min: -180, max: 180),
    (lat, lng) => LatLng(lat, lng),
  );
}

// Generate random destination verifications
Generator<DestinationVerification> destinationVerificationGenerator() {
  return combine4(
    gpsCoordinateGenerator(),
    gpsCoordinateGenerator(),
    boolean(),
    dateTimeGenerator(),
    (dest, current, isReached, timestamp) => DestinationVerification(
      id: Uuid().v4(),
      visitId: Uuid().v4(),
      publicSegmentId: Uuid().v4(),
      destinationLatitude: dest.latitude,
      destinationLongitude: dest.longitude,
      destinationName: 'Test Destination',
      currentLocationLatitude: current.latitude,
      currentLocationLongitude: current.longitude,
      currentLocationName: 'Test Current',
      segmentStartTime: timestamp,
      isReached: isReached,
      verificationTimestamp: isReached ? timestamp.add(Duration(minutes: 10)) : null,
    ),
  );
}
```

### Integration Tests

**Purpose**: Test component interactions and external dependencies

**Coverage Areas**:
1. **GPS Tracking Integration**
   - Visit_Route_Tracker emits location updates
   - Destination_Verifier receives updates
   - Background service continues when app is backgrounded

2. **Database Integration**
   - Hive box operations
   - Data persistence across app restarts
   - Concurrent read/write operations

3. **Notification Integration**
   - Notification display on REACHED
   - Notification sound and haptics
   - Notification tap behavior

4. **Map Widget Integration**
   - Destination marker display
   - Marker color change on REACHED
   - Route line rendering

**Test Framework**: Flutter's `integration_test` package

**Example Integration Test**:
```dart
testWidgets('PUBLIC mode monitors destination and marks REACHED', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // Navigate to Mixed Mode Active Screen
  await tester.tap(find.text('Start Mixed Mode'));
  await tester.pumpAndSettle();
  
  // Switch to PUBLIC mode
  await tester.tap(find.text('Switch to PUBLIC'));
  await tester.pumpAndSettle();
  
  // Fill in destination
  await tester.enterText(find.byType(LocationSearchField), 'Airport');
  await tester.tap(find.text('Airport Terminal'));
  await tester.pumpAndSettle();
  
  // Submit dialog
  await tester.tap(find.text('Start PUBLIC Mode'));
  await tester.pumpAndSettle();
  
  // Simulate GPS updates moving toward destination
  final container = ProviderContainer();
  final tracker = container.read(visitRouteTrackerProvider.notifier);
  
  // Emit location 600m from destination
  tracker._onLocationUpdate(LocationData(
    latitude: 23.8050,
    longitude: 90.4100,
    timestamp: DateTime.now(),
    accuracy: 5.0,
  ));
  await tester.pump();
  
  // Verify NOT reached yet
  expect(find.text('REACHED'), findsNothing);
  
  // Emit location 400m from destination (within threshold)
  tracker._onLocationUpdate(LocationData(
    latitude: 23.8090,
    longitude: 90.4120,
    timestamp: DateTime.now(),
    accuracy: 5.0,
  ));
  await tester.pump();
  
  // Verify REACHED status displayed
  expect(find.text('REACHED'), findsOneWidget);
  expect(find.byIcon(Icons.check_circle), findsOneWidget);
});
```

### Widget Tests

**Purpose**: Test UI components in isolation

**Coverage Areas**:
1. **Visit_Map_Widget**
   - Destination marker rendering
   - Marker color based on REACHED status
   - Route line display
   - Fit to screen button

2. **Mixed_Mode_Active_Screen**
   - REACHED status display
   - Mode switching UI
   - Dialog display and validation

**Test Framework**: Flutter's `flutter_test` package

### Manual Testing Checklist

**Scenario 1: Happy Path**
- [ ] Start Mixed Mode visit
- [ ] Switch to PUBLIC mode
- [ ] Select destination 1km away
- [ ] Walk/drive toward destination
- [ ] Verify map shows destination marker (blue)
- [ ] Verify route line is drawn
- [ ] When within 500m, verify REACHED notification
- [ ] Verify marker turns green
- [ ] Verify "REACHED" status displayed
- [ ] Switch back to PRIVATE mode
- [ ] End visit
- [ ] Verify data stored in database

**Scenario 2: Poor GPS Accuracy**
- [ ] Start PUBLIC mode
- [ ] Move to area with poor GPS (indoors)
- [ ] Verify GPS points with accuracy > 8m are rejected
- [ ] Verify no false REACHED triggers
- [ ] Move to open area
- [ ] Verify monitoring resumes with good accuracy

**Scenario 3: App Backgrounding**
- [ ] Start PUBLIC mode
- [ ] Background the app
- [ ] Verify background service continues
- [ ] Move toward destination
- [ ] Verify REACHED notification appears even when backgrounded
- [ ] Bring app to foreground
- [ ] Verify UI shows REACHED status

**Scenario 4: GPS Signal Loss**
- [ ] Start PUBLIC mode
- [ ] Enable airplane mode (simulate signal loss)
- [ ] Verify "Waiting for GPS signal..." indicator
- [ ] Disable airplane mode
- [ ] Verify monitoring resumes
- [ ] Verify REACHED triggers when within threshold

**Scenario 5: Edge Cases**
- [ ] Select destination same as current location → Verify immediate REACHED
- [ ] Select destination exactly 500m away → Verify REACHED (inclusive)
- [ ] Select destination 501m away → Verify NOT reached (exclusive)
- [ ] Pass within 500m without stopping → Verify REACHED (proximity-based)

### Test Coverage Goals

- **Unit Tests**: > 80% code coverage
- **Property Tests**: All 47 properties implemented
- **Integration Tests**: All critical user flows covered
- **Widget Tests**: All UI components tested
- **Manual Tests**: All scenarios verified on real devices

### Continuous Integration

- Run unit tests on every commit
- Run property tests (100 iterations) on every PR
- Run integration tests on nightly builds
- Generate coverage reports and enforce minimum thresholds


## Implementation Details

### Phase 1: Core Infrastructure (Priority: HIGH)

**1.1 Create Destination Verification Data Model**
- File: `lib/models/destination_verification.dart`
- Implement `DestinationVerification` class with all fields
- Add `toMap()` and `fromMap()` methods for Hive serialization
- Add validation methods for coordinates and required fields

**1.2 Extend Local Database Service**
- File: `lib/services/core/local_database_service.dart`
- Add `destination_verifications` Hive box initialization
- Implement `saveDestinationVerification()`
- Implement `getDestinationVerification()`
- Implement `getVerificationsByVisit()`
- Implement `updateVerificationReached()`

**1.3 Create Destination Verification Provider**
- File: `lib/providers/destination_verification_provider.dart`
- Implement `DestinationVerificationState` class
- Implement `DestinationVerificationNotifier` with all methods
- Add subscription to `visitRouteTrackerProvider`
- Implement distance calculation logic using `LocationService`
- Implement REACHED detection with 500m threshold
- Implement GPS accuracy filtering (8m)
- Add state persistence and restoration

### Phase 2: UI Integration (Priority: HIGH)

**2.1 Enhance Visit Map Widget**
- File: `lib/widgets/visit_map_widget.dart`
- Add destination marker parameters
- Implement destination marker rendering (blue/green)
- Update `_buildMarkers()` to include destination marker
- Add route line from current location to destination
- Update marker color based on `isDestinationReached` parameter

**2.2 Update Mixed Mode Active Screen**
- File: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
- Watch `destinationVerificationProvider`
- Pass destination coordinates to `VisitMapWidget`
- Display "REACHED" status indicator in UI
- Start destination monitoring when PUBLIC mode begins
- Stop monitoring when switching back to PRIVATE
- Handle state restoration on screen init

**2.3 Enhance PUBLIC Mode Dialog**
- File: `lib/screens/mixed_visits/mixed_mode_active_screen.dart` (in `_showPublicModeSetupDialog`)
- Store destination coordinates when user selects destination
- Pass coordinates to `DestinationVerificationNotifier.startMonitoring()`
- Add validation to ensure destination is selected before submission

### Phase 3: Notifications and Feedback (Priority: MEDIUM)

**3.1 Extend Notification Service**
- File: `lib/services/core/notification_service.dart`
- Implement `showDestinationReached()` method
- Add haptic feedback on REACHED
- Add system tray notification with destination name
- Implement notification channel for destination verification

**3.2 Add UI Feedback**
- Display checkmark indicator when REACHED
- Show "REACHED" status text with green color
- Update map marker color to green
- Add animation for status change (optional)

### Phase 4: Data Sync and Backend Integration (Priority: MEDIUM)

**4.1 Create Sync Payload Builder**
- File: `lib/services/backend/destination_verification_payload_builder.dart`
- Implement payload packaging for verification data
- Include all required fields: coordinates, timestamp, distance, GPS trail
- Add metadata: officer ID, device ID, segment times
- Implement payload validation

**4.2 Integrate with Backend Sync Service**
- File: `lib/services/backend/bi_submission_service.dart` (or new file)
- Add destination verification data to visit submission payload
- Implement retry logic with exponential backoff
- Handle network errors gracefully
- Queue failed syncs for retry

### Phase 5: Error Handling and Edge Cases (Priority: MEDIUM)

**5.1 Implement Error Handlers**
- GPS service unavailable → Display error, prevent PUBLIC mode start
- Poor GPS accuracy → Reject points, notify user after 60 seconds
- GPS signal loss → Display waiting indicator, resume when signal returns
- Distance calculation failure → Log error, retry on next update
- State persistence failure → Keep in memory, queue for retry
- Invalid coordinates → Display validation error in dialog

**5.2 Handle Edge Cases**
- Destination same as current location → Mark REACHED immediately
- Distance exactly 500m → Mark REACHED (inclusive threshold)
- Distance 501m → Do NOT mark REACHED (exclusive)
- User passes within 500m without stopping → Mark REACHED (proximity-based)
- GPS drift near destination → Use Kalman filter to reject outliers
- Borderline accuracy (7-8m) → Require 2 consecutive points

### Phase 6: Testing (Priority: HIGH)

**6.1 Unit Tests**
- Test all methods in `DestinationVerificationNotifier`
- Test distance calculation logic
- Test GPS accuracy filtering
- Test state transitions
- Test serialization/deserialization
- Test validation logic

**6.2 Property-Based Tests**
- Implement 47 properties using `dart_check`
- Configure 100 iterations per property
- Create generators for GPS locations, coordinates, verifications
- Test all universal properties across random inputs

**6.3 Integration Tests**
- Test GPS tracking integration
- Test database persistence
- Test notification display
- Test map widget integration
- Test background service continuation

**6.4 Widget Tests**
- Test Visit_Map_Widget with destination marker
- Test Mixed_Mode_Active_Screen UI updates
- Test dialog validation

**6.5 Manual Testing**
- Test all scenarios on real devices
- Test with poor GPS conditions
- Test app backgrounding
- Test signal loss and recovery
- Test edge cases

### Phase 7: Performance Optimization (Priority: LOW)

**7.1 Optimize Distance Calculations**
- Ensure calculations complete in < 10ms
- Use efficient Haversine formula (no API calls)
- Skip calculations when REACHED
- Skip calculations for poor accuracy points

**7.2 Optimize Battery Usage**
- Reuse existing GPS updates (no duplicate tracking)
- Stop monitoring when REACHED
- Use existing background service (no additional processes)
- Only monitor during PUBLIC segments

**7.3 Optimize Memory Usage**
- Limit GPS trail storage (keep last 500 points)
- Clear old verification data after sync
- Use efficient data structures

### Implementation Order

1. **Phase 1** (Core Infrastructure) - Week 1
2. **Phase 2** (UI Integration) - Week 1-2
3. **Phase 3** (Notifications) - Week 2
4. **Phase 6** (Testing) - Week 2-3 (parallel with other phases)
5. **Phase 4** (Data Sync) - Week 3
6. **Phase 5** (Error Handling) - Week 3
7. **Phase 7** (Performance) - Week 4

### Dependencies

**External Packages** (already in project):
- `flutter_riverpod` - State management
- `hive_flutter` - Local database
- `geolocator` - GPS location
- `geocoding` - Reverse geocoding
- `flutter_local_notifications` - Notifications
- `flutter_map` - Map display
- `latlong2` - GPS coordinates

**Internal Dependencies**:
- `Visit_Route_Tracker` - GPS updates
- `Location_Service` - Distance calculations
- `Local_Database_Service` - Data persistence
- `Notification_Service` - User notifications
- `Visit_Map_Widget` - Map visualization

### Configuration Constants

```dart
// lib/config/destination_verification_config.dart
class DestinationVerificationConfig {
  // Distance threshold for marking destination as reached (meters)
  static const double DESTINATION_THRESHOLD_METERS = 500.0;
  
  // GPS accuracy threshold (meters)
  static const double MAX_ACCEPTABLE_ACCURACY = 8.0;
  
  // GPS noise filter threshold (meters)
  static const double MIN_DISTANCE_THRESHOLD = 12.0;
  
  // Time to wait before notifying user of poor GPS (seconds)
  static const int POOR_GPS_NOTIFICATION_DELAY = 60;
  
  // Time to consider GPS signal lost (seconds)
  static const int GPS_SIGNAL_LOSS_TIMEOUT = 30;
  
  // Number of consecutive points required for borderline accuracy
  static const int BORDERLINE_ACCURACY_CONFIRMATION_POINTS = 2;
  
  // Maximum retry attempts for backend sync
  static const int MAX_SYNC_RETRY_ATTEMPTS = 5;
  
  // Initial retry delay for exponential backoff (seconds)
  static const int INITIAL_RETRY_DELAY_SECONDS = 5;
  
  // Maximum GPS trail points to keep in memory
  static const int MAX_GPS_TRAIL_POINTS = 500;
  
  // Distance calculation performance target (milliseconds)
  static const int DISTANCE_CALC_MAX_TIME_MS = 10;
}
```

### Logging Strategy

**Log Levels**:
- **DEBUG**: Detailed flow information (GPS updates, distance calculations)
- **INFO**: Important events (monitoring started, REACHED triggered)
- **WARNING**: Recoverable errors (poor GPS accuracy, calculation retry)
- **ERROR**: Unrecoverable errors (GPS unavailable, persistence failure)

**Log Format**:
```
[TIMESTAMP] [LEVEL] [COMPONENT] Message
```

**Example Logs**:
```
[2024-01-15 10:30:15.123] [INFO] [DestinationVerifier] Monitoring started: destination=(23.8103, 90.4125)
[2024-01-15 10:30:20.456] [DEBUG] [DestinationVerifier] GPS update: location=(23.7461, 90.3742), accuracy=5.2m, distance=9.8km
[2024-01-15 10:45:23.789] [INFO] [DestinationVerifier] REACHED: distance=450m, accuracy=6.1m
[2024-01-15 10:45:23.890] [WARNING] [DestinationVerifier] GPS accuracy poor: 12.3m > 8.0m threshold, point rejected
[2024-01-15 10:45:30.123] [ERROR] [DestinationVerifier] Distance calculation failed: Invalid coordinates
```

### Security Considerations

**1. Data Privacy**
- GPS coordinates are sensitive personal data
- Store verification data locally with encryption (Hive supports encryption)
- Only sync to backend over HTTPS
- Include user consent for location tracking

**2. Data Integrity**
- Validate all GPS coordinates before storage
- Validate timestamps are within reasonable range
- Prevent tampering with verification data
- Use checksums for GPS trail data

**3. Permission Handling**
- Request location permissions before starting PUBLIC mode
- Handle permission denial gracefully
- Explain why location permission is needed
- Provide link to app settings if permission denied forever

### Accessibility Considerations

**1. Visual Indicators**
- Use color AND icons for REACHED status (not just color)
- Ensure sufficient color contrast for status indicators
- Provide text labels for all visual elements

**2. Screen Reader Support**
- Add semantic labels for destination marker
- Announce REACHED status change
- Provide descriptive labels for all UI elements

**3. Haptic Feedback**
- Provide haptic feedback on REACHED (for users with visual impairments)
- Use medium impact haptics (not too strong)

### Internationalization (i18n)

**Strings to Localize**:
- "Destination reached"
- "REACHED"
- "Waiting for GPS signal..."
- "GPS accuracy poor - move to open area"
- "GPS service unavailable"
- "Please enable location services"
- "Destination verification"
- "You have arrived at {destinationName}"

**Date/Time Formatting**:
- Use locale-aware date/time formatting for timestamps
- Support 12-hour and 24-hour time formats

### Monitoring and Analytics

**Metrics to Track**:
- Average time to reach destination
- GPS accuracy distribution
- False positive rate (REACHED when not actually at destination)
- False negative rate (not REACHED when at destination)
- Battery consumption during monitoring
- Distance calculation performance
- Backend sync success rate

**Analytics Events**:
- `destination_monitoring_started`
- `destination_reached`
- `destination_monitoring_stopped`
- `gps_accuracy_poor`
- `gps_signal_lost`
- `verification_data_synced`
- `sync_failed`

### Documentation

**Code Documentation**:
- Add dartdoc comments to all public methods
- Document all parameters and return values
- Include usage examples in class documentation
- Document all configuration constants

**User Documentation**:
- Add help text in PUBLIC mode dialog
- Explain 500m threshold to users
- Provide troubleshooting guide for GPS issues
- Document expected behavior in FAQ

**Developer Documentation**:
- Architecture diagram (included in this document)
- Data flow diagram (included in this document)
- Integration guide for backend team
- Testing guide with examples

## Summary

This design document provides a comprehensive specification for implementing automatic destination verification in Mixed Mode PUBLIC segments. The feature integrates seamlessly with existing components (Visit_Route_Tracker, Location_Service, Visit_Map_Widget) while maintaining battery efficiency and accuracy.

**Key Design Decisions**:
1. **Reuse Existing GPS Tracking**: No duplicate GPS requests, leverage Visit_Route_Tracker
2. **500m Threshold**: Inclusive threshold (<=500m triggers REACHED)
3. **8m Accuracy Filter**: Reject GPS points with accuracy > 8m
4. **Haversine Formula**: Efficient distance calculation without API calls
5. **State Persistence**: Survive app backgrounding and process death
6. **Real-time UI Updates**: Riverpod state management for reactive UI
7. **Comprehensive Error Handling**: Graceful degradation for all error scenarios
8. **Property-Based Testing**: 47 properties with 100 iterations each for thorough validation

**Implementation Phases**:
1. Core Infrastructure (Week 1)
2. UI Integration (Week 1-2)
3. Notifications (Week 2)
4. Testing (Week 2-3)
5. Data Sync (Week 3)
6. Error Handling (Week 3)
7. Performance Optimization (Week 4)

**Total Estimated Effort**: 4 weeks for full implementation and testing

